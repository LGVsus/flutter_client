import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('fluxer_app/mesh');

bool get isFluxerMeshSupported => Platform.isAndroid;

class MeshNodeIdentity {
  const MeshNodeIdentity({
    required this.userId,
    required this.nodeId,
    required this.signingPublicKey,
    required this.encryptionPublicKey,
  });

  factory MeshNodeIdentity.fromMap(Map<Object?, Object?> map) {
    return MeshNodeIdentity(
      userId: _asString(map['user_id']),
      nodeId: _asString(map['node_id']),
      signingPublicKey: _asString(map['signing_public_key']),
      encryptionPublicKey: _asString(map['encryption_public_key']),
    );
  }

  final String userId;
  final String nodeId;
  final String signingPublicKey;
  final String encryptionPublicKey;
}

class MeshRegistration {
  const MeshRegistration({
    required this.nodeId,
    required this.status,
    required this.created,
  });

  factory MeshRegistration.fromMap(Map<Object?, Object?> map) {
    return MeshRegistration(
      nodeId: _asString(map['node_id']),
      status: _asString(map['status']),
      created: _asBool(map['created']),
    );
  }

  final String nodeId;
  final String status;
  final bool created;
}

class MeshSeederEntry {
  const MeshSeederEntry({required this.nodeId, required this.descriptor});

  factory MeshSeederEntry.fromMap(Map<Object?, Object?> map) {
    return MeshSeederEntry(
      nodeId: _asString(map['node_id']),
      descriptor: _asString(map['descriptor']),
    );
  }

  final String nodeId;
  final String descriptor;
}

class MeshSwarmEntry {
  const MeshSwarmEntry({
    required this.nodeId,
    required this.role,
    required this.bitfield,
    required this.descriptor,
  });

  factory MeshSwarmEntry.fromMap(Map<Object?, Object?> map) {
    return MeshSwarmEntry(
      nodeId: _asString(map['node_id']),
      role: _asString(map['role']),
      bitfield: _asStringOrNull(map['bitfield']),
      descriptor: _asString(map['descriptor']),
    );
  }

  final String nodeId;
  final String role;
  final String? bitfield;
  final String descriptor;
}

class MeshRelaySignal {
  const MeshRelaySignal({
    required this.id,
    required this.from,
    required this.payload,
    required this.at,
  });

  factory MeshRelaySignal.fromMap(Map<Object?, Object?> map) {
    return MeshRelaySignal(
      id: _asString(map['id']),
      from: _asString(map['from']),
      payload: _asString(map['payload']),
      at: _asInt(map['at']),
    );
  }

  final String id;
  final String from;
  final String payload;
  final int at;
}

class MeshGroupMember {
  const MeshGroupMember({
    required this.userId,
    required this.deviceId,
    required this.encryptionPublicKey,
  });

  factory MeshGroupMember.fromMap(Map<Object?, Object?> map) {
    return MeshGroupMember(
      userId: _asString(map['user_id']),
      deviceId: _asString(map['device_id']),
      encryptionPublicKey: _asString(map['encryption_public_key']),
    );
  }

  final String userId;
  final String deviceId;
  final String encryptionPublicKey;
}

class MeshGroup {
  const MeshGroup({
    required this.spaceId,
    required this.kind,
    required this.name,
    required this.adminUserId,
    required this.members,
  });

  factory MeshGroup.fromMap(Map<Object?, Object?> map) {
    return MeshGroup(
      spaceId: _asString(map['space_id']),
      kind: _asString(map['kind']),
      name: _asString(map['name']),
      adminUserId: _asString(map['admin_user_id']),
      members: _asList(map['members'])
          .map((Object? member) => MeshGroupMember.fromMap(_asMap(member)))
          .toList(growable: false),
    );
  }

  final String spaceId;
  final String kind;
  final String name;
  final String adminUserId;
  final List<MeshGroupMember> members;
}

const int meshAttachmentDefaultChunkBytes = 256 * 1024;
const int meshAttachmentMaxBytes = 16 * 1024 * 1024;
const int meshAttachmentMaxTotalBytes = 32 * 1024 * 1024;
const int meshAttachmentMaxCount = 10;

class MeshAttachment {
  const MeshAttachment({
    required this.id,
    required this.filename,
    required this.contentType,
    required this.size,
    required this.sha256,
    required this.chunkSize,
    required this.chunkCount,
    this.description,
    this.placeholder,
    this.width,
    this.height,
    this.durationMs,
    this.waveform,
    this.flags = 0,
  });

