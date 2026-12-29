import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const int kMeshOfflineGlobalQuotaBytes = 256 * 1024;
const int kMeshOfflineMaxMessagesPerChannel = 50;
const Duration kMeshOfflineMessageTtl = Duration(days: 30);

const int _kQueueVersion = 1;
const String _kQueueFileName = 'queue.json';

enum MeshOfflineQueueFailure {
  duplicate,
  quotaExceeded,
  channelLimitExceeded,
  expired,
  notFound,
}

class MeshOfflineQueuedMessage {
  const MeshOfflineQueuedMessage({
    required this.messageId,
    required this.channelId,
    required this.spaceId,
    required this.recipientUserIds,
    required this.kind,
    required this.bodyJson,
    required this.createdAt,
    required this.expiresAt,
    this.attachmentBytes = 0,
  });

  factory MeshOfflineQueuedMessage.fromJson(Map<Object?, Object?> json) {
    final Object? rawRecipients = json['recipient_user_ids'];
    final List<String> recipients = rawRecipients is List<Object?>
        ? rawRecipients.whereType<String>().toList(growable: false)
        : const <String>[];
    final DateTime createdAt = DateTime.parse(json['created_at']! as String);
    final DateTime expiresAt = DateTime.parse(json['expires_at']! as String);
    final int attachmentBytes = json['attachment_bytes'] as int? ?? 0;
    return MeshOfflineQueuedMessage(
      messageId: json['message_id']! as String,
      channelId: json['channel_id']! as String,
      spaceId: json['space_id']! as String,
      recipientUserIds: recipients,
      kind: json['kind'] as String? ?? 'message',
      bodyJson: json['body_json']! as String,
      createdAt: createdAt.toUtc(),
      expiresAt: expiresAt.toUtc(),
      attachmentBytes: attachmentBytes < 0 ? 0 : attachmentBytes,
    );
  }

  final String messageId;
  final String channelId;
  final String spaceId;
  final List<String> recipientUserIds;
  final String kind;
  final String bodyJson;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int attachmentBytes;

  bool isExpired(DateTime now) => !expiresAt.isAfter(now.toUtc());

  int remainingTtlMs(DateTime now) {
    final int remaining = expiresAt.difference(now.toUtc()).inMilliseconds;
    return remaining < 1 ? 1 : remaining;
  }

  int get sizeBytes => utf8.encode(jsonEncode(toStorageJson())).length;

  Map<String, Object?> toStorageJson() {
    return <String, Object?>{
      'message_id': messageId,
      'channel_id': channelId,
      'space_id': spaceId,
      'recipient_user_ids': recipientUserIds,
      'kind': kind,
      'body_json': bodyJson,
      'created_at': createdAt.toUtc().toIso8601String(),
      'expires_at': expiresAt.toUtc().toIso8601String(),
      'attachment_bytes': attachmentBytes,
    };
  }

  MeshOfflineQueuedMessage copyWith({
    String? bodyJson,
    int? attachmentBytes,
    DateTime? expiresAt,
  }) {
    return MeshOfflineQueuedMessage(
      messageId: messageId,
      channelId: channelId,
      spaceId: spaceId,
      recipientUserIds: recipientUserIds,
      kind: kind,
      bodyJson: bodyJson ?? this.bodyJson,
      createdAt: createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      attachmentBytes: attachmentBytes ?? this.attachmentBytes,
    );
  }
}

class MeshOfflineQueueSnapshot {
  const MeshOfflineQueueSnapshot({
    required this.items,
    required this.totalBytes,
    required this.globalQuotaBytes,
    required this.maxMessagesPerChannel,
    required this.channelMessageCounts,
  });

  static const MeshOfflineQueueSnapshot empty = MeshOfflineQueueSnapshot(
    items: <MeshOfflineQueuedMessage>[],
    totalBytes: 0,
    globalQuotaBytes: kMeshOfflineGlobalQuotaBytes,
    maxMessagesPerChannel: kMeshOfflineMaxMessagesPerChannel,
    channelMessageCounts: <String, int>{},
  );

  final List<MeshOfflineQueuedMessage> items;
  final int totalBytes;
  final int globalQuotaBytes;
  final int maxMessagesPerChannel;
  final Map<String, int> channelMessageCounts;

  int get remainingBytes =>
      globalQuotaBytes - totalBytes < 0 ? 0 : globalQuotaBytes - totalBytes;

