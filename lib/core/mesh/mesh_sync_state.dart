import 'package:flutter/foundation.dart';

enum MeshSyncScopeKind { guild, groupDm }

@immutable
class MeshSyncScope {
  const MeshSyncScope._(this.kind, this.id);

  const MeshSyncScope.guild(String guildId)
    : this._(MeshSyncScopeKind.guild, guildId);

  const MeshSyncScope.groupDm(String channelId)
    : this._(MeshSyncScopeKind.groupDm, channelId);

  final MeshSyncScopeKind kind;
  final String id;

  String get key => '${kind.name}:$id';

  @override
  bool operator ==(Object other) =>
      other is MeshSyncScope && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'MeshSyncScope($key)';
}

enum MeshSyncReason { desync, join }

enum MeshSyncStatus { synced, desynced, syncing, waitingForSeeders, joining }

@immutable
class MeshSpaceSyncState {
  const MeshSpaceSyncState({
    required this.scope,
    this.status = MeshSyncStatus.synced,
    this.reason = MeshSyncReason.desync,
    this.channelId,
    this.progress = 0,
    this.updatedAt,
  });

  final MeshSyncScope scope;
  final MeshSyncStatus status;
  final MeshSyncReason reason;
  final String? channelId;
  final double progress;
  final DateTime? updatedAt;

  bool get isVisible => status != MeshSyncStatus.synced;

  bool get isPending => status != MeshSyncStatus.synced;

  bool get isWaiting => status == MeshSyncStatus.waitingForSeeders;

  bool get isJoining =>
      reason == MeshSyncReason.join &&
      (status == MeshSyncStatus.joining ||
          status == MeshSyncStatus.waitingForSeeders ||
          status == MeshSyncStatus.syncing);

  bool get isDesynced =>
      reason == MeshSyncReason.desync &&
      (status == MeshSyncStatus.desynced ||
          status == MeshSyncStatus.syncing ||
          status == MeshSyncStatus.waitingForSeeders);

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'scope_kind': scope.kind.name,
      'scope_id': scope.id,
      'status': status.name,
      'reason': reason.name,
      if (channelId != null) 'channel_id': channelId,
      'progress': progress,
      if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
    };
  }

  static MeshSpaceSyncState? fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) {
      return null;
    }
    final Object? kindRaw = raw['scope_kind'];
    final Object? scopeIdRaw = raw['scope_id'];
    final Object? statusRaw = raw['status'];
    final Object? reasonRaw = raw['reason'];
    if (kindRaw is! String || scopeIdRaw is! String || scopeIdRaw.isEmpty) {
      return null;
    }
    MeshSyncScopeKind kind;
    MeshSyncStatus status;
    MeshSyncReason reason;
    try {
      kind = MeshSyncScopeKind.values.byName(kindRaw);
      status = MeshSyncStatus.values.byName(
        statusRaw is String ? statusRaw : MeshSyncStatus.synced.name,
      );
      reason = MeshSyncReason.values.byName(
        reasonRaw is String ? reasonRaw : MeshSyncReason.desync.name,
      );
    } on ArgumentError {
      return null;
    }
    final Object? channelIdRaw = raw['channel_id'];
    final String? channelId = channelIdRaw is String && channelIdRaw.isNotEmpty
        ? channelIdRaw
        : null;
    final Object? progressRaw = raw['progress'];
    final double progress = progressRaw is num
        ? progressRaw.toDouble().clamp(0, 1)
        : 0;
    final Object? updatedAtRaw = raw['updated_at'];
    final DateTime? updatedAt = updatedAtRaw is String
        ? DateTime.tryParse(updatedAtRaw)?.toUtc()
        : null;
    return MeshSpaceSyncState(
      scope: MeshSyncScope._(kind, scopeIdRaw),
      status: status,
      reason: reason,
      channelId: channelId,
      progress: progress,
      updatedAt: updatedAt,
    );
  }
}

@immutable
class MeshMissingMessage {
  const MeshMissingMessage({
    required this.id,
    required this.channelId,
    required this.timestamp,
    this.authorId,
    this.authorName,
  });