  factory MeshAttachment.fromMap(Map<Object?, Object?> map) {
    return MeshAttachment(
      id: _asString(map['id']),
      filename: _asString(map['filename']),
      contentType: _asString(map['content_type']),
      size: _asInt(map['size']),
      sha256: _asString(map['sha256']),
      chunkSize: _asInt(map['chunk_size']),
      chunkCount: _asInt(map['chunk_count']),
      description: _asStringOrNull(map['description']),
      placeholder: _asStringOrNull(map['placeholder']),
      width: _asIntOrNull(map['width']),
      height: _asIntOrNull(map['height']),
      durationMs: _asIntOrNull(map['duration_ms']),
      waveform: _asStringOrNull(map['waveform']),
      flags: _asIntOrNull(map['flags']) ?? 0,
    );
  }

  final String id;
  final String filename;
  final String contentType;
  final int size;
  final String sha256;
  final int chunkSize;
  final int chunkCount;
  final String? description;
  final String? placeholder;
  final int? width;
  final int? height;
  final int? durationMs;
  final String? waveform;
  final int flags;
}

class MeshOutgoingAttachment {
  const MeshOutgoingAttachment({
    required this.filename,
    required this.contentType,
    required this.data,
    this.description,
    this.placeholder,
    this.width,
    this.height,
    this.durationMs,
    this.waveform,
    this.flags = 0,
    this.chunkSize = meshAttachmentDefaultChunkBytes,
  });

  final String filename;
  final String contentType;
  final Uint8List data;
  final String? description;
  final String? placeholder;
  final int? width;
  final int? height;
  final int? durationMs;
  final String? waveform;
  final int flags;
  final int chunkSize;
}

enum MeshAttachmentAvailability {
  notDownloaded,
  partial,
  complete;

  static MeshAttachmentAvailability fromWire(Object? value) {
    return switch (value) {
      'complete' => MeshAttachmentAvailability.complete,
      'partial' => MeshAttachmentAvailability.partial,
      _ => MeshAttachmentAvailability.notDownloaded,
    };
  }
}

enum MeshAttachmentDownloadResult {
  complete,
  corrupt,
  incomplete,
  unknownAttachment,
  noTransport;

  static MeshAttachmentDownloadResult fromWire(Object? value) {
    return switch (value) {
      'complete' => MeshAttachmentDownloadResult.complete,
      'corrupt' => MeshAttachmentDownloadResult.corrupt,
      'unknown_attachment' => MeshAttachmentDownloadResult.unknownAttachment,
      'no_transport' => MeshAttachmentDownloadResult.noTransport,
      _ => MeshAttachmentDownloadResult.incomplete,
    };
  }
}

class MeshAttachmentStatus {
  const MeshAttachmentStatus({
    required this.receivedChunks,
    required this.chunkCount,
    this.availability = MeshAttachmentAvailability.notDownloaded,
    this.seeding = false,
  });

  factory MeshAttachmentStatus.fromMap(Map<Object?, Object?> map) {
    return MeshAttachmentStatus(
      receivedChunks: _asInt(map['received_chunks']),
      chunkCount: _asInt(map['chunk_count']),
      availability: MeshAttachmentAvailability.fromWire(map['availability']),
      seeding: map['seeding'] == true,
    );
  }

  final int receivedChunks;
  final int chunkCount;
  final MeshAttachmentAvailability availability;

  /// Whether this node claims to hold the complete file and serves it to peers.
  final bool seeding;

  bool get isComplete => receivedChunks == chunkCount;
}

class MeshMessage {
  const MeshMessage({
    required this.eventId,
    required this.spaceId,
    required this.epoch,
    required this.origin,
    required this.seq,
    required this.authorUserId,
    required this.authorDeviceId,
    required this.content,
    required this.createdAt,
    required this.replyTo,
    required this.editedAt,
    required this.contentEventId,
    required this.deletedAt,
    required this.deleteEventId,
    this.attachments = const <MeshAttachment>[],
  });

  factory MeshMessage.fromMap(Map<Object?, Object?> map) {
    return MeshMessage(
      eventId: _asString(map['event_id']),
      spaceId: _asString(map['space_id']),
      epoch: _asInt(map['epoch']),
      origin: _asString(map['origin']),
      seq: _asInt(map['seq']),
      authorUserId: _asString(map['author_user_id']),
      authorDeviceId: _asString(map['author_device_id']),
      content: _asString(map['content']),
      createdAt: _asString(map['created_at']),
      replyTo: _asStringOrNull(map['reply_to']),
      editedAt: _asStringOrNull(map['edited_at']),
      contentEventId: _asString(map['content_event_id']),
      deletedAt: _asStringOrNull(map['deleted_at']),
      deleteEventId: _asStringOrNull(map['delete_event_id']),
      attachments: _asListOrEmpty(map['attachments'])
          .map(
            (Object? attachment) => MeshAttachment.fromMap(_asMap(attachment)),
          )
          .toList(growable: false),
    );
  }