  int messageCountForChannel(String channelId) =>
      channelMessageCounts[channelId] ?? 0;

  bool get isEmpty => items.isEmpty;

  MeshOfflineQueueFailure? capacityFailureFor({
    required String messageId,
    required String channelId,
    required int sizeBytes,
  }) {
    MeshOfflineQueuedMessage? existing;
    for (final MeshOfflineQueuedMessage item in items) {
      if (item.messageId == messageId) {
        existing = item;
        break;
      }
    }
    final int channelCount =
        messageCountForChannel(channelId) -
        (existing != null && existing.channelId == channelId ? 1 : 0);
    if (channelCount >= maxMessagesPerChannel) {
      return MeshOfflineQueueFailure.channelLimitExceeded;
    }
    final int nextTotal = totalBytes - (existing?.sizeBytes ?? 0) + sizeBytes;
    if (nextTotal > globalQuotaBytes) {
      return MeshOfflineQueueFailure.quotaExceeded;
    }
    return null;
  }
}

class MeshOfflineQueueException implements Exception {
  const MeshOfflineQueueException(this.failure);

  final MeshOfflineQueueFailure failure;

  @override
  String toString() => 'MeshOfflineQueueException(${failure.name})';
}

class MeshOfflineQueueMutationResult {
  const MeshOfflineQueueMutationResult({required this.snapshot, this.failure});

  final MeshOfflineQueueSnapshot snapshot;
  final MeshOfflineQueueFailure? failure;

  bool get ok => failure == null;
}

class MeshOfflineQueueStore {
  MeshOfflineQueueStore(
    this.userId, {
    Directory? rootDirectory,
    DateTime Function()? clock,
  }) : _rootOverride = rootDirectory,
       _clock = clock ?? DateTime.now;

  final String userId;
  final Directory? _rootOverride;
  final DateTime Function() _clock;
  List<MeshOfflineQueuedMessage>? _items;
  Future<void> _tail = Future<void>.value();