  final String id;
  final String channelId;
  final DateTime timestamp;
  final String? authorId;
  final String? authorName;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'channel_id': channelId,
      'timestamp': timestamp.toUtc().toIso8601String(),
      if (authorId != null) 'author_id': authorId,
      if (authorName != null) 'author_name': authorName,
    };
  }

  static MeshMissingMessage? fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) {
      return null;
    }
    final Object? id = raw['id'];
    final Object? channelId = raw['channel_id'];
    final Object? timestampRaw = raw['timestamp'];
    if (id is! String ||
        id.isEmpty ||
        channelId is! String ||
        channelId.isEmpty ||
        timestampRaw is! String) {
      return null;
    }
    final DateTime? timestamp = DateTime.tryParse(timestampRaw);
    if (timestamp == null) {
      return null;
    }
    final Object? authorIdRaw = raw['author_id'];
    final Object? authorNameRaw = raw['author_name'];
    return MeshMissingMessage(
      id: id,
      channelId: channelId,
      timestamp: timestamp.toUtc(),
      authorId: authorIdRaw is String && authorIdRaw.isNotEmpty
          ? authorIdRaw
          : null,
      authorName: authorNameRaw is String && authorNameRaw.isNotEmpty
          ? authorNameRaw
          : null,
    );
  }
}

int compareMeshMissingMessages(MeshMissingMessage a, MeshMissingMessage b) {
  final int byTime = a.timestamp.compareTo(b.timestamp);
  if (byTime != 0) {
    return byTime;
  }
  return a.id.compareTo(b.id);
}

@immutable
class MeshSyncRegistryState {
  const MeshSyncRegistryState({
    this.spaces = const <String, MeshSpaceSyncState>{},
    this.missingByChannel = const <String, List<MeshMissingMessage>>{},
  });

  final Map<String, MeshSpaceSyncState> spaces;
  final Map<String, List<MeshMissingMessage>> missingByChannel;

  MeshSpaceSyncState? stateForScope(MeshSyncScope scope) => spaces[scope.key];

  List<MeshMissingMessage> missingForChannel(String channelId) =>
      missingByChannel[channelId] ?? const <MeshMissingMessage>[];

  MeshSyncRegistryState copyWith({
    Map<String, MeshSpaceSyncState>? spaces,
    Map<String, List<MeshMissingMessage>>? missingByChannel,
  }) {
    return MeshSyncRegistryState(
      spaces: spaces ?? this.spaces,
      missingByChannel: missingByChannel ?? this.missingByChannel,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'version': 1,
      'spaces': <String, Object?>{
        for (final MapEntry<String, MeshSpaceSyncState> entry in spaces.entries)
          entry.key: entry.value.toJson(),
      },
      'missing': <String, Object?>{
        for (final MapEntry<String, List<MeshMissingMessage>> entry
            in missingByChannel.entries)
          entry.key: <Map<String, Object?>>[
            for (final MeshMissingMessage message in entry.value)
              message.toJson(),
          ],
      },
    };
  }

  static MeshSyncRegistryState fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) {
      return const MeshSyncRegistryState();
    }
    final Map<String, MeshSpaceSyncState> spaces =
        <String, MeshSpaceSyncState>{};
    final Object? spacesRaw = raw['spaces'];
    if (spacesRaw is Map<Object?, Object?>) {
      for (final MapEntry<Object?, Object?> entry in spacesRaw.entries) {
        final MeshSpaceSyncState? parsed = MeshSpaceSyncState.fromJson(
          entry.value,
        );
        if (entry.key is String && parsed != null) {
          final String key = entry.key! as String;
          if (key != parsed.scope.key) {
            continue;
          }
          spaces[key] = parsed;
        }
      }
    }
    final Map<String, List<MeshMissingMessage>> missing =
        <String, List<MeshMissingMessage>>{};
    final Object? missingRaw = raw['missing'];
    if (missingRaw is Map<Object?, Object?>) {
      for (final MapEntry<Object?, Object?> entry in missingRaw.entries) {
        if (entry.key is! String || entry.value is! List<Object?>) {
          continue;
        }
        final List<MeshMissingMessage> parsed = <MeshMissingMessage>[];
        for (final Object? item in entry.value! as List<Object?>) {
          final MeshMissingMessage? message = MeshMissingMessage.fromJson(item);
          if (message != null && message.channelId == entry.key) {
            parsed.add(message);
          }
        }
        if (parsed.isNotEmpty) {
          parsed.sort(compareMeshMissingMessages);
          missing[entry.key! as String] = List<MeshMissingMessage>.unmodifiable(
            parsed,
          );
        }
      }
    }
    return MeshSyncRegistryState(
      spaces: Map<String, MeshSpaceSyncState>.unmodifiable(spaces),
      missingByChannel: Map<String, List<MeshMissingMessage>>.unmodifiable(
        missing,
      ),
    );
  }
}