  final String eventId;
  final String spaceId;
  final int epoch;
  final String origin;
  final int seq;
  final String authorUserId;
  final String authorDeviceId;
  final String content;
  final String createdAt;
  final String? replyTo;
  final String? editedAt;
  final String contentEventId;
  final String? deletedAt;
  final String? deleteEventId;
  final List<MeshAttachment> attachments;

  bool get isDeleted => deletedAt != null;
}

class MeshNodeStatus {
  const MeshNodeStatus({
    required this.identity,
    required this.outboxSize,
    required this.inboxSize,
    required this.groupCount,
    required this.eventCount,
  });

  factory MeshNodeStatus.fromMap(Map<Object?, Object?> map) {
    return MeshNodeStatus(
      identity: MeshNodeIdentity.fromMap(_asMap(map['identity'])),
      outboxSize: _asInt(map['outbox_size']),
      inboxSize: _asInt(map['inbox_size']),
      groupCount: _asInt(map['group_count']),
      eventCount: _asInt(map['event_count']),
    );
  }

  final MeshNodeIdentity identity;
  final int outboxSize;
  final int inboxSize;
  final int groupCount;
  final int eventCount;
}

class MeshSyncErrorInfo {
  const MeshSyncErrorInfo({
    required this.type,
    required this.code,
    required this.message,
  });

  factory MeshSyncErrorInfo.fromMap(Map<Object?, Object?> map) {
    return MeshSyncErrorInfo(
      type: _asString(map['type']),
      code: _asStringOrNull(map['code']),
      message: _asString(map['message']),
    );
  }

  final String type;
  final String? code;
  final String message;
}

class MeshPublishSummary {
  const MeshPublishSummary({
    required this.accepted,
    required this.duplicates,
    required this.remaining,
    required this.error,
    required this.nextRetryAtMs,
    required this.exhausted,
  });

  factory MeshPublishSummary.fromMap(Map<Object?, Object?> map) {
    final Object? error = map['error'];
    return MeshPublishSummary(
      accepted: _asInt(map['accepted']),
      duplicates: _asInt(map['duplicates']),
      remaining: _asInt(map['remaining']),
      error: error == null ? null : MeshSyncErrorInfo.fromMap(_asMap(error)),
      nextRetryAtMs: _asIntOrNull(map['next_retry_at_ms']),
      exhausted: _asBool(map['exhausted']),
    );
  }

  final int accepted;
  final int duplicates;
  final int remaining;
  final MeshSyncErrorInfo? error;
  final int? nextRetryAtMs;
  final bool exhausted;
}

class MeshPullSummary {
  const MeshPullSummary({
    required this.origin,
    required this.applied,
    required this.duplicates,
    required this.deferred,
    required this.ignored,
    required this.skippedUnknownSpace,
    required this.cursor,
    required this.error,
  });

  factory MeshPullSummary.fromMap(Map<Object?, Object?> map) {
    final Object? error = map['error'];
    return MeshPullSummary(
      origin: _asString(map['origin']),
      applied: _asInt(map['applied']),
      duplicates: _asInt(map['duplicates']),
      deferred: _asInt(map['deferred']),
      ignored: _asInt(map['ignored']),
      skippedUnknownSpace: _asInt(map['skipped_unknown_space']),
      cursor: _asInt(map['cursor']),
      error: error == null ? null : MeshSyncErrorInfo.fromMap(_asMap(error)),
    );
  }

  final String origin;
  final int applied;
  final int duplicates;
  final int deferred;
  final int ignored;
  final int skippedUnknownSpace;
  final int cursor;
  final MeshSyncErrorInfo? error;
}

class MeshSyncSummary {
  const MeshSyncSummary({required this.publish, required this.pulls});

  factory MeshSyncSummary.fromMap(Map<Object?, Object?> map) {
    return MeshSyncSummary(
      publish: MeshPublishSummary.fromMap(_asMap(map['publish'])),
      pulls: _asList(map['pulls'])
          .map((Object? pull) => MeshPullSummary.fromMap(_asMap(pull)))
          .toList(growable: false),
    );
  }

  final MeshPublishSummary publish;
  final List<MeshPullSummary> pulls;

  bool get ok =>
      publish.error == null &&
      pulls.every((MeshPullSummary pull) => pull.error == null);
}

class MeshUserTransferStats {
  const MeshUserTransferStats({
    required this.userId,
    required this.sentBytes,
    required this.receivedBytes,
    required this.sentEvents,
    required this.receivedEvents,
  });