  Future<MeshOfflineQueueSnapshot> load() {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      return _snapshotUnlocked(items);
    });
  }

  Future<MeshOfflineQueueMutationResult> enqueue(
    MeshOfflineQueuedMessage message,
  ) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      if (message.isExpired(now)) {
        return _result(items, MeshOfflineQueueFailure.expired);
      }
      if (items.any(
        (MeshOfflineQueuedMessage item) => item.messageId == message.messageId,
      )) {
        return _result(items, MeshOfflineQueueFailure.duplicate);
      }
      if (_countForChannel(items, message.channelId) >=
          kMeshOfflineMaxMessagesPerChannel) {
        return _result(items, MeshOfflineQueueFailure.channelLimitExceeded);
      }
      final int nextTotal = _totalBytes(items) + message.sizeBytes;
      if (nextTotal > kMeshOfflineGlobalQuotaBytes) {
        return _result(items, MeshOfflineQueueFailure.quotaExceeded);
      }
      items.add(message);
      items.sort(
        (MeshOfflineQueuedMessage a, MeshOfflineQueuedMessage b) =>
            a.createdAt.compareTo(b.createdAt),
      );
      await _persistUnlocked(items);
      return _result(items);
    });
  }

  Future<MeshOfflineQueueMutationResult> updateMessage({
    required String messageId,
    required String bodyJson,
    int? attachmentBytes,
  }) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final int index = items.indexWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == messageId,
      );
      if (index < 0) {
        return _result(items, MeshOfflineQueueFailure.notFound);
      }
      final MeshOfflineQueuedMessage current = items[index];
      final MeshOfflineQueuedMessage next = current.copyWith(
        bodyJson: bodyJson,
        attachmentBytes: attachmentBytes,
      );
      final int nextTotal =
          _totalBytes(items) - current.sizeBytes + next.sizeBytes;
      if (nextTotal > kMeshOfflineGlobalQuotaBytes) {
        return _result(items, MeshOfflineQueueFailure.quotaExceeded);
      }
      items[index] = next;
      await _persistUnlocked(items);
      return _result(items);
    });
  }

  Future<MeshOfflineQueueMutationResult> removeMessage(String messageId) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final int previousLength = items.length;
      items.removeWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == messageId,
      );
      if (items.length != previousLength) {
        await _persistUnlocked(items);
      }
      return _result(items);
    });
  }

  Future<List<MeshOfflineQueuedMessage>> messagesForChannel(String channelId) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      return items
          .where((MeshOfflineQueuedMessage item) => item.channelId == channelId)
          .toList(growable: false);
    });
  }

  Future<List<MeshOfflineQueuedMessage>> expiredAt(DateTime now) async {
    final MeshOfflineQueueSnapshot snapshot = await load();
    return snapshot.items
        .where((MeshOfflineQueuedMessage item) => item.isExpired(now))
        .toList(growable: false);
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final Completer<T> completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<List<MeshOfflineQueuedMessage>> _loadUnlocked(DateTime now) async {
    List<MeshOfflineQueuedMessage> items = _items ?? await _readUnlocked();
    final int previousLength = items.length;
    final List<MeshOfflineQueuedMessage> retained = items
        .where((MeshOfflineQueuedMessage item) => !item.isExpired(now))
        .toList(growable: false);
    items = retained.toList();
    _items = items;
    if (items.length != previousLength) {
      await _persistUnlocked(items);
    }
    return items;
  }

  Future<List<MeshOfflineQueuedMessage>> _readUnlocked() async {
    final File file = await _queueFile();
    if (!await file.exists()) {
      return <MeshOfflineQueuedMessage>[];
    }
    try {
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<Object?, Object?>) {
        return <MeshOfflineQueuedMessage>[];
      }
      final Object? rawItems = decoded['items'];
      if (rawItems is! List<Object?>) {
        return <MeshOfflineQueuedMessage>[];
      }
      final List<MeshOfflineQueuedMessage> items = <MeshOfflineQueuedMessage>[];
      for (final Object? raw in rawItems) {
        if (raw is! Map<Object?, Object?>) {
          continue;
        }
        try {
          items.add(MeshOfflineQueuedMessage.fromJson(raw));
        } on Object {
          // Skip a malformed queued message; the rest of the queue stays usable.
        }
      }
      return items;
    } on Object {
      return <MeshOfflineQueuedMessage>[];
    }
  }

  Future<void> _persistUnlocked(List<MeshOfflineQueuedMessage> items) async {
    final File file = await _queueFile();
    final Directory dir = file.parent;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final File temp = File('${file.path}.tmp');
    final String encoded = jsonEncode(<String, Object?>{
      'version': _kQueueVersion,
      'items': items
          .map((MeshOfflineQueuedMessage item) => item.toStorageJson())
          .toList(growable: false),
    });
    await temp.writeAsString(encoded, flush: true);
    await temp.rename(file.path);
  }

  Future<File> _queueFile() async {
    final Directory root = _rootOverride ?? await _defaultRoot();
    return File(p.join(root.path, _kQueueFileName));
  }

  Future<Directory> _defaultRoot() async {
    final Directory support = await getApplicationSupportDirectory();
    final String safeUserId = userId.replaceAll(
      RegExp(r'[^A-Za-z0-9_.-]'),
      '_',
    );
    return Directory(p.join(support.path, 'mesh_offline_queue', safeUserId));
  }

  MeshOfflineQueueMutationResult _result(
    List<MeshOfflineQueuedMessage> items, [
    MeshOfflineQueueFailure? failure,
  ]) {
    return MeshOfflineQueueMutationResult(
      snapshot: _snapshotUnlocked(items),
      failure: failure,
    );
  }

  MeshOfflineQueueSnapshot _snapshotUnlocked(
    List<MeshOfflineQueuedMessage> items,
  ) {
    final Map<String, int> counts = <String, int>{};
    for (final MeshOfflineQueuedMessage item in items) {
      counts[item.channelId] = (counts[item.channelId] ?? 0) + 1;
    }
    return MeshOfflineQueueSnapshot(
      items: List<MeshOfflineQueuedMessage>.unmodifiable(items),
      totalBytes: _totalBytes(items),
      globalQuotaBytes: kMeshOfflineGlobalQuotaBytes,
      maxMessagesPerChannel: kMeshOfflineMaxMessagesPerChannel,
      channelMessageCounts: Map<String, int>.unmodifiable(counts),
    );
  }

  static int _totalBytes(List<MeshOfflineQueuedMessage> items) {
    int total = 0;
    for (final MeshOfflineQueuedMessage item in items) {
      total += item.sizeBytes;
    }
    return total;
  }

  static int _countForChannel(
    List<MeshOfflineQueuedMessage> items,
    String channelId,
  ) {
    int count = 0;
    for (final MeshOfflineQueuedMessage item in items) {
      if (item.channelId == channelId) count++;
    }
    return count;
  }
}
