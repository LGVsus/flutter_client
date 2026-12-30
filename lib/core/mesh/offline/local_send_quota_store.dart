import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'mesh_offline_queue.dart';

const int _kLocalSendQuotaVersion = 1;
const String _kLocalSendQuotaFileName = 'quota.json';

class LocalSendQuotaExceededException implements Exception {
  const LocalSendQuotaExceededException(this.failure);

  final MeshOfflineQueueFailure failure;

  @override
  String toString() => 'LocalSendQuotaExceededException(${failure.name})';
}

class LocalSendQuotaStore {
  LocalSendQuotaStore(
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
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  void _notifyChanged() {
    revision.value = revision.value + 1;
  }

  Future<MeshOfflineQueueSnapshot> load() {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      return _snapshotUnlocked(items);
    });
  }

  Future<MeshOfflineQueueMutationResult> reserve({
    required String messageId,
    required String channelId,
    required String bodyJson,
  }) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final MeshOfflineQueuedMessage entry = MeshOfflineQueuedMessage(
        messageId: messageId,
        channelId: channelId,
        spaceId: '',
        recipientUserIds: const <String>[],
        kind: 'central_message',
        bodyJson: bodyJson,
        createdAt: now,
        expiresAt: now.add(kMeshOfflineMessageTtl),
      );
      final MeshOfflineQueueFailure? failure = _snapshotUnlocked(items)
          .capacityFailureFor(
            messageId: messageId,
            channelId: channelId,
            sizeBytes: entry.sizeBytes,
          );
      if (failure != null) {
        return _result(items, failure);
      }
      final int existingIndex = items.indexWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == messageId,
      );
      if (existingIndex >= 0) {
        items[existingIndex] = entry;
      } else {
        items.add(entry);
      }
      items.sort(
        (MeshOfflineQueuedMessage a, MeshOfflineQueuedMessage b) =>
            a.createdAt.compareTo(b.createdAt),
      );
      await _persistUnlocked(items);
      _notifyChanged();
      return _result(items);
    });
  }

  Future<void> release(String messageId) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final int previousLength = items.length;
      items.removeWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == messageId,
      );
      if (items.length != previousLength) {
        await _persistUnlocked(items);
        _notifyChanged();
      }
    });
  }

  Future<void> releaseMany(Iterable<String> messageIds) {
    final Set<String> ids = messageIds.toSet();
    if (ids.isEmpty) {
      return Future<void>.value();
    }
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final int previousLength = items.length;
      items.removeWhere(
        (MeshOfflineQueuedMessage item) => ids.contains(item.messageId),
      );
      if (items.length != previousLength) {
        await _persistUnlocked(items);
        _notifyChanged();
      }
    });
  }

  Future<void> releaseChannel(String channelId) {
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final int previousLength = items.length;
      items.removeWhere(
        (MeshOfflineQueuedMessage item) => item.channelId == channelId,
      );
      if (items.length != previousLength) {
        await _persistUnlocked(items);
        _notifyChanged();
      }
    });
  }

  Future<void> rename({
    required String fromMessageId,
    required String toMessageId,
  }) {
    if (fromMessageId == toMessageId) {
      return Future<void>.value();
    }
    return _synchronized(() async {
      final DateTime now = _clock().toUtc();
      final List<MeshOfflineQueuedMessage> items = await _loadUnlocked(now);
      final int fromIndex = items.indexWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == fromMessageId,
      );
      if (fromIndex < 0) {
        return;
      }
      final MeshOfflineQueuedMessage current = items[fromIndex];
      items.removeWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == toMessageId,
      );
      final int updatedIndex = items.indexWhere(
        (MeshOfflineQueuedMessage item) => item.messageId == fromMessageId,
      );
      if (updatedIndex < 0) {
        return;
      }
      items[updatedIndex] = MeshOfflineQueuedMessage(
        messageId: toMessageId,
        channelId: current.channelId,
        spaceId: current.spaceId,
        recipientUserIds: current.recipientUserIds,
        kind: current.kind,
        bodyJson: current.bodyJson,
        createdAt: current.createdAt,
        expiresAt: current.expiresAt,
        attachmentBytes: current.attachmentBytes,
      );
      await _persistUnlocked(items);
      _notifyChanged();
    });
  }

  Future<MeshOfflineQueueMutationResult> updateContent({
    required String messageId,
    required String content,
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
      String encodedBody;
      try {
        final Object? decoded = jsonDecode(current.bodyJson);
        if (decoded is Map<Object?, Object?>) {
          final Map<String, dynamic> body = <String, dynamic>{};
          for (final MapEntry<Object?, Object?> entry in decoded.entries) {
            final Object? key = entry.key;
            if (key is String) {
              body[key] = entry.value;
            }
          }
          if (content.isEmpty) {
            body.remove('content');
          } else {
            body['content'] = content;
          }
          encodedBody = jsonEncode(body);
        } else {
          encodedBody = jsonEncode(<String, dynamic>{'content': content});
        }
      } on Object {
        encodedBody = jsonEncode(<String, dynamic>{'content': content});
      }
      final MeshOfflineQueuedMessage updated = current.copyWith(
        bodyJson: encodedBody,
      );
      final MeshOfflineQueueFailure? failure = _snapshotUnlocked(items)
          .capacityFailureFor(
            messageId: messageId,
            channelId: current.channelId,
            sizeBytes: updated.sizeBytes,
          );
      if (failure != null) {
        return _result(items, failure);
      }
      items[index] = updated;
      await _persistUnlocked(items);
      _notifyChanged();
      return _result(items);
    });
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
      _notifyChanged();
    }
    return items;
  }

  Future<List<MeshOfflineQueuedMessage>> _readUnlocked() async {
    final File file = await _quotaFile();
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
          // Skip a malformed entry; the rest of the quota stays usable.
        }
      }
      return items;
    } on Object {
      return <MeshOfflineQueuedMessage>[];
    }
  }

  Future<void> _persistUnlocked(List<MeshOfflineQueuedMessage> items) async {
    final File file = await _quotaFile();
    final Directory dir = file.parent;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final File temp = File('${file.path}.tmp');
    final String encoded = jsonEncode(<String, Object?>{
      'version': _kLocalSendQuotaVersion,
      'items': items
          .map((MeshOfflineQueuedMessage item) => item.toStorageJson())
          .toList(growable: false),
    });
    await temp.writeAsString(encoded, flush: true);
    await temp.rename(file.path);
  }

  Future<File> _quotaFile() async {
    final Directory root = _rootOverride ?? await _defaultRoot();
    return File(p.join(root.path, _kLocalSendQuotaFileName));
  }

  Future<Directory> _defaultRoot() async {
    final Directory support = await getApplicationSupportDirectory();
    final String safeUserId = userId.replaceAll(
      RegExp(r'[^A-Za-z0-9_.-]'),
      '_',
    );
    return Directory(p.join(support.path, 'central_send_quota', safeUserId));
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
    int totalBytes = 0;
    for (final MeshOfflineQueuedMessage item in items) {
      counts[item.channelId] = (counts[item.channelId] ?? 0) + 1;
      totalBytes += item.sizeBytes;
    }
    return MeshOfflineQueueSnapshot(
      items: List<MeshOfflineQueuedMessage>.unmodifiable(items),
      totalBytes: totalBytes,
      globalQuotaBytes: kMeshOfflineGlobalQuotaBytes,
      maxMessagesPerChannel: kMeshOfflineMaxMessagesPerChannel,
      channelMessageCounts: Map<String, int>.unmodifiable(counts),
    );
  }
}