  factory MeshUserTransferStats.fromMap(Map<Object?, Object?> map) {
    return MeshUserTransferStats(
      userId: _asString(map['user_id']),
      sentBytes: _asInt(map['sent_bytes']),
      receivedBytes: _asInt(map['received_bytes']),
      sentEvents: _asInt(map['sent_events']),
      receivedEvents: _asInt(map['received_events']),
    );
  }

  final String userId;
  final int sentBytes;
  final int receivedBytes;
  final int sentEvents;
  final int receivedEvents;
}

class MeshSpaceTransferStats {
  const MeshSpaceTransferStats({
    required this.spaceId,
    required this.kind,
    required this.name,
    required this.totalBytes,
    required this.totalEvents,
    required this.users,
  });

  factory MeshSpaceTransferStats.fromMap(Map<Object?, Object?> map) {
    return MeshSpaceTransferStats(
      spaceId: _asString(map['space_id']),
      kind: _asString(map['kind']),
      name: _asString(map['name']),
      totalBytes: _asInt(map['total_bytes']),
      totalEvents: _asInt(map['total_events']),
      users: _asList(map['users'])
          .map((Object? user) => MeshUserTransferStats.fromMap(_asMap(user)))
          .toList(growable: false),
    );
  }

  final String spaceId;
  final String kind;
  final String name;
  final int totalBytes;
  final int totalEvents;
  final List<MeshUserTransferStats> users;
}

class MeshTransferStats {
  const MeshTransferStats({
    required this.spaces,
    required this.users,
    required this.totalBytes,
    required this.totalEvents,
    this.hiddenUserIds = const <String>[],
  });

  static const MeshTransferStats empty = MeshTransferStats(
    spaces: <MeshSpaceTransferStats>[],
    users: <MeshUserTransferStats>[],
    totalBytes: 0,
    totalEvents: 0,
  );

  factory MeshTransferStats.fromMap(Map<Object?, Object?> map) {
    return MeshTransferStats(
      spaces: _asList(map['spaces'])
          .map((Object? space) => MeshSpaceTransferStats.fromMap(_asMap(space)))
          .toList(growable: false),
      users: _asList(map['users'])
          .map((Object? user) => MeshUserTransferStats.fromMap(_asMap(user)))
          .toList(growable: false),
      totalBytes: _asInt(map['total_bytes']),
      totalEvents: _asInt(map['total_events']),
      hiddenUserIds: _asList(
        map['hidden_user_ids'],
      ).whereType<String>().toList(growable: false),
    );
  }

  final List<MeshSpaceTransferStats> spaces;
  final List<MeshUserTransferStats> users;
  final int totalBytes;
  final int totalEvents;
  final List<String> hiddenUserIds;

  bool isUserTrafficVisible(String userId) => !hiddenUserIds.contains(userId);

  MeshUserTransferStats? userStatsFor(String userId) {
    for (final MeshUserTransferStats user in users) {
      if (user.userId == userId) {
        return user;
      }
    }
    return null;
  }

  MeshSpaceTransferStats? spaceStatsFor(String spaceId) {
    for (final MeshSpaceTransferStats space in spaces) {
      if (space.spaceId == spaceId) {
        return space;
      }
    }
    return null;
  }
}

class MeshInboxDevice {
  const MeshInboxDevice({
    required this.userId,
    required this.nodeId,
    required this.signingPublicKey,
    required this.encryptionPublicKey,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MeshInboxDevice.fromMap(Map<Object?, Object?> map) {
    return MeshInboxDevice(
      userId: _asString(map['user_id']),
      nodeId: _asString(map['node_id']),
      signingPublicKey: _asString(map['signing_public_key']),
      encryptionPublicKey: _asString(map['encryption_public_key']),
      createdAt: _asString(map['created_at']),
      updatedAt: _asString(map['updated_at']),
    );
  }

  final String userId;
  final String nodeId;
  final String signingPublicKey;
  final String encryptionPublicKey;
  final String createdAt;
  final String updatedAt;
}

class MeshInboxDeviceRegistration {
  const MeshInboxDeviceRegistration({
    required this.device,
    required this.created,
  });

  factory MeshInboxDeviceRegistration.fromMap(Map<Object?, Object?> map) {
    return MeshInboxDeviceRegistration(
      device: MeshInboxDevice.fromMap(_asMap(map['device'])),
      created: _asBool(map['created']),
    );
  }

  final MeshInboxDevice device;
  final bool created;
}

class MeshInboxTargetStatus {
  const MeshInboxTargetStatus({
    required this.anyTarget,
    required this.onlineTarget,
  });

  factory MeshInboxTargetStatus.fromMap(Map<Object?, Object?> map) {
    return MeshInboxTargetStatus(
      anyTarget: _asBool(map['any_target']),
      onlineTarget: _asBool(map['online_target']),
    );
  }

  final bool anyTarget;
  final bool onlineTarget;
}

class MeshInboxEntry {
  const MeshInboxEntry({
    required this.messageId,
    required this.senderNodeId,
    required this.spaceId,
    required this.envelope,
    required this.expiresAt,
    required this.targetCount,
  });

  factory MeshInboxEntry.fromMap(Map<Object?, Object?> map) {
    return MeshInboxEntry(
      messageId: _asString(map['message_id']),
      senderNodeId: _asString(map['sender_node_id']),
      spaceId: _asString(map['space_id']),
      envelope: _asString(map['envelope']),
      expiresAt: _asString(map['expires_at']),
      targetCount: _asInt(map['target_count']),
    );
  }

  final String messageId;
  final String senderNodeId;
  final String spaceId;
  final String envelope;
  final String expiresAt;
  final int targetCount;
}

class MeshInboxPullPage {
  const MeshInboxPullPage({required this.entries, required this.hasMore});

  factory MeshInboxPullPage.fromMap(Map<Object?, Object?> map) {
    return MeshInboxPullPage(
      entries: _asList(map['entries'])
          .map((Object? entry) => MeshInboxEntry.fromMap(_asMap(entry)))
          .toList(growable: false),
      hasMore: _asBool(map['has_more']),
    );
  }

  final List<MeshInboxEntry> entries;
  final bool hasMore;
}

class MeshInboxSentMessage {
  const MeshInboxSentMessage({
    required this.messageId,
    required this.targetCount,
    required this.createdAt,
    required this.expiresAt,
  });

  factory MeshInboxSentMessage.fromMap(Map<Object?, Object?> map) {
    return MeshInboxSentMessage(
      messageId: _asString(map['message_id']),
      targetCount: _asInt(map['target_count']),
      createdAt: _asString(map['created_at']),
      expiresAt: _asString(map['expires_at']),
    );
  }

  final String messageId;
  final int targetCount;
  final String createdAt;
  final String expiresAt;
}

class MeshOpenedInboxMessage {
  const MeshOpenedInboxMessage({
    required this.messageId,
    required this.spaceId,
    required this.senderNodeId,
    required this.kind,
    required this.bodyJson,
    required this.createdAt,
    required this.expiresAt,
  });

  factory MeshOpenedInboxMessage.fromMap(Map<Object?, Object?> map) {
    return MeshOpenedInboxMessage(
      messageId: _asString(map['message_id']),
      spaceId: _asString(map['space_id']),
      senderNodeId: _asString(map['sender_node_id']),
      kind: _asString(map['kind']),
      bodyJson: _asString(map['body_json']),
      createdAt: _asString(map['created_at']),
      expiresAt: _asString(map['expires_at']),
    );
  }

  final String messageId;
  final String spaceId;
  final String senderNodeId;
  final String kind;
  final String bodyJson;
  final String createdAt;
  final String expiresAt;
}

class MeshInboxAckResult {
  const MeshInboxAckResult({required this.remaining, required this.deleted});

  factory MeshInboxAckResult.fromMap(Map<Object?, Object?> map) {
    return MeshInboxAckResult(
      remaining: _asInt(map['remaining']),
      deleted: _asBool(map['deleted']),
    );
  }

  final int remaining;
  final bool deleted;
}

Future<MeshNodeIdentity> initializeMeshNode({
  required String userId,
  required String relayUrl,
}) async {
  final Object? result = await _invoke<Object?>('initialize', <String, Object?>{
    'user_id': userId,
    'relay_url': relayUrl,
  });
  return MeshNodeIdentity.fromMap(_asMap(result));
}

Future<void> configureMeshInbox({
  required String apiBaseUrl,
  required String authToken,
}) async {
  await _invoke<bool>('configureInbox', <String, Object?>{
    'api_base_url': apiBaseUrl,
    'auth_token': authToken,
  });
}

Future<MeshInboxDeviceRegistration> registerMeshInboxDevice() async {
  final Object? result = await _invoke<Object?>('registerInboxDevice');
  return MeshInboxDeviceRegistration.fromMap(_asMap(result));
}

Future<List<MeshInboxDevice>> listMeshInboxDevices() async {
  final Object? result = await _invoke<Object?>('listInboxDevices');
  return _asList(result)
      .map((Object? device) => MeshInboxDevice.fromMap(_asMap(device)))
      .toList(growable: false);
}

Future<bool> revokeMeshInboxDevice({required String nodeId}) async {
  final bool? result = await _invoke<bool>('revokeInboxDevice', <String, Object?>{
    'node_id': nodeId,
  });
  return result ?? false;
}

Future<MeshInboxTargetStatus> meshInboxTargetStatus({
  required String channelId,
  required List<String> recipientUserIds,
}) async {
  final Object? result = await _invoke<Object?>(
    'inboxTargetStatus',
    <String, Object?>{
      'channel_id': channelId,
      'recipient_user_ids': recipientUserIds,
    },
  );
  return MeshInboxTargetStatus.fromMap(_asMap(result));
}

Future<MeshInboxSentMessage> sendMeshInboxMessage({
  required String spaceId,
  required String channelId,
  required List<String> recipientUserIds,
  required String bodyJson,
  String kind = 'message',
  String? messageId,
  int? ttlMs,
}) async {
  final Object? result = await _invoke<Object?>('sendInboxMessage', <String, Object?>{
    'space_id': spaceId,
    'channel_id': channelId,
    'recipient_user_ids': recipientUserIds,
    'kind': kind,
    'body_json': bodyJson,
    if (messageId != null) 'message_id': messageId,
    if (ttlMs != null) 'ttl_ms': ttlMs,
  });
  return MeshInboxSentMessage.fromMap(_asMap(result));
}

Future<MeshInboxPullPage> pullMeshInbox({int? limit}) async {
  final Object? result = await _invoke<Object?>('pullInbox', <String, Object?>{
    if (limit != null) 'limit': limit,
  });
  return MeshInboxPullPage.fromMap(_asMap(result));
}

Future<MeshOpenedInboxMessage> openMeshInboxEnvelope({
  required String envelope,
}) async {
  final Object? result = await _invoke<Object?>('openInboxEnvelope', <String, Object?>{
    'envelope': envelope,
  });
  return MeshOpenedInboxMessage.fromMap(_asMap(result));
}

Future<MeshInboxAckResult> ackMeshInboxMessage({
  required String senderNodeId,
  required String messageId,
}) async {
  final Object? result = await _invoke<Object?>('ackInbox', <String, Object?>{
    'sender_node_id': senderNodeId,
    'message_id': messageId,
  });
  return MeshInboxAckResult.fromMap(_asMap(result));
}

Future<MeshNodeStatus> getMeshNodeStatus() async {
  final Object? result = await _invoke<Object?>('status');
  return MeshNodeStatus.fromMap(_asMap(result));
}

Future<MeshRegistration> registerMeshNode({
  required String registrationSecret,
}) async {
  final Object? result = await _invoke<Object?>('register', <String, Object?>{
    'registration_secret': registrationSecret,
  });
  return MeshRegistration.fromMap(_asMap(result));
}

Future<void> sendMeshSignal({
  required String to,
  required String payload,
}) async {
  await _invoke<void>('sendSignal', <String, Object?>{
    'to': to,
    'payload': payload,
  });
}

Future<void> announceMeshSeeder({
  required String contentKey,
  required String descriptor,
}) async {
  await _invoke<void>('announceSeeder', <String, Object?>{
    'content_key': contentKey,
    'descriptor': descriptor,
  });
}

Future<void> withdrawMeshSeeder({required String contentKey}) async {
  await _invoke<void>('withdrawSeeder', <String, Object?>{
    'content_key': contentKey,
  });
}

Future<List<MeshSeederEntry>> queryMeshSeeders({
  required String contentKey,
}) async {
  final Object? result = await _invoke<Object?>(
    'querySeeders',
    <String, Object?>{'content_key': contentKey},
  );
  return _asList(result)
      .map((Object? seeder) => MeshSeederEntry.fromMap(_asMap(seeder)))
      .toList(growable: false);
}

Future<void> announceMeshSwarm({
  required String contentKey,
  required String role,
  required String descriptor,
  String? bitfield,
}) async {
  await _invoke<void>('announceSwarm', <String, Object?>{
    'content_key': contentKey,
    'role': role,
    'descriptor': descriptor,
    if (bitfield != null) 'bitfield': bitfield,
  });
}

Future<void> withdrawMeshSwarm({required String contentKey}) async {
  await _invoke<void>('withdrawSwarm', <String, Object?>{
    'content_key': contentKey,
  });
}

Future<List<MeshSwarmEntry>> queryMeshSwarm({
  required String contentKey,
}) async {
  final Object? result = await _invoke<Object?>(
    'querySwarm',
    <String, Object?>{'content_key': contentKey},
  );
  return _asList(result)
      .map((Object? peer) => MeshSwarmEntry.fromMap(_asMap(peer)))
      .toList(growable: false);
}

Future<List<MeshRelaySignal>> pollMeshSignals({int? limit, int? waitMs}) async {
  final Map<String, Object?> args = <String, Object?>{};
  if (limit != null) {
    args['limit'] = limit;
  }
  if (waitMs != null) {
    args['wait_ms'] = waitMs;
  }
  final Object? result = await _invoke<Object?>(
    'pollSignals',
    args.isEmpty ? null : args,
  );
  return _asList(result)
      .map((Object? signal) => MeshRelaySignal.fromMap(_asMap(signal)))
      .toList(growable: false);
}

/// Signs opaque content-plane bytes with this node's Ed25519 identity.
Future<String> signMeshContentBytes(Uint8List data) async {
  final String? signature = await _invoke<String>(
    'signContentBytes',
    <String, Object?>{'data': data},
  );
  if (signature == null || signature.isEmpty) {
    throw const FormatException('Native mesh signature was empty');
  }
  return signature;
}

Future<void> trustMeshNode({
  required String nodeId,
  required String signingPublicKey,
}) async {
  await _invoke<void>('trustNode', <String, Object?>{
    'node_id': nodeId,
    'signing_public_key': signingPublicKey,
  });
}

Future<MeshGroup> createMeshGroup({
  required String kind,
  required String name,
}) async {
  final Object? result = await _invoke<Object?>(
    'createGroup',
    <String, Object?>{'kind': kind, 'name': name},
  );
  return MeshGroup.fromMap(_asMap(result));
}

Future<List<MeshGroup>> listMeshGroups() async {
  final Object? result = await _invoke<Object?>('listGroups');
  return _asList(result)
      .map((Object? group) => MeshGroup.fromMap(_asMap(group)))
      .toList(growable: false);
}

Future<String> createMeshGroupInvite({
  required String spaceId,
  required String recipientNodeId,
  required String recipientEncryptionPublicKey,
}) async {
  final String? result =
      await _invoke<String>('createGroupInvite', <String, Object?>{
        'space_id': spaceId,
        'recipient_node_id': recipientNodeId,
        'recipient_encryption_public_key': recipientEncryptionPublicKey,
      });
  if (result == null) {
    throw const FormatException('Native mesh invite response was empty');
  }
  return result;
}

Future<void> acceptMeshGroupInvite({required String inviteJson}) async {
  await _invoke<void>('acceptGroupInvite', <String, Object?>{
    'invite_json': inviteJson,
  });
}

Future<MeshMessage> createMeshMessage({
  required String spaceId,
  required String content,
  List<MeshOutgoingAttachment> attachments = const <MeshOutgoingAttachment>[],
}) async {
  final Object? result = await _invoke<Object?>(
    'createMessage',
    <String, Object?>{
      'space_id': spaceId,
      'content': content,
      if (attachments.isNotEmpty)
        'attachments': attachments
            .map(
              (MeshOutgoingAttachment attachment) => <String, Object?>{
                'filename': attachment.filename,
                'content_type': attachment.contentType,
                'data': attachment.data,
                'description': attachment.description,
                'placeholder': attachment.placeholder,
                'width': attachment.width,
                'height': attachment.height,
                'duration_ms': attachment.durationMs,
                'waveform': attachment.waveform,
                'flags': attachment.flags,
                'chunk_size': attachment.chunkSize,
              },
            )
            .toList(growable: false),
    },
  );
  return MeshMessage.fromMap(_asMap(result));
}

Future<List<MeshMessage>> listMeshMessages({required String spaceId}) async {
  final Object? result = await _invoke<Object?>(
    'listMessages',
    <String, Object?>{'space_id': spaceId},
  );
  return _asList(result)
      .map((Object? message) => MeshMessage.fromMap(_asMap(message)))
      .toList(growable: false);
}

Future<MeshAttachmentStatus> getMeshAttachmentStatus({
  required String messageEventId,
  required String attachmentId,
}) async {
  final Object? result = await _invoke<Object?>(
    'attachmentStatus',
    <String, Object?>{
      'message_event_id': messageEventId,
      'attachment_id': attachmentId,
    },
  );
  return MeshAttachmentStatus.fromMap(_asMap(result));
}

Future<Uint8List?> getMeshAttachmentData({
  required String messageEventId,
  required String attachmentId,
}) {
  return _invoke<Uint8List?>('getAttachmentData', <String, Object?>{
    'message_event_id': messageEventId,
    'attachment_id': attachmentId,
  });
}

/// Content plane: serves one chunk to a peer. Returns null unless this node is seeding.
Future<Uint8List?> serveMeshAttachmentChunk({
  required String messageEventId,
  required String attachmentId,
  required int index,
}) {
  return _invoke<Uint8List?>('serveAttachmentChunk', <String, Object?>{
    'message_event_id': messageEventId,
    'attachment_id': attachmentId,
    'index': index,
  });
}

/// Content plane: stores a chunk received from a peer. False if it fails validation.
Future<bool> storeMeshAttachmentChunk({
  required String messageEventId,
  required String attachmentId,
  required int index,
  required Uint8List data,
}) async {
  final bool? stored =
      await _invoke<bool>('storeAttachmentChunk', <String, Object?>{
        'message_event_id': messageEventId,
        'attachment_id': attachmentId,
        'index': index,
        'data': data,
      });
  return stored ?? false;
}

/// Content plane: verifies the SHA-256 of the downloaded file and starts seeding it.
Future<MeshAttachmentDownloadResult> finishMeshAttachmentDownload({
  required String messageEventId,
  required String attachmentId,
}) async {
  final Object? result = await _invoke<Object?>(
    'finishAttachmentDownload',
    <String, Object?>{
      'message_event_id': messageEventId,
      'attachment_id': attachmentId,
    },
  );
  return MeshAttachmentDownloadResult.fromWire(_asMap(result)['result']);
}

/// Content plane: voluntary stop (or resume) of seeding. Returns the resulting seeding state.
Future<bool> setMeshAttachmentSeeding({
  required String messageEventId,
  required String attachmentId,
  required bool seeding,
}) async {
  final bool? state =
      await _invoke<bool>('setAttachmentSeeding', <String, Object?>{
        'message_event_id': messageEventId,
        'attachment_id': attachmentId,
        'seeding': seeding,
      });
  return state ?? false;
}

Future<MeshPublishSummary> publishPendingMeshEvents() async {
  final Object? result = await _invoke<Object?>('publishPending');
  return MeshPublishSummary.fromMap(_asMap(result));
}

Future<MeshPullSummary> pullMeshOrigin({required String origin}) async {
  final Object? result = await _invoke<Object?>('pullOrigin', <String, Object?>{
    'origin': origin,
  });
  return MeshPullSummary.fromMap(_asMap(result));
}

Future<MeshSyncSummary> syncMeshNode({List<String>? origins}) async {
  final Object? result = await _invoke<Object?>('sync', <String, Object?>{
    if (origins != null) 'origins': origins,
  });
  return MeshSyncSummary.fromMap(_asMap(result));
}

Future<MeshSyncSummary> miniSyncMeshNode({List<String>? origins}) async {
  final Object? result = await _invoke<Object?>('miniSync', <String, Object?>{
    if (origins != null) 'origins': origins,
  });
  return MeshSyncSummary.fromMap(_asMap(result));
}

Future<bool> requeueMeshOutboxEvent({required String eventId}) async {
  final bool? result = await _invoke<bool>('requeueOutbox', <String, Object?>{
    'event_id': eventId,
  });
  return result ?? false;
}

Future<MeshTransferStats> getMeshTransferStats() async {
  final Object? result = await _invoke<Object?>('transferStats');
  return MeshTransferStats.fromMap(_asMap(result));
}

Future<int> setMeshTrafficVisibility({required bool visible}) async {
  final int? changed = await _invoke<int>(
    'setTrafficVisibility',
    <String, Object?>{'visible': visible},
  );
  return changed ?? 0;
}

Future<T?> _invoke<T>(String method, [Map<String, Object?>? arguments]) async {
  if (!isFluxerMeshSupported) {
    throw UnsupportedError('Fluxer mesh is only available on Android');
  }
  return _channel.invokeMethod<T>(method, arguments);
}

Map<Object?, Object?> _asMap(Object? value) {
  if (value is Map<Object?, Object?>) {
    return value;
  }
  throw const FormatException('Expected a map');
}

List<Object?> _asList(Object? value) {
  if (value is List<Object?>) {
    return value;
  }
  throw const FormatException('Expected a list');
}

List<Object?> _asListOrEmpty(Object? value) {
  if (value == null) {
    return const <Object?>[];
  }
  return _asList(value);
}

String _asString(Object? value) {
  if (value is String) {
    return value;
  }
  throw const FormatException('Expected a string');
}

String? _asStringOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  return _asString(value);
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  throw const FormatException('Expected an integer');
}

int? _asIntOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  return _asInt(value);
}

bool _asBool(Object? value) {
  if (value is bool) {
    return value;
  }
  throw const FormatException('Expected a boolean');
}
