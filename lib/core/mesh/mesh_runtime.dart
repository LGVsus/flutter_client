import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/session_authorization_header.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_manifest.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_protocol.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_relay_signaling.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_signaling.dart';
import 'package:fluxer_app/core/mesh/chat/mesh_chat_attachment_store.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_service.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';
import 'package:fluxer_app/core/mesh/mesh_background_sync.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_metadata.dart';
import 'package:fluxer_app/core/storage/attachment_gallery.dart';
import 'package:fluxer_app/core/storage/attachment_storage.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';
import 'package:shared_preferences/shared_preferences.dart';

final Provider<MeshRuntime> meshRuntimeProvider = Provider<MeshRuntime>((
  Ref ref,
) {
  final MeshRuntime runtime = MeshRuntime();
  ref.onDispose(runtime.dispose);
  return runtime;
});

enum MeshSyncPhase { disabled, syncing, synced, outOfSync }

enum MeshChatLocalStorageKind { none, appStorage, userStorage }

class MeshChatDownloadResult {
  const MeshChatDownloadResult({required this.outcome, this.bytes});

  final MeshContentDownloadOutcome outcome;
  final Uint8List? bytes;
}

typedef MeshChatFallbackDownload = Future<Uint8List?> Function();
typedef MeshChatFallbackRangeDownload = Future<Uint8List?> Function(
  int offset,
  int length,
);
typedef MeshOfflineRecipientResolver = Future<List<String>> Function(
  String channelId,
);
typedef MeshOfflineMessageRemovedHandler = Future<void> Function(
  List<MeshOfflineQueuedMessage> messages,
  MeshOfflineQueueRemovalReason reason,
);

enum MeshOfflineQueueRemovalReason { delivered, expired, deleted }

@immutable
class MeshChatAttachmentState {
  const MeshChatAttachmentState({
    this.downloaded = false,
    this.seeding = false,
    this.remoteSeeders = 0,
    this.registeredRemoteSeeders = 0,
    this.remoteLeechers = 0,
    this.localPath,
    this.storedInPrivateStorage = false,
  });

  final bool downloaded;
  final bool seeding;
  final int remoteSeeders;
  final int registeredRemoteSeeders;
  final int remoteLeechers;
  final String? localPath;
  final bool storedInPrivateStorage;

  int get activeSeeders => remoteSeeders + (seeding ? 1 : 0);

  int get registeredSeeders => registeredRemoteSeeders + (seeding ? 1 : 0);

  int get totalSeeders => registeredSeeders;

  int get leechers => remoteLeechers;
}

@immutable
class MeshRuntimeStatus {
  const MeshRuntimeStatus({
    this.phase = MeshSyncPhase.disabled,
    this.nodeId,
    this.outboxCount = 0,
    this.inboxCount = 0,
    this.offlineCount = 0,
    this.groupCount = 0,
    this.eventCount = 0,
    this.lastError,
  });

  final MeshSyncPhase phase;
  final String? nodeId;
  final int outboxCount;
  final int inboxCount;
  final int offlineCount;
  final int groupCount;
  final int eventCount;
  final String? lastError;

  bool get isSyncing => phase == MeshSyncPhase.syncing;
  bool get isOutOfSync => phase == MeshSyncPhase.outOfSync;
  bool get isActive => phase != MeshSyncPhase.disabled;
}

class MeshRuntime {
  final ValueNotifier<MeshRuntimeStatus> status =
      ValueNotifier<MeshRuntimeStatus>(const MeshRuntimeStatus());
  final ValueNotifier<MeshTransferStats> transfers =
      ValueNotifier<MeshTransferStats>(MeshTransferStats.empty);
  final ValueNotifier<int> chatAttachmentStateRevision = ValueNotifier<int>(0);
  final ValueNotifier<int> meshStorageRevision = ValueNotifier<int>(0);

  static const Duration _backgroundSyncInterval = Duration(seconds: 30);
  static const Duration _inboxPollInterval = Duration(seconds: 1);
  static const Duration _seederCountCacheTtl = Duration(seconds: 2);
  static const Duration _pexCacheTtl = Duration(minutes: 5);
  static const Duration _pexPublishCooldown = Duration(seconds: 20);

  Future<void> _queue = Future<void>.value();
  Timer? _backgroundTimer;
  Timer? _inboxPollTimer;
  bool _inboxPullBusy = false;
  bool _inboxFlushScheduled = false;
  Timer? _seederRefreshTimer;
  Future<void> Function(List<MeshOpenedInboxMessage> messages)?
  _inboxMessageHandler;
  MeshOfflineRecipientResolver? _offlineRecipientResolver;
  MeshOfflineMessageRemovedHandler? _offlineMessageRemovedHandler;
  int _generation = 0;
  bool _disposed = false;
  bool _nodeInitialized = false;
  String? _activeUserId;
  String? _activeNodeId;
  String? _activeSigningPublicKey;
  String? _inboxApiBaseUrl;
  String? _inboxAuthToken;
  bool _shareOwnTraffic = true;
  MeshContentService? _content;
  MeshChatAttachmentStore? _chatStore;
  MeshExpressionStore? _expressionStore;
  MeshOfflineQueueStore? _offlineQueue;
  RelayMeshContentSignaling? _contentSignaling;
  StreamSubscription<MeshContentSignalEnvelope>? _contentSignalSubscription;
  Future<void>? _contentDisposeFuture;
  final Set<String> _knownOrigins = <String>{};
  final Map<String, _MeshContentTraffic> _contentTraffic =
      <String, _MeshContentTraffic>{};
  final Map<String, _MeshContentTraffic> _spaceContentTraffic =
      <String, _MeshContentTraffic>{};
  final Map<String, String> _contentSpaceIds = <String, String>{};
  final Map<String, _MeshLiveTransfer> _liveTransfers =
      <String, _MeshLiveTransfer>{};
  final Map<String, DateTime> _expressionNegativeUntil = <String, DateTime>{};
  final Map<String, ({_MeshChatSeederPresence presence, DateTime at})>
  _seederPresenceCache =
      <String, ({_MeshChatSeederPresence presence, DateTime at})>{};
  final Map<String, Future<_MeshChatSeederPresence>> _seederPresenceInFlight =
      <String, Future<_MeshChatSeederPresence>>{};
  final Map<String, Map<String, _MeshPexCacheEntry>> _pexCache =
      <String, Map<String, _MeshPexCacheEntry>>{};
  final Map<String, DateTime> _pexOutboundCooldown = <String, DateTime>{};
  final Set<String> _pexGossipReplied = <String>{};
  final Map<String, Future<MeshChatDownloadResult>> _chatDownloadInFlight =
      <String, Future<MeshChatDownloadResult>>{};
  final Set<String> _chatBackgroundRetryKeys = <String>{};
  final Map<String, Future<File?>> _expressionResolutions =
      <String, Future<File?>>{};
  final Map<String, int> _chatContentGeneration = <String, int>{};
  MeshTransferStats _nativeTransfers = MeshTransferStats.empty;
  String? _contentTrafficLoadedFor;

  Future<void> initializeForUser(
    String userId, {
    bool? shareOwnTraffic,
    String? apiBaseUrl,
    String? authToken,
  }) {
    if (shareOwnTraffic != null) {
      _shareOwnTraffic = shareOwnTraffic;
    }
    final String normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty || _disposed) {
      return Future<void>.value();
    }
    final bool userChanged = _activeUserId != normalizedUserId;
    _activeUserId = normalizedUserId;
    final int generation = ++_generation;
    if (apiBaseUrl != null) {
      _inboxApiBaseUrl = apiBaseUrl.trim().isEmpty ? null : apiBaseUrl.trim();
    }
    if (authToken != null) {
      _inboxAuthToken = authToken.trim().isEmpty ? null : authToken.trim();
    }
    if (userChanged) {
      if (apiBaseUrl == null) _inboxApiBaseUrl = null;
      if (authToken == null) _inboxAuthToken = null;
      _nodeInitialized = false;
      _activeNodeId = null;
      _activeSigningPublicKey = null;
      _cancelBackgroundTimer();
      _cancelInboxPolling();
      _seederRefreshTimer?.cancel();
      _seederRefreshTimer = null;
      _knownOrigins.clear();
      _contentTraffic.clear();
      _spaceContentTraffic.clear();
      _contentSpaceIds.clear();
      _liveTransfers.clear();
      _contentTrafficLoadedFor = null;
      _setTransfers(generation, MeshTransferStats.empty);
      unawaited(_disposeContentPlane());
      _chatStore = null;
      _expressionStore = null;
      _offlineQueue = null;
      _expressionNegativeUntil.clear();
      _expressionResolutions.clear();
      _pexCache.clear();
      _pexOutboundCooldown.clear();
      _pexGossipReplied.clear();
      _chatDownloadInFlight.clear();
      _chatBackgroundRetryKeys.clear();
      _chatContentGeneration.clear();
    }
    if (!isFluxerMeshSupported || !MeshConfig.isConfigured) {
      if (isFluxerMeshSupported) {
        unawaited(stopMeshBackgroundSync());
      }
      _cancelInboxPolling();
      _setStatus(generation, const MeshRuntimeStatus());
      _setTransfers(generation, MeshTransferStats.empty);
      return Future<void>.value();
    }
    if (userChanged) {
      unawaited(_loadContentTraffic(normalizedUserId));
    }
    _setStatus(
      generation,
      MeshRuntimeStatus(
        nodeId: status.value.nodeId,
        phase: MeshSyncPhase.syncing,
      ),
    );
    unawaited(_reconcileBackgroundSync(normalizedUserId, generation));
    return _enqueue(() => _initialize(normalizedUserId, generation));
  }

  Future<void> retrySync() {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return Future<void>.value();
    }
    return initializeForUser(userId);
  }

  void setInboxMessageHandler(
    Future<void> Function(List<MeshOpenedInboxMessage> messages)? handler,
  ) {
    _inboxMessageHandler = handler;
  }

  Future<List<MeshOpenedInboxMessage>> pullInboxMessages({int? limit}) async {
    if (_disposed || !_canSendInbox()) {
      return const <MeshOpenedInboxMessage>[];
    }
    final MeshInboxPullPage page = await pullMeshInbox(limit: limit);
    final List<MeshOpenedInboxMessage> opened = <MeshOpenedInboxMessage>[];
    for (final MeshInboxEntry entry in page.entries) {
      try {
        opened.add(await openMeshInboxEnvelope(envelope: entry.envelope));
      } on Object catch (error) {
        _warn(
          'Inbox envelope open failed message=${entry.messageId}: '
          '${_describeError(error)}',
        );
        try {
          await ackMeshInboxMessage(
            senderNodeId: entry.senderNodeId,
            messageId: entry.messageId,
          );
        } on Object catch (ackError) {
          _warn(
            'Inbox envelope ack failed message=${entry.messageId}: '
            '${_describeError(ackError)}',
          );
        }
      }
    }
    return opened;
  }

  Future<void> ackInboxMessage({
    required String senderNodeId,
    required String messageId,
  }) async {
    if (_disposed || !_canSendInbox()) {
      return;
    }
    await ackMeshInboxMessage(senderNodeId: senderNodeId, messageId: messageId);
  }

  Future<void> _pullInbox(int generation) async {
    if (_inboxPullBusy || !_isCurrent(generation) || !_canSendInbox()) {
      return;
    }
    final Future<void> Function(List<MeshOpenedInboxMessage>)? handler =
        _inboxMessageHandler;
    if (handler == null) {
      return;
    }
    _inboxPullBusy = true;
    try {
      final List<MeshOpenedInboxMessage> opened = await pullInboxMessages();
      if (!_isCurrent(generation) || opened.isEmpty) {
        return;
      }
      await handler(opened);
    } on Object catch (error) {
      _warn('Inbox pull failed: ${_describeError(error)}');
    } finally {
      _inboxPullBusy = false;
    }
  }

  void _scheduleOfflineFlush(int generation) {
    if (_inboxFlushScheduled) {
      return;
    }
    _inboxFlushScheduled = true;
    unawaited(
      _enqueue(() async {
        try {
          if (_isCurrent(generation) && _canSendInbox()) {
            await _flushOfflineQueue(generation);
          }
        } finally {
          _inboxFlushScheduled = false;
        }
      }),
    );
  }

  void _startInboxPolling(int generation) {
    _cancelInboxPolling();
    _inboxPollTimer = Timer.periodic(_inboxPollInterval, (_) {
      if (!_isCurrent(generation) || !_canSendInbox()) {
        return;
      }
      unawaited(_pullInbox(generation));
      _scheduleOfflineFlush(generation);
    });
  }

  void _cancelInboxPolling() {
    _inboxPollTimer?.cancel();
    _inboxPollTimer = null;
  }

  Future<MeshOfflineQueueSnapshot> loadOfflineQueue() async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return MeshOfflineQueueSnapshot.empty;
    }
    return _offlineQueueFor(userId).load();
  }

  Future<MeshOfflineQueueFailure?> offlineQueueCapacityFailure({
    required String channelId,
    required String spaceId,
    required List<String> recipientUserIds,
    required String bodyJson,
    String kind = 'message',
    String? messageId,
    int? ttlMs,
    int attachmentBytes = 0,
  }) async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return null;
    }
    final String resolvedMessageId = messageId ?? _newMeshMessageId();
    final List<String> recipients = _meshRecipientsForUser(
      recipientUserIds,
      userId,
    );
    final int resolvedTtlMs = ttlMs ?? kMeshOfflineMessageTtl.inMilliseconds;
    final DateTime createdAt = DateTime.now().toUtc();
    final DateTime expiresAt = createdAt.add(
      Duration(milliseconds: resolvedTtlMs),
    );
    final MeshOfflineQueuedMessage candidate = MeshOfflineQueuedMessage(
      messageId: resolvedMessageId,
      channelId: channelId,
      spaceId: spaceId,
      recipientUserIds: recipients,
      kind: kind,
      bodyJson: bodyJson,
      createdAt: createdAt,
      expiresAt: expiresAt,
      attachmentBytes: attachmentBytes < 0 ? 0 : attachmentBytes,
    );
    final MeshOfflineQueueSnapshot snapshot = await _offlineQueueFor(userId)
        .load();
    return snapshot.capacityFailureFor(
      messageId: resolvedMessageId,
      channelId: channelId,
      sizeBytes: candidate.sizeBytes,
    );
  }

  Future<MeshOfflineQueueMutationResult> updateOfflineMessage({
    required String messageId,
    required String bodyJson,
    int? attachmentBytes,
  }) async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return const MeshOfflineQueueMutationResult(
        snapshot: MeshOfflineQueueSnapshot.empty,
        failure: MeshOfflineQueueFailure.notFound,
      );
    }
    final MeshOfflineQueueMutationResult result = await _offlineQueueFor(userId)
        .updateMessage(
          messageId: messageId,
          bodyJson: bodyJson,
          attachmentBytes: attachmentBytes,
        );
    if (result.ok) {
      _notifyMeshStorageChanged();
    }
    return result;
  }

  Future<MeshOfflineQueueMutationResult> updateOfflineMessageContent({
    required String messageId,
    required String content,
  }) async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return const MeshOfflineQueueMutationResult(
        snapshot: MeshOfflineQueueSnapshot.empty,
        failure: MeshOfflineQueueFailure.notFound,
      );
    }
    final MeshOfflineQueueStore queue = _offlineQueueFor(userId);
    final MeshOfflineQueueSnapshot snapshot = await queue.load();
    final MeshOfflineQueuedMessage? item = snapshot.items
        .where(
          (MeshOfflineQueuedMessage candidate) =>
              candidate.messageId == messageId,
        )
        .firstOrNull;
    if (item == null) {
      return MeshOfflineQueueMutationResult(
        snapshot: snapshot,
        failure: MeshOfflineQueueFailure.notFound,
      );
    }
    final Object? decoded = jsonDecode(item.bodyJson);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid offline message body');
    }
    final Map<String, Object?> body = Map<String, Object?>.of(decoded);
    body['content'] = content;
    return updateOfflineMessage(
      messageId: messageId,
      bodyJson: jsonEncode(body),
    );
  }

  void setOfflineRecipientResolver(MeshOfflineRecipientResolver? resolver) {
    _offlineRecipientResolver = resolver;
  }

  void setOfflineMessageRemovedHandler(
    MeshOfflineMessageRemovedHandler? handler,
  ) {
    _offlineMessageRemovedHandler = handler;
  }

  Future<MeshOfflineQueueMutationResult> removeOfflineMessage(
    String messageId,
  ) async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return const MeshOfflineQueueMutationResult(
        snapshot: MeshOfflineQueueSnapshot.empty,
        failure: MeshOfflineQueueFailure.notFound,
      );
    }
    final MeshOfflineQueueStore queue = _offlineQueueFor(userId);
    final MeshOfflineQueueSnapshot before = await queue.load();
    final MeshOfflineQueuedMessage? existing = before.items
        .where((MeshOfflineQueuedMessage item) => item.messageId == messageId)
        .firstOrNull;
    final MeshOfflineQueueMutationResult result = await queue.removeMessage(
      messageId,
    );
    if (result.ok && existing != null) {
      await _notifyOfflineMessagesRemoved(<MeshOfflineQueuedMessage>[
        existing,
      ], MeshOfflineQueueRemovalReason.deleted);
    }
    _notifyMeshStorageChanged();
    return result;
  }

  Future<MeshInboxSentMessage?> sendOrQueueMeshMessage({
    required String channelId,
    required String spaceId,
    required List<String> recipientUserIds,
    required String bodyJson,
    String kind = 'message',
    String? messageId,
    int? ttlMs,
    int attachmentBytes = 0,
    bool queueIfUnavailable = true,
  }) async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      throw StateError('Mesh runtime is not initialized');
    }
    final String resolvedMessageId = messageId ?? _newMeshMessageId();
    final List<String> recipients = _meshRecipientsForUser(
      recipientUserIds,
      userId,
    );
    final int resolvedTtlMs = ttlMs ?? kMeshOfflineMessageTtl.inMilliseconds;
    final DateTime createdAt = DateTime.now().toUtc();
    final DateTime expiresAt = createdAt.add(
      Duration(milliseconds: resolvedTtlMs),
    );
    final MeshOfflineQueueStore queue = _offlineQueueFor(userId);
    final MeshOfflineQueueSnapshot before = await queue.load();
    final MeshOfflineQueuedMessage? existing = before.items
        .where(
          (MeshOfflineQueuedMessage item) =>
              item.messageId == resolvedMessageId,
        )
        .firstOrNull;
    if (existing != null) {
      final MeshOfflineQueueMutationResult updated = await queue.updateMessage(
        messageId: resolvedMessageId,
        bodyJson: bodyJson,
        attachmentBytes: attachmentBytes,
      );
      if (!updated.ok) {
        throw MeshOfflineQueueException(updated.failure!);
      }
    }
    if (_canSendInbox()) {
      try {
        final MeshInboxSentMessage sent = await sendMeshInboxMessage(
          spaceId: spaceId,
          channelId: channelId,
          recipientUserIds: recipients,
          bodyJson: bodyJson,
          kind: kind,
          messageId: resolvedMessageId,
          ttlMs: resolvedTtlMs,
        );
        if (existing != null) {
          await queue.removeMessage(resolvedMessageId);
          _notifyMeshStorageChanged();
        }
        return sent;
      } on PlatformException catch (error) {
        if (!_shouldQueueInboxFailure(error.code)) {
          rethrow;
        }
        if (existing != null) {
          _notifyMeshStorageChanged();
          return null;
        }
        if (!queueIfUnavailable) {
          return null;
        }
      }
    } else if (existing != null) {
      _notifyMeshStorageChanged();
      return null;
    }
    if (!queueIfUnavailable) {
      return null;
    }
    final MeshOfflineQueueMutationResult queued = await queue.enqueue(
      MeshOfflineQueuedMessage(
        messageId: resolvedMessageId,
        channelId: channelId,
        spaceId: spaceId,
        recipientUserIds: recipients,
        kind: kind,
        bodyJson: bodyJson,
        createdAt: existing?.createdAt ?? createdAt,
        expiresAt: existing?.expiresAt ?? expiresAt,
        attachmentBytes: attachmentBytes < 0 ? 0 : attachmentBytes,
      ),
    );
    if (!queued.ok) {
      throw MeshOfflineQueueException(queued.failure!);
    }
    _notifyMeshStorageChanged();
    return null;
  }

  Future<MeshInboxTargetStatus> inboxTargetStatus({
    required String channelId,
    required List<String> recipientUserIds,
  }) async {
    const MeshInboxTargetStatus none = MeshInboxTargetStatus(
      anyTarget: false,
      onlineTarget: false,
    );
    final String? userId = _activeUserId;
    if (userId == null || _disposed || !_canSendInbox()) {
      return none;
    }
    final List<String> recipients = _meshRecipientsForUser(
      recipientUserIds,
      userId,
    );
    try {
      return await meshInboxTargetStatus(
        channelId: channelId,
        recipientUserIds: recipients,
      );
    } on Object catch (error) {
      _warn('Mesh target check failed: ${_describeError(error)}');
      return none;
    }
  }

  List<String> _meshRecipientsForUser(
    List<String> recipientUserIds,
    String userId,
  ) {
    final Set<String> recipients = <String>{
      for (final String id in recipientUserIds)
        if (id.trim().isNotEmpty) id.trim(),
      userId,
    };
    return List<String>.unmodifiable(recipients);
  }

  Future<int> _flushOfflineQueue(int generation) async {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return 0;
    }
    final MeshOfflineQueueStore queue = _offlineQueueFor(userId);
    MeshOfflineQueueSnapshot snapshot = await queue.load();
    if (!_isCurrent(generation) || !_canSendInbox()) {
      return snapshot.items.length;
    }
    final DateTime now = DateTime.now().toUtc();
    bool changed = false;
    final List<MeshOfflineQueuedMessage> delivered =
        <MeshOfflineQueuedMessage>[];
    final List<MeshOfflineQueuedMessage> expired = <MeshOfflineQueuedMessage>[];
    for (final MeshOfflineQueuedMessage item in snapshot.items) {
      if (!_isCurrent(generation)) {
        break;
      }
      if (item.isExpired(now)) {
        await queue.removeMessage(item.messageId);
        expired.add(item);
        changed = true;
        continue;
      }
      final List<String> recipients = await _offlineRecipientsFor(item, userId);
      if (recipients.isEmpty) {
        continue;
      }
      try {
        await sendMeshInboxMessage(
          spaceId: item.spaceId,
          channelId: item.channelId,
          recipientUserIds: _meshRecipientsForUser(recipients, userId),
          bodyJson: item.bodyJson,
          kind: item.kind,
          messageId: item.messageId,
          ttlMs: item.remainingTtlMs(now),
        );
        await queue.removeMessage(item.messageId);
        delivered.add(item);
        changed = true;
      } on PlatformException catch (error) {
        if (!_shouldQueueInboxFailure(error.code)) {
          _warn('Offline message ${item.messageId} failed: ${error.code}');
          continue;
        }
        break;
      } on Object catch (error) {
        _warn(
          'Offline message ${item.messageId} failed: ${_describeError(error)}',
        );
        continue;
      }
    }
    if (delivered.isNotEmpty) {
      await _notifyOfflineMessagesRemoved(
        delivered,
        MeshOfflineQueueRemovalReason.delivered,
      );
    }
    if (expired.isNotEmpty) {
      await _notifyOfflineMessagesRemoved(
        expired,
        MeshOfflineQueueRemovalReason.expired,
      );
    }
    if (changed) {
      _notifyMeshStorageChanged();
    }
    snapshot = await queue.load();
    return snapshot.items.length;
  }

  Future<List<String>> _offlineRecipientsFor(
    MeshOfflineQueuedMessage item,
    String userId,
  ) async {
    bool hadSelfRecipient = false;
    final List<String> stored = <String>[];
    for (final String id in item.recipientUserIds) {
      final String trimmed = id.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      if (trimmed == userId) {
        hadSelfRecipient = true;
        continue;
      }
      stored.add(trimmed);
    }
    if (stored.isNotEmpty) {
      return stored;
    }
    final MeshOfflineRecipientResolver? resolver = _offlineRecipientResolver;
    if (resolver != null) {
      try {
        final List<String> resolved = await resolver(item.channelId);
        final List<String> recipients = resolved
            .map((String id) => id.trim())
            .where((String id) => id.isNotEmpty && id != userId)
            .toList(growable: false);
        if (recipients.isNotEmpty) {
          return recipients;
        }
      } on Object catch (error) {
        _warn(
          'Offline recipient resolve failed channel=${item.channelId}: '
          '${_describeError(error)}',
        );
      }
    }
    return hadSelfRecipient ? <String>[userId] : const <String>[];
  }

  Future<void> _notifyOfflineMessagesRemoved(
    List<MeshOfflineQueuedMessage> messages,
    MeshOfflineQueueRemovalReason reason,
  ) async {
    final MeshOfflineMessageRemovedHandler? handler =
        _offlineMessageRemovedHandler;
    if (handler == null || messages.isEmpty) {
      return;
    }
    try {
      await handler(
        List<MeshOfflineQueuedMessage>.unmodifiable(messages),
        reason,
      );
    } on Object catch (error) {
      _warn(
        'Offline message state handler failed (${reason.name}): '
        '${_describeError(error)}',
      );
    }
  }

  bool _canSendInbox() =>
      _nodeInitialized && _inboxApiBaseUrl != null && _inboxAuthToken != null;

  bool _shouldQueueInboxFailure(String code) =>
      code == 'no_target_devices' ||
      code == 'relay_unavailable' ||
      code == 'inbox_not_configured' ||
      code == 'mesh_error';

  MeshOfflineQueueStore _offlineQueueFor(String userId) {
    final MeshOfflineQueueStore? existing = _offlineQueue;
    if (existing != null && existing.userId == userId) {
      return existing;
    }
    final MeshOfflineQueueStore queue = MeshOfflineQueueStore(userId);
    _offlineQueue = queue;
    return queue;
  }

  static String _newMeshMessageId() {
    final int ms = DateTime.now().millisecondsSinceEpoch - 1420070400000;
    final int random = Random.secure().nextInt(1 << 22);
    return ((ms << 22) | random).toString();
  }

  Future<void> setTrafficSharingEnabled(bool visible) {
    _shareOwnTraffic = visible;
    if (!_disposed) {
      transfers.value = _mergeContentTraffic(_nativeTransfers);
    }
    return _enqueue(() async {
      if (_disposed || !_nodeInitialized || !_meshConfigured) {
        return;
      }
      await _publishTrafficVisibility();
      try {
        await publishPendingMeshEvents();
      } on Object catch (error) {
        _warn('Traffic visibility publish failed: ${_describeError(error)}');
      }
      await _refreshTransfers();
    });
  }

  Future<MeshBackgroundSyncState> backgroundSyncState(String userId) async {
    if (!isFluxerMeshSupported || userId.trim().isEmpty) {
      return MeshBackgroundSyncState.disabled;
    }
    return getMeshBackgroundSyncState(userId);
  }

  bool get contentPlaneReady => _content != null;

  bool get meshContentActive => _meshActive;

  bool get expressionMeshConfigured => _meshConfigured;

  bool get expressionMeshAvailable => _meshActive;

  Future<MeshAttachmentStatus> attachmentStatus({
    required String messageEventId,
    required String attachmentId,
  }) {
    return getMeshAttachmentStatus(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
    );
  }

  Future<Uint8List?> attachmentData({
    required String messageEventId,
    required String attachmentId,
  }) {
    return getMeshAttachmentData(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
    );
  }

  Future<bool> setAttachmentSeeding({
    required String messageEventId,
    required String attachmentId,
    required bool seeding,
  }) {
    return setMeshAttachmentSeeding(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      seeding: seeding,
    );
  }

  bool get _meshConfigured =>
      !_disposed && isFluxerMeshSupported && MeshConfig.isConfigured;

  bool get _meshActive => _meshConfigured && _content != null;

  MeshChatAttachmentStore? _ensureChatStore() {
    final MeshChatAttachmentStore? existing = _chatStore;
    if (existing != null) {
      return existing;
    }
    final String? userId = _activeUserId;
    if (!_meshConfigured || userId == null) {
      return null;
    }
    final MeshChatAttachmentStore store = MeshChatAttachmentStore(userId);
    _chatStore = store;
    return store;
  }

  MeshChatAttachmentStore? _chatStoreForLocalFiles() {
    final MeshChatAttachmentStore? existing = _chatStore;
    if (existing != null) {
      return existing;
    }
    final String? userId = _activeUserId;
    if (userId == null || userId.isEmpty) {
      return null;
    }
    return MeshChatAttachmentStore(userId);
  }

  MeshExpressionStore? _ensureExpressionStore() {
    final MeshExpressionStore? existing = _expressionStore;
    if (existing != null) {
      return existing;
    }
    final String? userId = _activeUserId;
    if (!_meshConfigured || userId == null) {
      return null;
    }
    final MeshExpressionStore store = MeshExpressionStore(userId);
    _expressionStore = store;
    return store;
  }

  MeshExpressionStore? _expressionStoreForLocalFiles() {
    final MeshExpressionStore? existing = _expressionStore;
    if (existing != null) {
      return existing;
    }
    final String? userId = _activeUserId;
    if (userId == null || userId.isEmpty) {
      return null;
    }
    return MeshExpressionStore(userId);
  }

  Future<MeshExpressionDescriptor?> seedExpressionBytes({
    required MeshExpressionKind kind,
    required String expressionId,
    required bool animated,
    required Uint8List bytes,
    bool announce = true,
    String? guildId,
    String? name,
  }) async {
    final MeshExpressionStore? store = _ensureExpressionStore();
    if (store == null) {
      _info('Expression seed skipped: mesh not configured');
      return null;
    }
    final MeshExpressionRef ref = await MeshExpressionRef.create(
      kind: kind,
      expressionId: expressionId,
      animated: animated,
    );
    final MeshExpressionDescriptor descriptor = await store.importBytes(
      ref: ref,
      data: bytes,
      guildId: guildId,
      name: name,
    );
    _expressionNegativeUntil.remove(ref.contentKey);
    if (announce && _meshActive) {
      await _announceExpressionDescriptor(ref, store);
    }
    _info(
      'Expression seed ready key=${ref.contentKey} kind=${kind.wireName} '
      'id=$expressionId animated=$animated size=${descriptor.size}',
    );
    return descriptor;
  }

  Future<File?> resolveExpressionFile({
    required MeshExpressionKind kind,
    required String expressionId,
    required bool animated,
    bool queryRemote = true,
  }) async {
    final MeshExpressionStore? store = _ensureExpressionStore();
    if (store == null) {
      return null;
    }
    final MeshExpressionRef ref = await MeshExpressionRef.create(
      kind: kind,
      expressionId: expressionId,
      animated: animated,
    );
    final File? existing = await store.completeDataFile(ref);
    if (existing != null) {
      if (_meshActive && await store.isSeedingForRef(ref)) {
        unawaited(_announceExpressionDescriptor(ref, store));
      }
      return existing;
    }
    if (!queryRemote || !_meshActive) {
      return null;
    }
    final DateTime? blockedUntil = _expressionNegativeUntil[ref.contentKey];
    if (blockedUntil != null && DateTime.now().isBefore(blockedUntil)) {
      return null;
    }
    final Future<File?>? inFlight = _expressionResolutions[ref.contentKey];
    if (inFlight != null) {
      return inFlight;
    }
    final Future<File?> resolution = _downloadExpressionFile(ref, store);
    _expressionResolutions[ref.contentKey] = resolution;
    try {
      return await resolution;
    } finally {
      if (identical(_expressionResolutions[ref.contentKey], resolution)) {
        _expressionResolutions.remove(ref.contentKey);
      }
    }
  }

  Future<File?> _downloadExpressionFile(
    MeshExpressionRef ref,
    MeshExpressionStore store,
  ) async {
    final MeshContentService? service = _content;
    if (service == null) {
      return null;
    }
    try {
      final List<MeshSeederEntry> entries = await _queryExpressionSeeders(
        ref.contentKey,
      );
      final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
      final List<String> candidates = <String>[];
      for (final MeshSeederEntry entry in entries) {
        if (entry.nodeId == selfNodeId || entry.nodeId.isEmpty) {
          continue;
        }
        try {
          final MeshExpressionDescriptor descriptor =
              MeshExpressionDescriptor.decode(entry.descriptor);
          if (!_expressionDescriptorMatches(descriptor, ref)) {
            continue;
          }
          await store.rememberDescriptor(descriptor);
          if (!candidates.contains(entry.nodeId)) {
            candidates.add(entry.nodeId);
          }
        } on Object {
          // Ignore malformed descriptors from other nodes.
        }
      }
      if (candidates.isEmpty) {
        _expressionNegativeUntil[ref.contentKey] = DateTime.now().add(
          const Duration(seconds: 15),
        );
        _info(
          'Expression download no seeders key=${ref.contentKey} '
          'entries=${entries.length}',
        );
        return null;
      }
      _info(
        'Expression download key=${ref.contentKey} '
        'candidates=${candidates.length}',
      );
      final MeshContentDownloadOutcome outcome = await _runLiveDownload(
        key: ref.contentKey,
        authorUserId: null,
        run: (void Function(int bytes) onBytesReceived) => service.download(
          messageEventId: ref.meshMessageEventId,
          attachmentId: ref.meshAttachmentId,
          candidates: candidates,
          onBytesReceived: onBytesReceived,
        ),
      );
      if (outcome == MeshContentDownloadOutcome.complete) {
        final File? file = await store.completeDataFile(ref);
        if (file != null) {
          try {
            await store.setSeedingForRef(ref, seeding: true);
          } on Object catch (error) {
            _warn('Seeder mark failed: ${_describeError(error)}');
          }
          await _announceExpressionDescriptor(ref, store);
          final int size = await file.length();
          _finishLiveDownload(ref.contentKey, size, null);
          _expressionNegativeUntil.remove(ref.contentKey);
          _info(
            'Expression download complete key=${ref.contentKey} bytes=$size',
          );
        } else {
          _clearLiveDownload(ref.contentKey);
        }
        return file;
      }
      _expressionNegativeUntil[ref.contentKey] = DateTime.now().add(
        const Duration(seconds: 15),
      );
      _info(
        'Expression download ended key=${ref.contentKey} '
        'outcome=${outcome.name}',
      );
      return null;
    } on Object catch (error) {
      _clearLiveDownload(ref.contentKey);
      _expressionNegativeUntil[ref.contentKey] = DateTime.now().add(
        const Duration(seconds: 15),
      );
      _warn('Expression download failed: ${_describeError(error)}');
      return null;
    }
  }

  bool _expressionDescriptorMatches(
    MeshExpressionDescriptor descriptor,
    MeshExpressionRef ref,
  ) {
    return descriptor.messageEventId == ref.meshMessageEventId &&
        descriptor.attachmentId == ref.meshAttachmentId &&
        descriptor.kind == ref.kind &&
        descriptor.expressionId == ref.expressionId &&
        descriptor.animated == ref.animated;
  }

  Future<void> _announceExpressionDescriptor(
    MeshExpressionRef ref,
    MeshExpressionStore store,
  ) async {
    if (!_meshActive || _disposed) {
      return;
    }
    try {
      final MeshExpressionDescriptor? descriptor = await store
          .currentDescriptor(ref);
      if (descriptor == null) {
        return;
      }
      await announceMeshSeeder(
        contentKey: ref.contentKey,
        descriptor: descriptor.encode(),
      );
      unawaited(_publishExpressionPex(ref, store));
    } on Object catch (error) {
      _warn('Expression seeder announce failed: ${_describeError(error)}');
    }
  }

  Future<void> _refreshExpressionSeederAnnouncements() async {
    final MeshExpressionStore? store = _expressionStore;
    if (store == null || !_meshActive || _disposed) {
      return;
    }
    try {
      final List<MeshExpressionDescriptor> descriptors = await store
          .listSeedingDescriptors();
      int announced = 0;
      for (final MeshExpressionDescriptor descriptor in descriptors) {
        if (announced >= 32 || !_isCurrent(_generation)) {
          break;
        }
        final String? key =
            MeshExpressionRef.isExpressionMeshMessageId(
              descriptor.messageEventId,
            )
            ? descriptor.messageEventId.substring('expx_'.length)
            : null;
        if (key == null) {
          continue;
        }
        try {
          await announceMeshSeeder(
            contentKey: key,
            descriptor: descriptor.encode(),
          );
          announced++;
        } on Object catch (error) {
          _warn('Expression seeder refresh failed: ${_describeError(error)}');
        }
      }
    } on Object catch (error) {
      _warn('Expression seeder refresh failed: ${_describeError(error)}');
    }
  }

  Future<MeshChatAttachmentDescriptor?> seedChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
    required String filename,
    required String contentType,
    Uint8List? bytes,
    String? sourcePath,
    String? galleryAssetId,
    String? sourceUri,
    String? guildId,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      _info('Chat seed skipped: mesh not configured');
      return null;
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    final MeshChatAttachmentDescriptor descriptor = await store.importFile(
      ref: ref,
      filename: filename,
      contentType: contentType,
      data: bytes,
      sourcePath: sourcePath,
      galleryAssetId: galleryAssetId,
      sourceUri: sourceUri,
      guildId: guildId,
    );
    final String? spaceId = _normalizeSpaceId(guildId);
    if (spaceId != null) {
      _contentSpaceIds[ref.contentKey] = spaceId;
    }
    _notifyChatAttachmentStateChanged();
    bool announced = false;
    if (_meshActive) {
      announced = await _announceChatDescriptorSwarm(
        contentKey: ref.contentKey,
        descriptor: descriptor,
      );
      unawaited(_publishChatPex(ref, store));
    }
    _info(
      'Chat seed ready key=${ref.contentKey} attachment=${ref.attachmentId} '
      'size=${descriptor.size} announced=$announced',
    );
    return descriptor;
  }

  Future<bool> startSeedingChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    try {
      final String? spaceId = await store.guildIdForContentKey(ref.contentKey);
      if (spaceId != null) {
        _contentSpaceIds[ref.contentKey] = spaceId;
      }
    } on Object {
      // Space metadata is best-effort.
    }
    if (!await store.hasCompleteData(ref)) {
      return false;
    }
    await store.setSeedingForRef(ref, true);
    _notifyChatAttachmentStateChanged();
    bool announced = false;
    if (_meshActive) {
      try {
        final MeshChatAttachmentDescriptor? descriptor = await store
            .currentDescriptor(ref);
        if (descriptor != null) {
          announced = await _announceChatDescriptorSwarm(
            contentKey: ref.contentKey,
            descriptor: descriptor,
          );
          unawaited(_publishChatPex(ref, store));
        }
      } on Object catch (error) {
        _warn('Seeder announce failed: ${_describeError(error)}');
      }
    }
    _info('Chat seed resumed key=${ref.contentKey} announced=$announced');
    return true;
  }

  Future<bool> stopSeedingChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    await store.setSeedingForRef(ref, false);
    _notifyChatAttachmentStateChanged();
    if (_meshActive) {
      try {
        await _withdrawChatSwarm(ref.contentKey);
        _info('Chat seed withdrawn key=${ref.contentKey}');
      } on Object catch (error) {
        _warn('Seeder withdraw failed: ${_describeError(error)}');
      }
    }
    return true;
  }

  Future<bool> isSeedingChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    return store.isSeedingForRef(ref);
  }

  Future<MeshChatAttachmentState> chatAttachmentState({
    required String channelId,
    required String messageId,
    required String attachmentId,
    bool includeRemoteSeeders = true,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return const MeshChatAttachmentState();
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    final bool downloaded = await store.hasCompleteData(ref);
    final bool seeding = downloaded && await store.isSeedingForRef(ref);
    final String? localPath = downloaded
        ? await store.localDataPathForRef(ref)
        : null;
    final bool privateStorage =
        localPath != null && await isPrivateAttachmentPath(localPath);
    final _MeshChatSeederPresence presence = includeRemoteSeeders && _meshActive
        ? await _chatAttachmentSeederPresenceCached(ref)
        : const _MeshChatSeederPresence.empty();
    return MeshChatAttachmentState(
      downloaded: downloaded,
      seeding: seeding,
      remoteSeeders: presence.activeSeeders,
      registeredRemoteSeeders: presence.registeredSeeders,
      remoteLeechers: presence.leechers,
      localPath: localPath,
      storedInPrivateStorage: privateStorage,
    );
  }

  Future<Map<String, MeshChatLocalStorageKind>>
  chatAttachmentLocalStorageKinds({
    required String channelId,
    required String messageId,
    required Iterable<String> attachmentIds,
  }) async {
    final Map<String, MeshChatLocalStorageKind> result =
        <String, MeshChatLocalStorageKind>{};
    for (final String id in attachmentIds) {
      if (id.isNotEmpty) {
        result.putIfAbsent(id, () => MeshChatLocalStorageKind.none);
      }
    }
    final MeshChatAttachmentStore? store = _chatStoreForLocalFiles();
    if (store == null || channelId.isEmpty || messageId.isEmpty) {
      return result;
    }
    for (final String id in result.keys.toList(growable: false)) {
      try {
        final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
          channelId: channelId,
          messageId: messageId,
          attachmentId: id,
        );
        final String? path = await store.localDataPathForRef(ref);
        if (path == null) {
          continue;
        }
        result[id] = await isPrivateAttachmentPath(path)
            ? MeshChatLocalStorageKind.appStorage
            : MeshChatLocalStorageKind.userStorage;
      } on Object {
        // Unknown or disappearing local files are treated as absent.
      }
    }
    return result;
  }

  Future<MeshChatAttachmentRef?> _chatAttachmentRef({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    if (channelId.isEmpty || messageId.isEmpty || attachmentId.isEmpty) {
      return null;
    }
    return MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
  }

  Future<bool> moveChatAttachmentToPrivateStorage({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef? ref = await _chatAttachmentRef(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    if (ref == null) {
      return false;
    }
    final String? currentPath = await store.localDataPathForRef(ref);
    if (currentPath == null) {
      return false;
    }
    if (await isPrivateAttachmentPath(currentPath)) {
      return true;
    }
    final MeshChatAttachmentDescriptor? descriptor = await store
        .currentDescriptor(ref);
    final File target = await uniqueAttachmentTarget(
      await privateAttachmentStorageRoot(),
      descriptor?.filename ?? 'attachment.bin',
    );
    final bool moved = await store.moveDataForRef(ref, targetPath: target.path);
    if (moved) {
      _notifyChatAttachmentStateChanged();
    }
    return moved;
  }

  Future<bool> moveChatAttachmentToUserStorage({
    required String channelId,
    required String messageId,
    required String attachmentId,
    String? targetPath,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef? ref = await _chatAttachmentRef(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    if (ref == null) {
      return false;
    }
    final String? currentPath = await store.localDataPathForRef(ref);
    if (currentPath == null) {
      return false;
    }
    final String? explicitTarget = targetPath?.trim();
    bool moved;
    if (explicitTarget != null && explicitTarget.isNotEmpty) {
      moved = await store.adoptDataPathForRef(ref, targetPath: explicitTarget);
      if (moved &&
          currentPath != explicitTarget &&
          await isPrivateAttachmentPath(currentPath)) {
        await _deletePrivateAttachmentFile(currentPath);
      }
    } else {
      if (!await isPrivateAttachmentPath(currentPath)) {
        return true;
      }
      final MeshChatAttachmentDescriptor? descriptor = await store
          .currentDescriptor(ref);
      final String filename = descriptor?.filename ?? 'attachment.bin';
      final SavedAttachmentMedia? saved = await saveAttachmentToUserStorage(
        sourcePath: currentPath,
        filename: filename,
        contentType: descriptor?.contentType,
      );
      if (saved != null) {
        final bool adopted = await store.adoptDataPathForRef(
          ref,
          targetPath: saved.path,
          galleryAssetId: saved.assetId,
        );
        if (!adopted) {
          await deleteAttachmentGalleryAsset(saved.assetId, path: saved.path);
          moved = false;
        } else {
          moved = true;
          await _deletePrivateAttachmentFile(currentPath);
        }
      } else if (Platform.isAndroid) {
        moved = false;
      } else {
        final File target = await uniqueAttachmentTarget(
          await userAttachmentStorageRoot(),
          filename,
        );
        moved = await store.moveDataForRef(ref, targetPath: target.path);
      }
    }
    if (moved) {
      _notifyChatAttachmentStateChanged();
    }
    return moved;
  }

  Future<void> _deletePrivateAttachmentFile(String path) async {
    try {
      final File previous = File(path);
      if (await previous.exists()) {
        await previous.delete();
      }
      final Directory parent = previous.parent;
      if (await parent.exists() && await parent.list().isEmpty) {
        await parent.delete();
      }
    } on FileSystemException {
      // The new reference is already stored; cleanup is best-effort.
    }
  }

  Future<bool> discardChatAttachmentSeed({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final MeshChatAttachmentStore? store = _chatStoreForLocalFiles();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef? ref = await _chatAttachmentRef(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    if (ref == null) {
      return false;
    }
    _invalidateChatContentGeneration(ref.contentKey);
    await _waitForChatDownload(ref.contentKey);
    await _withdrawLocalContentIfActive(ref.contentKey);
    final bool deleted = await store.deleteByContentKey(ref.contentKey);
    _forgetContentDiscoveryState(ref.contentKey);
    if (deleted) {
      _notifyChatAttachmentStateChanged();
      _notifyMeshStorageChanged();
    }
    return deleted;
  }

  Future<bool> deleteChatAttachmentLocalFiles({
    required String channelId,
    required String messageId,
    required String attachmentId,
    bool deletePublicFiles = false,
  }) async {
    final MeshChatAttachmentStore? store = _chatStoreForLocalFiles();
    if (store == null) {
      return false;
    }
    final MeshChatAttachmentRef? ref = await _chatAttachmentRef(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    if (ref == null) {
      return false;
    }
    _invalidateChatContentGeneration(ref.contentKey);
    await _waitForChatDownload(ref.contentKey);
    await _withdrawLocalContentIfActive(ref.contentKey);
    final String? localPath = await store.localDataPathForRef(ref);
    final bool privateFile =
        localPath != null && await isPrivateAttachmentPath(localPath);
    final bool deleted = await store.deleteByContentKey(
      ref.contentKey,
      deleteExternalData: privateFile || deletePublicFiles,
    );
    _forgetContentDiscoveryState(ref.contentKey);
    if (deleted) {
      _notifyChatAttachmentStateChanged();
      _notifyMeshStorageChanged();
    }
    return deleted;
  }

  Future<bool> canUseChatHttpFallback({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    if (!_meshActive) {
      return true;
    }
    final MeshChatAttachmentStore? store = _chatStore;
    if (store == null) {
      return true;
    }
    try {
      final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
        channelId: channelId,
        messageId: messageId,
        attachmentId: attachmentId,
      );
      final _MeshChatSeederPresence presence =
          await _chatAttachmentSeederPresenceCached(ref);
      return presence.activeSeeders > 0;
    } on Object catch (error) {
      _warn(
        'HTTP fallback availability check failed: ${_describeError(error)}',
      );
      return false;
    }
  }

  Future<int> countChatAttachmentSeeders({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final MeshChatAttachmentStore? store = _chatStore;
    if (store == null || !_meshActive) {
      return 0;
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    try {
      final _MeshChatSeederPresence presence =
          await _chatAttachmentSeederPresenceCached(ref);
      return presence.activeSeeders;
    } on Object catch (error) {
      _warn('Seeder query failed: ${_describeError(error)}');
      return 0;
    }
  }

  Future<_MeshChatSeederPresence> _chatAttachmentSeederPresenceCached(
    MeshChatAttachmentRef ref,
  ) {
    final String key = ref.contentKey;
    final ({_MeshChatSeederPresence presence, DateTime at})? cached =
        _seederPresenceCache[key];
    if (cached != null &&
        DateTime.now().difference(cached.at) < _seederCountCacheTtl) {
      return Future<_MeshChatSeederPresence>.value(cached.presence);
    }
    final Future<_MeshChatSeederPresence>? existing =
        _seederPresenceInFlight[key];
    if (existing != null) {
      return existing;
    }
    final int generation = _chatContentGeneration[key] ?? 0;
    final Future<_MeshChatSeederPresence> future =
        _queryChatAttachmentSeederPresence(ref);
    _seederPresenceInFlight[key] = future;
    return future
        .then((_MeshChatSeederPresence presence) {
          if ((_chatContentGeneration[key] ?? 0) == generation) {
            _seederPresenceCache[key] = (
              presence: presence,
              at: DateTime.now(),
            );
          }
          return presence;
        })
        .whenComplete(() {
          if (identical(_seederPresenceInFlight[key], future)) {
            _seederPresenceInFlight.remove(key);
          }
        });
  }

  Future<_MeshChatSeederPresence> _queryChatAttachmentSeederPresence(
    MeshChatAttachmentRef ref,
  ) async {
    List<MeshSwarmEntry> entries;
    try {
      entries = await queryMeshSwarm(contentKey: ref.contentKey);
    } on Object {
      List<MeshSwarmEntry> fallback = const <MeshSwarmEntry>[];
      try {
        final List<MeshSeederEntry> legacy = await queryMeshSeeders(
          contentKey: ref.contentKey,
        );
        fallback = <MeshSwarmEntry>[
          for (final MeshSeederEntry entry in legacy)
            MeshSwarmEntry(
              nodeId: entry.nodeId,
              role: 'seed',
              bitfield: null,
              descriptor: entry.descriptor,
            ),
        ];
      } on Object {
        // The PEX cache can still provide peers while the relay is down.
      }
      entries = _mergeSwarmEntries(fallback, _pexSwarmEntries(ref.contentKey));
    }
    final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
    final Set<String> seedNodeIds = <String>{};
    final Set<String> leechNodeIds = <String>{};
    for (final MeshSwarmEntry entry in entries) {
      if (entry.nodeId.isEmpty || entry.nodeId == selfNodeId) {
        continue;
      }
      if (entry.role == 'seed') {
        seedNodeIds.add(entry.nodeId);
      } else if (entry.role == 'leech') {
        leechNodeIds.add(entry.nodeId);
      }
    }
    Set<String> activeSeeders = <String>{};
    final MeshContentService? service = _content;
    if (service != null && seedNodeIds.isNotEmpty) {
      try {
        activeSeeders = await service.findSeeders(
          messageEventId: ref.meshMessageEventId,
          attachmentId: ref.meshAttachmentId,
          candidates: seedNodeIds,
        );
      } on Object catch (error) {
        _warn('Active seeder query failed: ${_describeError(error)}');
      }
    }
    final _MeshChatSeederPresence presence = _MeshChatSeederPresence(
      activeSeeders: activeSeeders.where(seedNodeIds.contains).length,
      registeredSeeders: seedNodeIds.length,
      leechers: leechNodeIds.length,
    );
    _info(
      'Chat seeders key=${ref.contentKey} '
      'active=${presence.activeSeeders} '
      'registered=${presence.registeredSeeders} '
      'leechers=${presence.leechers}',
    );
    return presence;
  }

  void recordAttachmentUploaded(int bytes, {String? guildId}) {
    _recordContentServed(bytes, spaceId: guildId);
  }

  void recordAttachmentDownloaded(
    int bytes, {
    String? authorUserId,
    String? guildId,
  }) {
    _recordContentDownloaded(bytes, authorUserId, spaceId: guildId);
  }

  Future<MeshChatDownloadResult> downloadChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
    String? authorUserId,
    String? guildId,
    void Function(int received, int total)? onProgress,
    MeshChatFallbackDownload? fallbackDownload,
    MeshChatFallbackRangeDownload? fallbackRangeDownload,
    String? fallbackFilename,
    String? fallbackContentType,
  }) async {
    final MeshChatAttachmentStore? store = _ensureChatStore();
    if (store == null) {
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.unavailable,
      );
    }
    final MeshChatAttachmentRef ref = await MeshChatAttachmentRef.create(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
    );
    final Future<MeshChatDownloadResult>? inFlight =
        _chatDownloadInFlight[ref.contentKey];
    if (inFlight != null) {
      return inFlight;
    }
    final Future<MeshChatDownloadResult> future =
        _downloadChatAttachmentInternal(
          ref: ref,
          store: store,
          authorUserId: authorUserId,
          guildId: guildId,
          onProgress: onProgress,
          fallbackDownload: fallbackDownload,
          fallbackRangeDownload: fallbackRangeDownload,
          fallbackFilename: fallbackFilename,
          fallbackContentType: fallbackContentType,
        );
    _chatDownloadInFlight[ref.contentKey] = future;
    try {
      return await future;
    } finally {
      if (identical(_chatDownloadInFlight[ref.contentKey], future)) {
        _chatDownloadInFlight.remove(ref.contentKey);
      }
    }
  }

  Future<MeshChatDownloadResult> _downloadChatAttachmentInternal({
    required MeshChatAttachmentRef ref,
    required MeshChatAttachmentStore store,
    required String? authorUserId,
    required String? guildId,
    required void Function(int received, int total)? onProgress,
    MeshChatFallbackDownload? fallbackDownload,
    MeshChatFallbackRangeDownload? fallbackRangeDownload,
    String? fallbackFilename,
    String? fallbackContentType,
  }) async {
    unawaited(store.rememberSpace(ref, guildId: guildId));
    final String? spaceId = _normalizeSpaceId(guildId);
    if (spaceId != null) {
      _contentSpaceIds[ref.contentKey] = spaceId;
    }
    final Uint8List? existing = await store.readCompleteData(ref);
    if (existing != null) {
      if (_meshActive && await store.isSeedingForRef(ref)) {
        await _announceChatDescriptor(ref, store);
      }
      _info(
        'Chat download local hit key=${ref.contentKey} bytes=${existing.length}',
      );
      return MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.complete,
        bytes: existing,
      );
    }
    if (!_meshActive) {
      final MeshChatDownloadResult? fallback = await _tryChatFallbackDownload(
        ref: ref,
        store: store,
        fallbackDownload: fallbackDownload,
        fallbackRangeDownload: fallbackRangeDownload,
        fallbackFilename: fallbackFilename,
        fallbackContentType: fallbackContentType,
        authorUserId: authorUserId,
        guildId: guildId,
        onProgress: onProgress,
      );
      if (fallback != null) {
        return fallback;
      }
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.unavailable,
      );
    }
    final MeshContentService? service = _content;
    if (service == null) {
      final MeshChatDownloadResult? fallback = await _tryChatFallbackDownload(
        ref: ref,
        store: store,
        fallbackDownload: fallbackDownload,
        fallbackRangeDownload: fallbackRangeDownload,
        fallbackFilename: fallbackFilename,
        fallbackContentType: fallbackContentType,
        authorUserId: authorUserId,
        guildId: guildId,
        onProgress: onProgress,
      );
      if (fallback != null) {
        return fallback;
      }
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.unavailable,
      );
    }
    try {
      final List<MeshSwarmEntry> entries = await _queryChatSwarm(
        ref.contentKey,
      );
      final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
      final List<String> candidates = <String>[];
      final Map<String, Set<int>> availableChunks = <String, Set<int>>{};
      for (final MeshSwarmEntry entry in entries) {
        if (entry.nodeId == selfNodeId || entry.nodeId.isEmpty) {
          continue;
        }
        try {
          final MeshChatAttachmentDescriptor remoteDescriptor =
              MeshChatAttachmentDescriptor.decode(entry.descriptor);
          await store.rememberDescriptor(
            remoteDescriptor,
            channelId: ref.channelId,
            guildId: guildId,
          );
          final Set<int> chunks;
          if (entry.role == 'seed') {
            chunks = <int>{
              for (int i = 0; i < remoteDescriptor.chunkCount; i++) i,
            };
          } else if (entry.role == 'leech' && entry.bitfield != null) {
            chunks = decodeMeshContentBitfield(
              entry.bitfield!,
              remoteDescriptor.chunkCount,
            );
            if (chunks.isEmpty) {
              continue;
            }
          } else {
            continue;
          }
          if (!candidates.contains(entry.nodeId)) {
            candidates.add(entry.nodeId);
          }
          availableChunks[entry.nodeId] = chunks;
        } on Object {
          // Ignore malformed descriptors or bitfields from other nodes.
        }
      }
      if (candidates.isEmpty) {
        final MeshChatDownloadResult? fallback = await _tryChatFallbackDownload(
          ref: ref,
          store: store,
          fallbackDownload: fallbackDownload,
          fallbackRangeDownload: fallbackRangeDownload,
          fallbackFilename: fallbackFilename,
          fallbackContentType: fallbackContentType,
          authorUserId: authorUserId,
          guildId: guildId,
          onProgress: onProgress,
        );
        if (fallback != null) {
          return fallback;
        }
        _info(
          'Chat download no seeders key=${ref.contentKey} '
          'entries=${entries.length}',
        );
        _scheduleChatAttachmentRetry(
          ref,
          authorUserId: authorUserId,
          guildId: guildId,
        );
        return const MeshChatDownloadResult(
          outcome: MeshContentDownloadOutcome.noSeeders,
        );
      }
      _info(
        'Chat download key=${ref.contentKey} candidates=${candidates.length}',
      );
      final MeshContentDownloadOutcome outcome = await _runLiveDownload(
        key: ref.contentKey,
        authorUserId: authorUserId,
        spaceId: spaceId,
        run: (void Function(int bytes) onBytesReceived) => service.download(
          messageEventId: ref.meshMessageEventId,
          attachmentId: ref.meshAttachmentId,
          candidates: candidates,
          availableChunks: availableChunks,
          onProgress: onProgress,
          onBytesReceived: onBytesReceived,
        ),
      );
      if (outcome == MeshContentDownloadOutcome.complete) {
        final Uint8List? data = await store.readCompleteData(ref);
        if (data != null) {
          try {
            await store.setSeedingForRef(ref, true);
          } on Object catch (error) {
            _warn('Seeder mark failed: ${_describeError(error)}');
          }
          await _announceChatDescriptor(ref, store);
          _finishLiveDownload(
            ref.contentKey,
            data.length,
            authorUserId,
            spaceId: spaceId,
          );
        } else {
          _clearLiveDownload(ref.contentKey);
        }
        _notifyChatAttachmentStateChanged();
        _info(
          'Chat download complete key=${ref.contentKey} '
          'bytes=${data?.length ?? 0}',
        );
        return MeshChatDownloadResult(outcome: outcome, bytes: data);
      }
      if (outcome == MeshContentDownloadOutcome.noSeeders ||
          outcome == MeshContentDownloadOutcome.interrupted) {
        final MeshChatDownloadResult? fallback = await _tryChatFallbackDownload(
          ref: ref,
          store: store,
          fallbackDownload: fallbackDownload,
          fallbackRangeDownload: fallbackRangeDownload,
          fallbackFilename: fallbackFilename,
          fallbackContentType: fallbackContentType,
          authorUserId: authorUserId,
          guildId: guildId,
          onProgress: onProgress,
        );
        if (fallback != null) {
          return fallback;
        }
      }
      if (outcome == MeshContentDownloadOutcome.interrupted) {
        unawaited(_announceChatLeech(ref, store));
      }
      if (outcome == MeshContentDownloadOutcome.interrupted ||
          outcome == MeshContentDownloadOutcome.noSeeders) {
        _scheduleChatAttachmentRetry(
          ref,
          authorUserId: authorUserId,
          guildId: guildId,
        );
      }
      _info(
        'Chat download ended key=${ref.contentKey} outcome=${outcome.name}',
      );
      return MeshChatDownloadResult(outcome: outcome);
    } on Object catch (error) {
      _clearLiveDownload(ref.contentKey);
      _warn('Chat attachment download failed: ${_describeError(error)}');
      final MeshChatDownloadResult? fallback = await _tryChatFallbackDownload(
        ref: ref,
        store: store,
        fallbackDownload: fallbackDownload,
        fallbackRangeDownload: fallbackRangeDownload,
        fallbackFilename: fallbackFilename,
        fallbackContentType: fallbackContentType,
        authorUserId: authorUserId,
        guildId: guildId,
        onProgress: onProgress,
      );
      if (fallback != null) {
        return fallback;
      }
      _scheduleChatAttachmentRetry(
        ref,
        authorUserId: authorUserId,
        guildId: guildId,
      );
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.interrupted,
      );
    }
  }

  void _scheduleChatAttachmentRetry(
    MeshChatAttachmentRef ref, {
    String? authorUserId,
    String? guildId,
  }) {
    if (_disposed ||
        !_meshActive ||
        !_chatBackgroundRetryKeys.add(ref.contentKey)) {
      return;
    }
    final int generation = _chatContentGeneration[ref.contentKey] ?? 0;
    unawaited(
      _runChatAttachmentRetry(
        ref,
        generation: generation,
        authorUserId: authorUserId,
        guildId: guildId,
      ),
    );
  }

  Future<void> _runChatAttachmentRetry(
    MeshChatAttachmentRef ref, {
    required int generation,
    String? authorUserId,
    String? guildId,
  }) async {
    const List<Duration> delays = <Duration>[
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
    ];
    try {
      for (final Duration delay in delays) {
        await Future<void>.delayed(delay);
        if (_disposed ||
            !_meshActive ||
            (_chatContentGeneration[ref.contentKey] ?? 0) != generation) {
          return;
        }
        final MeshChatAttachmentStore? store = _chatStore;
        if (store == null || await store.hasCompleteData(ref)) {
          return;
        }
        final MeshChatDownloadResult result = await downloadChatAttachment(
          channelId: ref.channelId,
          messageId: ref.messageId,
          attachmentId: ref.attachmentId,
          authorUserId: authorUserId,
          guildId: guildId,
        );
        if (result.outcome == MeshContentDownloadOutcome.complete) {
          return;
        }
        if (result.outcome != MeshContentDownloadOutcome.noSeeders &&
            result.outcome != MeshContentDownloadOutcome.interrupted) {
          return;
        }
      }
    } finally {
      if ((_chatContentGeneration[ref.contentKey] ?? 0) == generation) {
        _chatBackgroundRetryKeys.remove(ref.contentKey);
      }
    }
  }

  Future<MeshChatDownloadResult?> _tryChatRangeFallbackDownload({
    required MeshChatAttachmentRef ref,
    required MeshChatAttachmentStore store,
    required MeshChatFallbackRangeDownload fallbackRangeDownload,
    required String? authorUserId,
    required String? guildId,
    required void Function(int received, int total)? onProgress,
  }) async {
    final MeshChatAttachmentDescriptor? descriptor = await store
        .currentDescriptor(ref);
    if (descriptor == null ||
        descriptor.chunkCount <= 0 ||
        descriptor.chunkHashes.length != descriptor.chunkCount) {
      return null;
    }
    Set<int> have = <int>{};
    try {
      have = await store.storedChunkIndices(ref);
    } on Object catch (error) {
      _warn('Chat range fallback scan failed: ${_describeError(error)}');
      return null;
    }
    int done = 0;
    for (int index = 0; index < descriptor.chunkCount; index++) {
      if (have.contains(index)) {
        done++;
      }
    }
    onProgress?.call(done, descriptor.chunkCount);
    try {
      for (int index = 0; index < descriptor.chunkCount; index++) {
        if (have.contains(index)) {
          continue;
        }
        final int offset = index * descriptor.chunkSize;
        final int remaining = descriptor.size - offset;
        if (remaining <= 0) {
          _warn(
            'Chat range fallback invalid descriptor key=${ref.contentKey} '
            'index=$index',
          );
          return const MeshChatDownloadResult(
            outcome: MeshContentDownloadOutcome.corrupt,
          );
        }
        final int length = remaining < descriptor.chunkSize
            ? remaining
            : descriptor.chunkSize;
        final Uint8List? chunk = await fallbackRangeDownload(offset, length);
        if (chunk == null) {
          _warn(
            'Chat range fallback missing chunk key=${ref.contentKey} '
            'index=$index',
          );
          return null;
        }
        if (chunk.length != length) {
          _warn(
            'Chat range fallback length mismatch key=${ref.contentKey} '
            'index=$index expected=$length actual=${chunk.length}',
          );
          return const MeshChatDownloadResult(
            outcome: MeshContentDownloadOutcome.corrupt,
          );
        }
        final String actualHash = await meshContentSha256Hex(chunk);
        if (actualHash != descriptor.chunkHashes[index]) {
          _warn(
            'Chat range fallback hash mismatch key=${ref.contentKey} '
            'index=$index',
          );
          return const MeshChatDownloadResult(
            outcome: MeshContentDownloadOutcome.corrupt,
          );
        }
        final bool stored = await store.storeChunk(
          ref.meshMessageEventId,
          ref.meshAttachmentId,
          index,
          chunk,
        );
        if (!stored) {
          _warn(
            'Chat range fallback store failed key=${ref.contentKey} '
            'index=$index',
          );
          return null;
        }
        have.add(index);
        done++;
        onProgress?.call(done, descriptor.chunkCount);
      }
    } on Object catch (error) {
      _warn('Chat range fallback download failed: ${_describeError(error)}');
      return null;
    }
    MeshAttachmentDownloadResult? result;
    try {
      result = await store.finishDownload(
        ref.meshMessageEventId,
        ref.meshAttachmentId,
      );
    } on Object catch (error) {
      _warn('Chat range fallback finish failed: ${_describeError(error)}');
      return null;
    }
    if (result == null) {
      return null;
    }
    if (result == MeshAttachmentDownloadResult.corrupt) {
      _warn('Chat range fallback verification failed key=${ref.contentKey}');
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.corrupt,
      );
    }
    if (result != MeshAttachmentDownloadResult.complete) {
      _warn(
        'Chat range fallback incomplete key=${ref.contentKey} '
        'result=${result.name}',
      );
      return null;
    }
    final Uint8List? data = await store.readCompleteData(ref);
    if (data == null) {
      return null;
    }
    try {
      await store.setSeedingForRef(ref, true);
    } on Object catch (error) {
      _warn('Seeder mark failed: ${_describeError(error)}');
    }
    if (_meshActive) {
      try {
        await _announceChatDescriptor(ref, store);
      } on Object catch (error) {
        _warn('Chat range fallback announce failed: ${_describeError(error)}');
      }
    }
    _recordContentDownloaded(
      data.length,
      authorUserId,
      spaceId: _normalizeSpaceId(guildId),
    );
    _notifyChatAttachmentStateChanged();
    _info(
      'Chat download via HTTP range fallback key=${ref.contentKey} '
      'chunks=${descriptor.chunkCount}',
    );
    return MeshChatDownloadResult(
      outcome: MeshContentDownloadOutcome.complete,
      bytes: data,
    );
  }

  Future<MeshChatDownloadResult?> _tryChatFallbackDownload({
    required MeshChatAttachmentRef ref,
    required MeshChatAttachmentStore store,
    required MeshChatFallbackDownload? fallbackDownload,
    required MeshChatFallbackRangeDownload? fallbackRangeDownload,
    required String? fallbackFilename,
    required String? fallbackContentType,
    required String? authorUserId,
    required String? guildId,
    required void Function(int received, int total)? onProgress,
  }) async {
    if (_meshActive) {
      bool activeSeeders = false;
      try {
        final _MeshChatSeederPresence presence =
            await _chatAttachmentSeederPresenceCached(ref);
        activeSeeders = presence.activeSeeders > 0;
      } on Object {
        activeSeeders = false;
      }
      if (!activeSeeders) {
        _info(
          'Chat HTTP fallback skipped key=${ref.contentKey} '
          'active_seeders=0',
        );
        return null;
      }
    }
    if (fallbackRangeDownload != null) {
      final MeshChatDownloadResult? ranged =
          await _tryChatRangeFallbackDownload(
            ref: ref,
            store: store,
            fallbackRangeDownload: fallbackRangeDownload,
            authorUserId: authorUserId,
            guildId: guildId,
            onProgress: onProgress,
          );
      if (ranged != null) {
        return ranged;
      }
    }
    if (fallbackDownload == null) {
      return null;
    }
    Uint8List? data;
    try {
      data = await fallbackDownload();
    } on Object catch (error) {
      _warn('Chat fallback download failed: ${_describeError(error)}');
      return null;
    }
    if (data == null) {
      return null;
    }
    final MeshChatAttachmentDescriptor? existing = await store
        .currentDescriptor(ref);
    if (existing != null) {
      final String hash = await meshContentSha256Hex(data);
      if (data.length != existing.size || hash != existing.sha256) {
        _warn('Chat fallback verification failed key=${ref.contentKey}');
        return const MeshChatDownloadResult(
          outcome: MeshContentDownloadOutcome.corrupt,
        );
      }
    }
    try {
      await store.importFile(
        ref: ref,
        filename: fallbackFilename ?? existing?.filename ?? 'attachment',
        contentType:
            fallbackContentType ??
            existing?.contentType ??
            'application/octet-stream',
        data: data,
        chunkSize: existing?.chunkSize ?? kMeshChatAttachmentChunkBytes,
        guildId: guildId,
      );
    } on Object catch (error) {
      _warn('Chat fallback store failed: ${_describeError(error)}');
      return null;
    }
    if (_meshActive) {
      try {
        await _announceChatDescriptor(ref, store);
      } on Object catch (error) {
        _warn('Chat fallback announce failed: ${_describeError(error)}');
      }
    }
    _recordContentDownloaded(
      data.length,
      authorUserId,
      spaceId: _normalizeSpaceId(guildId),
    );
    _notifyChatAttachmentStateChanged();
    _info(
      'Chat download via HTTP fallback key=${ref.contentKey} '
      'bytes=${data.length}',
    );
    return MeshChatDownloadResult(
      outcome: MeshContentDownloadOutcome.complete,
      bytes: data,
    );
  }

  Future<void> _withdrawChatSwarm(String contentKey) async {
    Object? failure;
    try {
      await withdrawMeshSwarm(contentKey: contentKey);
    } on Object catch (error) {
      failure = error;
    }
    try {
      await withdrawMeshSeeder(contentKey: contentKey);
    } on Object catch (error) {
      failure ??= error;
    }
    if (failure != null) {
      throw failure;
    }
  }

  void _handleContentSignal(MeshContentSignalEnvelope envelope) {
    if (_disposed || !_meshActive) {
      return;
    }
    final MeshContentSignal signal = envelope.signal;
    if (signal is MeshContentPex) {
      unawaited(_handleMeshContentPex(envelope.from, signal));
    }
  }

  Future<void> _handleMeshContentPex(String from, MeshContentPex pex) async {
    if (_disposed || !_meshActive) {
      return;
    }
    final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
    int accepted = 0;
    for (final MeshContentPexPeer peer in pex.peers) {
      if (peer.nodeId == selfNodeId) {
        continue;
      }
      if (!await _verifyPexPeer(pex.contentKey, peer)) {
        continue;
      }
      final MeshSwarmEntry? entry = _validatePexPeer(pex.contentKey, peer);
      if (entry == null) {
        continue;
      }
      _rememberPexEntry(pex.contentKey, entry, peer);
      accepted++;
    }
    if (accepted > 0) {
      _info('PEX accepted key=${pex.contentKey} from=$from peers=$accepted');
      unawaited(_replyToPex(pex.contentKey, from));
    }
  }

  Future<void> _replyToPex(String contentKey, String from) async {
    if (_disposed || !_meshActive) {
      return;
    }
    final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
    if (from.isEmpty || from == selfNodeId) {
      return;
    }
    final String key = '$contentKey|$from';
    if (_pexGossipReplied.contains(key)) {
      return;
    }
    final List<MeshContentPexPeer> peers = <MeshContentPexPeer>[
      for (final MeshContentPexPeer peer in _pexPeerRecords(contentKey))
        if (peer.nodeId != from && peer.nodeId != selfNodeId) peer,
    ];
    if (peers.isEmpty) {
      return;
    }
    _pexGossipReplied.add(key);
    if (_pexGossipReplied.length > 512) {
      _pexGossipReplied.clear();
      _pexGossipReplied.add(key);
    }
    await _publishPex(
      contentKey: contentKey,
      peers: peers,
      recipients: <String>[from],
    );
  }

  Future<bool> _verifyPexPeer(
    String contentKey,
    MeshContentPexPeer peer,
  ) async {
    try {
      final Uint8List publicKeyBytes = _decodeBase64Url(peer.signingPublicKey);
      if (publicKeyBytes.length != 32) {
        return false;
      }
      final String expectedNodeId =
          'node_${(await meshContentSha256Hex(publicKeyBytes)).substring(0, 32)}';
      if (expectedNodeId != peer.nodeId) {
        return false;
      }
      const String signaturePrefix = 'ed25519:';
      if (!peer.signature.startsWith(signaturePrefix)) {
        return false;
      }
      final Uint8List signatureBytes = _decodeBase64Url(
        peer.signature.substring(signaturePrefix.length),
      );
      if (signatureBytes.length != 64) {
        return false;
      }
      final List<int> message = utf8.encode(
        meshContentPexSigningText(
          contentKey: contentKey,
          nodeId: peer.nodeId,
          signingPublicKey: peer.signingPublicKey,
          role: peer.role,
          bitfield: peer.bitfield,
          descriptor: peer.descriptor,
        ),
      );
      final SimplePublicKey publicKey = SimplePublicKey(
        publicKeyBytes,
        type: KeyPairType.ed25519,
      );
      return await Ed25519().verify(
        message,
        signature: Signature(signatureBytes, publicKey: publicKey),
      );
    } on Object {
      return false;
    }
  }

  MeshSwarmEntry? _validatePexPeer(String contentKey, MeshContentPexPeer peer) {
    int? chunkCount;
    try {
      final MeshChatAttachmentDescriptor descriptor =
          MeshChatAttachmentDescriptor.decode(peer.descriptor);
      if (_chatDescriptorMatchesContentKey(descriptor, contentKey)) {
        chunkCount = descriptor.chunkCount;
      }
    } on Object {
      // Not a chat attachment descriptor.
    }
    if (chunkCount == null) {
      try {
        final MeshExpressionDescriptor descriptor =
            MeshExpressionDescriptor.decode(peer.descriptor);
        if (_expressionDescriptorMatchesContentKey(descriptor, contentKey)) {
          chunkCount = descriptor.chunkCount;
        }
      } on Object {
        return null;
      }
    }
    if (chunkCount == null || chunkCount <= 0) {
      return null;
    }
    if (peer.role == 'leech') {
      if (peer.bitfield == null || peer.bitfield!.isEmpty) {
        return null;
      }
      try {
        final Set<int> chunks = decodeMeshContentBitfield(
          peer.bitfield!,
          chunkCount,
        );
        if (chunks.isEmpty) {
          return null;
        }
      } on Object {
        return null;
      }
    } else if (peer.bitfield != null && peer.bitfield!.isNotEmpty) {
      try {
        decodeMeshContentBitfield(peer.bitfield!, chunkCount);
      } on Object {
        return null;
      }
    }
    return MeshSwarmEntry(
      nodeId: peer.nodeId,
      role: peer.role,
      bitfield: peer.bitfield,
      descriptor: peer.descriptor,
    );
  }

  bool _chatDescriptorMatchesContentKey(
    MeshChatAttachmentDescriptor descriptor,
    String contentKey,
  ) {
    return descriptor.messageEventId == 'chatm_$contentKey' &&
        descriptor.attachmentId == 'att_${contentKey.substring(0, 32)}';
  }

  bool _expressionDescriptorMatchesContentKey(
    MeshExpressionDescriptor descriptor,
    String contentKey,
  ) {
    return descriptor.messageEventId == 'expx_$contentKey' &&
        descriptor.attachmentId == 'expr_${contentKey.substring(0, 32)}';
  }

  void _rememberPexEntry(
    String contentKey,
    MeshSwarmEntry entry,
    MeshContentPexPeer peer,
  ) {
    final DateTime now = DateTime.now();
    final Map<String, _MeshPexCacheEntry> cache = _pexCache.putIfAbsent(
      contentKey,
      () => <String, _MeshPexCacheEntry>{},
    );
    cache.removeWhere(
      (String _, _MeshPexCacheEntry value) => !value.expiresAt.isAfter(now),
    );
    if (!cache.containsKey(entry.nodeId) && cache.length >= 64) {
      String? oldestKey;
      DateTime? oldestAt;
      for (final MapEntry<String, _MeshPexCacheEntry> item in cache.entries) {
        if (oldestAt == null || item.value.expiresAt.isBefore(oldestAt!)) {
          oldestKey = item.key;
          oldestAt = item.value.expiresAt;
        }
      }
      if (oldestKey != null) {
        cache.remove(oldestKey);
      }
    }
    cache[entry.nodeId] = _MeshPexCacheEntry(
      entry: entry,
      peer: peer,
      expiresAt: now.add(_pexCacheTtl),
    );
  }

  List<MeshSwarmEntry> _pexSwarmEntries(String contentKey) {
    final Map<String, _MeshPexCacheEntry>? cache = _pexCache[contentKey];
    if (cache == null) {
      return const <MeshSwarmEntry>[];
    }
    final DateTime now = DateTime.now();
    cache.removeWhere(
      (String _, _MeshPexCacheEntry value) => !value.expiresAt.isAfter(now),
    );
    if (cache.isEmpty) {
      _pexCache.remove(contentKey);
      return const <MeshSwarmEntry>[];
    }
    return <MeshSwarmEntry>[
      for (final _MeshPexCacheEntry value in cache.values) value.entry,
    ];
  }

  List<MeshContentPexPeer> _pexPeerRecords(String contentKey) {
    final Map<String, _MeshPexCacheEntry>? cache = _pexCache[contentKey];
    if (cache == null) {
      return const <MeshContentPexPeer>[];
    }
    final DateTime now = DateTime.now();
    cache.removeWhere(
      (String _, _MeshPexCacheEntry value) => !value.expiresAt.isAfter(now),
    );
    if (cache.isEmpty) {
      _pexCache.remove(contentKey);
      return const <MeshContentPexPeer>[];
    }
    return <MeshContentPexPeer>[
      for (final _MeshPexCacheEntry value in cache.values) value.peer,
    ];
  }

  List<MeshSwarmEntry> _mergeSwarmEntries(
    Iterable<MeshSwarmEntry> primary,
    Iterable<MeshSwarmEntry> secondary,
  ) {
    final Map<String, MeshSwarmEntry> byNode = <String, MeshSwarmEntry>{};
    for (final MeshSwarmEntry entry in primary) {
      if (entry.nodeId.isNotEmpty) {
        byNode[entry.nodeId] = entry;
      }
    }
    for (final MeshSwarmEntry entry in secondary) {
      if (entry.nodeId.isNotEmpty && !byNode.containsKey(entry.nodeId)) {
        byNode[entry.nodeId] = entry;
      }
    }
    return byNode.values.toList(growable: false);
  }

  Future<MeshContentPexPeer?> _buildSelfPexPeer({
    required String contentKey,
    required String role,
    required String? bitfield,
    required String descriptor,
  }) async {
    final String? nodeId = _activeNodeId ?? status.value.nodeId;
    final String? signingPublicKey = _activeSigningPublicKey;
    if (nodeId == null ||
        nodeId.isEmpty ||
        signingPublicKey == null ||
        signingPublicKey.isEmpty) {
      return null;
    }
    final String signingText = meshContentPexSigningText(
      contentKey: contentKey,
      nodeId: nodeId,
      signingPublicKey: signingPublicKey,
      role: role,
      bitfield: bitfield,
      descriptor: descriptor,
    );
    final String signature = await signMeshContentBytes(
      Uint8List.fromList(utf8.encode(signingText)),
    );
    return MeshContentPexPeer(
      nodeId: nodeId,
      signingPublicKey: signingPublicKey,
      role: role,
      bitfield: bitfield,
      descriptor: descriptor,
      signature: signature,
    );
  }

  Future<void> _publishChatPex(
    MeshChatAttachmentRef ref,
    MeshChatAttachmentStore store,
  ) async {
    if (!_meshActive || _disposed) {
      return;
    }
    try {
      final MeshChatAttachmentDescriptor? descriptor = await store
          .currentDescriptor(ref);
      if (descriptor == null || descriptor.chunkCount <= 0) {
        return;
      }
      final bool complete = await store.hasCompleteData(ref);
      Set<int> indices;
      if (complete) {
        indices = <int>{
          for (int index = 0; index < descriptor.chunkCount; index++) index,
        };
      } else {
        indices = (await store.storedChunkIndices(ref))
            .where((int index) => index >= 0 && index < descriptor.chunkCount)
            .toSet();
        if (indices.isEmpty) {
          return;
        }
      }
      final String role = complete ? 'seed' : 'leech';
      final String bitfield = encodeMeshContentBitfield(
        indices,
        descriptor.chunkCount,
      );
      final MeshContentPexPeer? self = await _buildSelfPexPeer(
        contentKey: ref.contentKey,
        role: role,
        bitfield: bitfield,
        descriptor: descriptor.encode(),
      );
      if (self == null) {
        return;
      }
      final List<MeshContentPexPeer> peers = <MeshContentPexPeer>[self];
      for (final MeshContentPexPeer peer in _pexPeerRecords(ref.contentKey)) {
        if (peer.nodeId == self.nodeId ||
            peers.length >= kMeshContentPexMaxPeers) {
          continue;
        }
        peers.add(peer);
      }
      await _publishPex(contentKey: ref.contentKey, peers: peers);
    } on Object catch (error) {
      _warn('Chat PEX publish failed: ${_describeError(error)}');
    }
  }

  Future<void> _publishExpressionPex(
    MeshExpressionRef ref,
    MeshExpressionStore store,
  ) async {
    if (!_meshActive || _disposed) {
      return;
    }
    try {
      final MeshExpressionDescriptor? descriptor = await store
          .currentDescriptor(ref);
      if (descriptor == null || descriptor.chunkCount <= 0) {
        return;
      }
      if (await store.completeDataFile(ref) == null) {
        return;
      }
      final String bitfield = encodeMeshContentBitfield(<int>{
        for (int index = 0; index < descriptor.chunkCount; index++) index,
      }, descriptor.chunkCount);
      final MeshContentPexPeer? self = await _buildSelfPexPeer(
        contentKey: ref.contentKey,
        role: 'seed',
        bitfield: bitfield,
        descriptor: descriptor.encode(),
      );
      if (self == null) {
        return;
      }
      final List<MeshContentPexPeer> peers = <MeshContentPexPeer>[self];
      for (final MeshContentPexPeer peer in _pexPeerRecords(ref.contentKey)) {
        if (peer.nodeId == self.nodeId ||
            peers.length >= kMeshContentPexMaxPeers) {
          continue;
        }
        peers.add(peer);
      }
      final List<String> recipients = <String>[];
      for (final MeshSeederEntry entry in await _queryExpressionSeeders(
        ref.contentKey,
      )) {
        if (entry.nodeId.isNotEmpty &&
            entry.nodeId != self.nodeId &&
            !recipients.contains(entry.nodeId)) {
          recipients.add(entry.nodeId);
        }
      }
      await _publishPex(
        contentKey: ref.contentKey,
        peers: peers,
        recipients: recipients,
      );
    } on Object catch (error) {
      _warn('Expression PEX publish failed: ${_describeError(error)}');
    }
  }

  Future<void> _publishPex({
    required String contentKey,
    required List<MeshContentPexPeer> peers,
    Iterable<String>? recipients,
  }) async {
    if (!_meshActive || _disposed) {
      return;
    }
    final RelayMeshContentSignaling? signaling = _contentSignaling;
    if (signaling == null) {
      return;
    }
    final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
    final Iterable<String> rawRecipients =
        recipients ?? await _pexRecipientsFor(contentKey);
    final List<String> targets = <String>[];
    for (final String target in rawRecipients) {
      if (target.isEmpty || target == selfNodeId || targets.contains(target)) {
        continue;
      }
      targets.add(target);
      if (targets.length >= 8) {
        break;
      }
    }
    if (targets.isEmpty) {
      return;
    }
    final Map<String, MeshContentPexPeer> unique =
        <String, MeshContentPexPeer>{};
    for (final MeshContentPexPeer peer in peers) {
      if (unique.length >= kMeshContentPexMaxPeers) {
        break;
      }
      unique.putIfAbsent(peer.nodeId, () => peer);
    }
    final List<MeshContentPexPeer> trimmed = _trimPexPeers(
      contentKey,
      unique.values.toList(growable: false),
    );
    if (trimmed.isEmpty) {
      return;
    }
    final MeshContentPex signal = MeshContentPex(
      contentKey: contentKey,
      peers: trimmed,
    );
    final DateTime now = DateTime.now();
    for (final String target in targets) {
      final String key = '$contentKey|$target';
      final DateTime? last = _pexOutboundCooldown[key];
      if (last != null && now.difference(last) < _pexPublishCooldown) {
        continue;
      }
      _pexOutboundCooldown[key] = now;
      final bool sent = await signaling.send(target, signal);
      if (!sent) {
        _pexOutboundCooldown.remove(key);
      }
    }
    if (_pexOutboundCooldown.length > 256) {
      _pexOutboundCooldown.removeWhere(
        (String _, DateTime at) => now.difference(at) > _pexPublishCooldown,
      );
    }
  }

  Future<List<String>> _pexRecipientsFor(String contentKey) async {
    try {
      final List<MeshSwarmEntry> entries = await _queryChatSwarm(contentKey);
      return <String>[for (final MeshSwarmEntry entry in entries) entry.nodeId];
    } on Object {
      return const <String>[];
    }
  }

  List<MeshContentPexPeer> _trimPexPeers(
    String contentKey,
    List<MeshContentPexPeer> peers,
  ) {
    final List<MeshContentPexPeer> out = <MeshContentPexPeer>[];
    for (final MeshContentPexPeer peer in peers) {
      if (out.length >= kMeshContentPexMaxPeers) {
        break;
      }
      final List<MeshContentPexPeer> candidate = <MeshContentPexPeer>[
        ...out,
        peer,
      ];
      final int bytes = utf8
          .encode(
            jsonEncode(
              MeshContentPex(contentKey: contentKey, peers: candidate).toJson(),
            ),
          )
          .length;
      if (bytes > kMeshContentMaxSignalBytes) {
        break;
      }
      out.add(peer);
    }
    return out;
  }

  Uint8List _decodeBase64Url(String value) {
    final int remainder = value.length % 4;
    final String padded = remainder == 0
        ? value
        : value.padRight(value.length + (4 - remainder), '=');
    return Uint8List.fromList(base64Url.decode(padded));
  }

  Future<List<MeshSwarmEntry>> _queryChatSwarm(String contentKey) async {
    List<MeshSwarmEntry> relayEntries = const <MeshSwarmEntry>[];
    Object? relayError;
    try {
      relayEntries = await queryMeshSwarm(contentKey: contentKey);
    } on Object catch (error) {
      relayError = error;
      try {
        final List<MeshSeederEntry> entries = await queryMeshSeeders(
          contentKey: contentKey,
        );
        relayEntries = <MeshSwarmEntry>[
          for (final MeshSeederEntry entry in entries)
            MeshSwarmEntry(
              nodeId: entry.nodeId,
              role: 'seed',
              bitfield: null,
              descriptor: entry.descriptor,
            ),
        ];
        relayError = null;
      } on Object {
        // The PEX cache can still provide peers while the relay is down.
      }
    }
    final List<MeshSwarmEntry> merged = _mergeSwarmEntries(
      relayEntries,
      _pexSwarmEntries(contentKey),
    );
    if (merged.isEmpty && relayError != null) {
      throw relayError;
    }
    return merged;
  }

  Future<List<MeshSeederEntry>> _queryExpressionSeeders(
    String contentKey,
  ) async {
    List<MeshSeederEntry> relayEntries = const <MeshSeederEntry>[];
    Object? relayError;
    try {
      relayEntries = await queryMeshSeeders(contentKey: contentKey);
    } on Object catch (error) {
      relayError = error;
    }
    final List<MeshSeederEntry> out = <MeshSeederEntry>[];
    final Set<String> seen = <String>{};
    for (final MeshSeederEntry entry in relayEntries) {
      if (entry.nodeId.isEmpty || !seen.add(entry.nodeId)) {
        continue;
      }
      out.add(entry);
    }
    for (final MeshSwarmEntry entry in _pexSwarmEntries(contentKey)) {
      if (entry.role != 'seed' ||
          entry.nodeId.isEmpty ||
          !seen.add(entry.nodeId)) {
        continue;
      }
      out.add(
        MeshSeederEntry(nodeId: entry.nodeId, descriptor: entry.descriptor),
      );
    }
    if (out.isEmpty && relayError != null) {
      throw relayError;
    }
    return out;
  }

  Future<bool> _announceChatDescriptorSwarm({
    required String contentKey,
    required MeshChatAttachmentDescriptor descriptor,
  }) async {
    try {
      final String bitfield = encodeMeshContentBitfield(<int>{
        for (int i = 0; i < descriptor.chunkCount; i++) i,
      }, descriptor.chunkCount);
      await announceMeshSwarm(
        contentKey: contentKey,
        role: 'seed',
        descriptor: descriptor.encode(),
        bitfield: bitfield,
      );
      return true;
    } on Object {
      try {
        await announceMeshSeeder(
          contentKey: contentKey,
          descriptor: descriptor.encode(),
        );
        return true;
      } on Object catch (error) {
        _warn('Seeder announce failed: ${_describeError(error)}');
        return false;
      }
    }
  }

  Future<void> _announceChatDescriptor(
    MeshChatAttachmentRef ref,
    MeshChatAttachmentStore store,
  ) async {
    if (!_meshActive) {
      return;
    }
    final MeshChatAttachmentDescriptor? descriptor = await store
        .currentDescriptor(ref);
    if (descriptor == null) {
      return;
    }
    await _announceChatDescriptorSwarm(
      contentKey: ref.contentKey,
      descriptor: descriptor,
    );
    unawaited(_publishChatPex(ref, store));
  }

  Future<void> _announceChatLeech(
    MeshChatAttachmentRef ref,
    MeshChatAttachmentStore store,
  ) async {
    if (!_meshActive) {
      return;
    }
    try {
      final MeshChatAttachmentDescriptor? descriptor = await store
          .currentDescriptor(ref);
      if (descriptor == null || descriptor.chunkCount <= 0) {
        return;
      }
      final Set<int> indices = (await store.storedChunkIndices(ref))
          .where((int index) => index < descriptor.chunkCount)
          .toSet();
      if (indices.isEmpty) {
        return;
      }
      await announceMeshSwarm(
        contentKey: ref.contentKey,
        role: 'leech',
        descriptor: descriptor.encode(),
        bitfield: encodeMeshContentBitfield(indices, descriptor.chunkCount),
      );
      unawaited(_publishChatPex(ref, store));
    } on Object catch (error) {
      _warn('Leecher announce failed: ${_describeError(error)}');
    }
  }

  Future<void> _migrateChatStorageAndRefreshSeeders(
    MeshChatAttachmentStore? store,
    int generation,
  ) async {
    if (store != null) {
      try {
        await store.migrateTransientDataPaths();
      } on Object catch (error) {
        _warn('Chat storage migration failed: ${_describeError(error)}');
      }
    }
    if (_isCurrent(generation)) {
      await _refreshChatSeederAnnouncements();
    }
  }

  Future<void> _refreshChatSeederAnnouncements() async {
    final MeshChatAttachmentStore? store = _chatStore;
    if (store == null || !_meshActive) {
      return;
    }
    try {
      final List<MeshChatAttachmentDescriptor> descriptors = await store
          .listSeedingDescriptors();
      for (final MeshChatAttachmentDescriptor descriptor in descriptors) {
        if (!_isCurrent(_generation)) {
          return;
        }
        final String? key =
            MeshChatAttachmentRef.isChatMeshMessageId(descriptor.messageEventId)
            ? descriptor.messageEventId.substring('chatm_'.length)
            : null;
        if (key == null) {
          continue;
        }
        await _announceChatDescriptorSwarm(
          contentKey: key,
          descriptor: descriptor,
        );
      }
    } on Object catch (error) {
      _warn('Seeder refresh failed: ${_describeError(error)}');
    }
  }

  Future<int> countAttachmentSeeders({
    required String spaceId,
    required String messageEventId,
    required String attachmentId,
  }) async {
    final MeshContentService? service = _content;
    if (service == null) {
      return 0;
    }
    final List<String> candidates = await _contentCandidates(spaceId);
    if (candidates.isEmpty) {
      return 0;
    }
    return service.countSeeders(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      candidates: candidates,
    );
  }

  Future<MeshContentDownloadOutcome> downloadAttachment({
    required String spaceId,
    required String messageEventId,
    required String attachmentId,
    void Function(int received, int total)? onProgress,
  }) async {
    final MeshContentService? service = _content;
    if (service == null) {
      return MeshContentDownloadOutcome.unavailable;
    }
    final List<String> candidates = await _contentCandidates(spaceId);
    return service.download(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      candidates: candidates,
      onProgress: onProgress,
    );
  }

  Future<void> deactivateBackgroundSync() async {
    _cancelBackgroundTimer();
    await stopMeshBackgroundSync();
  }

  Future<bool> deleteLocalContent(
    String contentKey, {
    required bool expression,
  }) async {
    if (!isMeshContentKey(contentKey)) {
      return false;
    }
    if (expression) {
      final MeshExpressionStore? store = _expressionStoreForLocalFiles();
      if (store == null) {
        return false;
      }
      await _waitForExpressionResolution(contentKey);
      await _withdrawLocalContentIfActive(contentKey);
      final bool deleted = await store.deleteByContentKey(contentKey);
      _forgetContentDiscoveryState(contentKey);
      if (deleted) {
        _notifyMeshStorageChanged();
      }
      return deleted;
    }
    final MeshChatAttachmentStore? store = _chatStoreForLocalFiles();
    if (store == null) {
      return false;
    }
    _invalidateChatContentGeneration(contentKey);
    await _waitForChatDownload(contentKey);
    await _withdrawLocalContentIfActive(contentKey);
    final String? localPath = await store.localDataPathForContentKey(
      contentKey,
    );
    final bool privateFile =
        localPath != null && await isPrivateAttachmentPath(localPath);
    final bool deleted = await store.deleteByContentKey(
      contentKey,
      deleteExternalData: privateFile,
    );
    _forgetContentDiscoveryState(contentKey);
    if (deleted) {
      _notifyChatAttachmentStateChanged();
      _notifyMeshStorageChanged();
    }
    return deleted;
  }

  Future<void> _waitForChatDownload(String contentKey) async {
    final Future<MeshChatDownloadResult>? inFlight =
        _chatDownloadInFlight[contentKey];
    if (inFlight == null) {
      return;
    }
    try {
      await inFlight;
    } on Object {
      // Cleanup proceeds even when the pending download failed.
    }
  }

  Future<void> _waitForExpressionResolution(String contentKey) async {
    final Future<File?>? inFlight = _expressionResolutions[contentKey];
    if (inFlight == null) {
      return;
    }
    try {
      await inFlight;
    } on Object {
      // Cleanup proceeds even when the pending resolution failed.
    }
  }

  void _invalidateChatContentGeneration(String contentKey) {
    _chatContentGeneration[contentKey] =
        (_chatContentGeneration[contentKey] ?? 0) + 1;
    _chatBackgroundRetryKeys.remove(contentKey);
  }

  void _forgetContentDiscoveryState(String contentKey) {
    _seederPresenceCache.remove(contentKey);
    _seederPresenceInFlight.remove(contentKey);
    _pexCache.remove(contentKey);
    _pexOutboundCooldown.removeWhere(
      (String key, _) => key == contentKey || key.startsWith('$contentKey|'),
    );
    _pexGossipReplied.removeWhere(
      (String key) => key == contentKey || key.startsWith('$contentKey|'),
    );
    _chatBackgroundRetryKeys.remove(contentKey);
    _contentSpaceIds.remove(contentKey);
    _expressionNegativeUntil.remove(contentKey);
    _expressionResolutions.remove(contentKey);
    _clearLiveDownload(contentKey);
  }

  Future<void> _withdrawLocalContentIfActive(String contentKey) async {
    if (!_meshActive) {
      return;
    }
    try {
      await _withdrawChatSwarm(contentKey);
    } on Object catch (error) {
      _warn('Seeder withdraw failed: ${_describeError(error)}');
    }
  }

  void _notifyChatAttachmentStateChanged() {
    if (!_disposed) {
      chatAttachmentStateRevision.value++;
    }
  }

  void _notifyMeshStorageChanged() {
    if (!_disposed) {
      meshStorageRevision.value++;
    }
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _generation++;
    _seederPresenceCache.clear();
    _seederPresenceInFlight.clear();
    _spaceContentTraffic.clear();
    _contentSpaceIds.clear();
    _liveTransfers.clear();
    _chatDownloadInFlight.clear();
    _chatBackgroundRetryKeys.clear();
    _cancelBackgroundTimer();
    _cancelInboxPolling();
    _inboxMessageHandler = null;
    _offlineRecipientResolver = null;
    _offlineMessageRemovedHandler = null;
    unawaited(_disposeContentPlane());
    status.dispose();
    transfers.dispose();
    chatAttachmentStateRevision.dispose();
    meshStorageRevision.dispose();
  }

  Future<void> _reconcileBackgroundSync(String userId, int generation) async {
    if (!isFluxerMeshSupported || !MeshConfig.isConfigured) {
      return;
    }
    final MeshBackgroundSyncState state = await syncMeshBackgroundSyncForUser(
      userId,
    );
    if (!_isCurrent(generation)) {
      return;
    }
    if (state.optedIn) {
      _scheduleBackgroundSync(userId, generation);
    } else {
      _cancelBackgroundTimer();
    }
  }

  void _scheduleBackgroundSync(String userId, int generation) {
    if (!_isCurrent(generation) || _activeUserId != userId) {
      return;
    }
    _backgroundTimer?.cancel();
    _backgroundTimer = Timer.periodic(_backgroundSyncInterval, (_) {
      if (!_isCurrent(generation) || _activeUserId != userId) {
        _cancelBackgroundTimer();
        return;
      }
      unawaited(_enqueue(() => _runBackgroundSync(userId, generation)));
    });
  }

  void _cancelBackgroundTimer() {
    _backgroundTimer?.cancel();
    _backgroundTimer = null;
  }

  Future<void> _runBackgroundSync(String userId, int generation) async {
    if (!_isCurrent(generation) ||
        _activeUserId != userId ||
        !isFluxerMeshSupported ||
        !MeshConfig.isConfigured) {
      return;
    }
    if (!_nodeInitialized) {
      await _initialize(userId, generation);
      return;
    }
    final MeshRuntimeStatus previous = status.value;
    _setStatus(
      generation,
      MeshRuntimeStatus(
        phase: MeshSyncPhase.syncing,
        nodeId: previous.nodeId,
        outboxCount: previous.outboxCount,
        inboxCount: previous.inboxCount,
        offlineCount: previous.offlineCount,
        groupCount: previous.groupCount,
        eventCount: previous.eventCount,
      ),
    );
    MeshNodeStatus? latestStatus;
    try {
      final MeshSyncSummary sync = await syncMeshNode();
      if (!_isCurrent(generation)) {
        return;
      }
      _rememberOrigins(sync);
      if (sync.ok) {
        debugPrint(
          '[FluxerMesh] Background sync ok '
          'published=${sync.publish.accepted} pulls=${sync.pulls.length}',
        );
      } else {
        final int failedPulls = sync.pulls
            .where((MeshPullSummary pull) => pull.error != null)
            .length;
        _warn(
          'Background sync completed with errors: '
          'publish=${sync.publish.error?.message ?? 'ok'} '
          'failedPulls=$failedPulls',
        );
      }
      final int offlineRemaining = await _flushOfflineQueue(generation);
      if (!_isCurrent(generation)) {
        return;
      }
      await _pullInbox(generation);
      if (!_isCurrent(generation)) {
        return;
      }
      try {
        final MeshNodeStatus syncedStatus = await getMeshNodeStatus();
        if (!_isCurrent(generation)) {
          return;
        }
        latestStatus = syncedStatus;
      } on Object catch (error) {
        if (!_isCurrent(generation)) {
          return;
        }
        _warn('Post-sync status failed: ${_describeError(error)}');
      }
      if (!_isCurrent(generation)) {
        return;
      }
      final bool outOfSync =
          !sync.ok ||
          sync.publish.remaining > 0 ||
          sync.publish.exhausted ||
          (latestStatus?.outboxSize ?? 0) > 0 ||
          (latestStatus?.inboxSize ?? 0) > 0 ||
          offlineRemaining > 0;
      try {
        final MeshTransferStats nextTransfers = await getMeshTransferStats();
        _setTransfers(generation, nextTransfers);
      } on Object catch (error) {
        if (!_isCurrent(generation)) {
          return;
        }
        _warn('Transfer stats failed: ${_describeError(error)}');
      }
      _setStatus(
        generation,
        MeshRuntimeStatus(
          phase: outOfSync ? MeshSyncPhase.outOfSync : MeshSyncPhase.synced,
          nodeId: latestStatus?.identity.nodeId ?? previous.nodeId,
          outboxCount: latestStatus?.outboxSize ?? sync.publish.remaining,
          inboxCount: latestStatus?.inboxSize ?? 0,
          offlineCount: offlineRemaining,
          groupCount: latestStatus?.groupCount ?? previous.groupCount,
          eventCount: latestStatus?.eventCount ?? previous.eventCount,
          lastError: outOfSync ? _syncFailureDescription(sync) : null,
        ),
      );
    } on Object catch (error) {
      if (!_isCurrent(generation)) {
        return;
      }
      final String description = _describeError(error);
      _warn('Background sync failed: $description');
      _setStatus(
        generation,
        MeshRuntimeStatus(
          phase: MeshSyncPhase.outOfSync,
          nodeId: previous.nodeId,
          outboxCount: previous.outboxCount,
          inboxCount: previous.inboxCount,
          offlineCount: previous.offlineCount,
          groupCount: previous.groupCount,
          eventCount: previous.eventCount,
          lastError: description,
        ),
      );
    }
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final Future<void> next = _queue.then((_) async {
      if (_disposed) {
        return;
      }
      try {
        await action();
      } on Object catch (error, stackTrace) {
        talker.error('[FluxerMesh] Runtime action failed', error, stackTrace);
      }
    });
    _queue = next;
    return next;
  }

  Future<void> _initialize(String userId, int generation) async {
    if (!_isCurrent(generation)) {
      return;
    }
    if (!isFluxerMeshSupported) {
      _setStatus(generation, const MeshRuntimeStatus());
      return;
    }
    if (!MeshConfig.isConfigured) {
      debugPrint('[FluxerMesh] Disabled: MESH_RELAY_URL is not configured');
      _setStatus(generation, const MeshRuntimeStatus());
      return;
    }
    final String relayUrl = MeshConfig.relayUrl;
    MeshNodeStatus? latestStatus;
    debugPrint('[FluxerMesh] Initializing user=$userId relay=$relayUrl');
    try {
      final Future<void>? disposal = _contentDisposeFuture;
      if (disposal != null) {
        await disposal;
      }
      if (!_isCurrent(generation)) {
        return;
      }
      final MeshNodeIdentity identity = await initializeMeshNode(
        userId: userId,
        relayUrl: relayUrl,
      );
      if (!_isCurrent(generation)) {
        return;
      }
      _nodeInitialized = true;
      _activeNodeId = identity.nodeId;
      _activeSigningPublicKey = identity.signingPublicKey;
      debugPrint('[FluxerMesh] Initialized node=${identity.nodeId}');
      await _configureInboxSession(generation);
      if (!_isCurrent(generation)) {
        return;
      }
      _startInboxPolling(generation);
      await _pullInbox(generation);
      if (!_isCurrent(generation)) {
        return;
      }
      try {
        final MeshNodeStatus initialStatus = await getMeshNodeStatus();
        if (!_isCurrent(generation)) {
          return;
        }
        latestStatus = initialStatus;
        debugPrint(
          '[FluxerMesh] Store groups=${initialStatus.groupCount} '
          'events=${initialStatus.eventCount} '
          'outbox=${initialStatus.outboxSize} '
          'inbox=${initialStatus.inboxSize}',
        );
      } on Object catch (error) {
        if (!_isCurrent(generation)) {
          return;
        }
        _warn('Status failed: ${_describeError(error)}');
      }

      final String registrationSecret = MeshConfig.registrationSecret;
      if (registrationSecret.isEmpty) {
        debugPrint(
          '[FluxerMesh] MESH_REGISTRATION_SECRET is not configured; '
          'skipping node registration',
        );
      } else {
        try {
          final MeshRegistration registration = await registerMeshNode(
            registrationSecret: registrationSecret,
          );
          if (!_isCurrent(generation)) {
            return;
          }
          debugPrint(
            '[FluxerMesh] Registered node=${registration.nodeId} '
            'status=${registration.status} created=${registration.created}',
          );
        } on Object catch (error) {
          if (!_isCurrent(generation)) {
            return;
          }
          _warn('Registration failed: ${_describeError(error)}');
        }
      }

      if (!_isCurrent(generation)) {
        return;
      }
      _startContentPlane(generation);
      await _publishTrafficVisibility();
      if (!_isCurrent(generation)) {
        return;
      }
      final MeshSyncSummary sync = await syncMeshNode();
      if (!_isCurrent(generation)) {
        return;
      }
      _rememberOrigins(sync);
      if (sync.ok) {
        debugPrint(
          '[FluxerMesh] Sync ok published=${sync.publish.accepted} '
          'pulls=${sync.pulls.length}',
        );
      } else {
        final int failedPulls = sync.pulls
            .where((MeshPullSummary pull) => pull.error != null)
            .length;
        _warn(
          'Sync completed with errors: '
          'publish=${sync.publish.error?.message ?? 'ok'} '
          'failedPulls=$failedPulls',
        );
      }
      final int offlineRemaining = await _flushOfflineQueue(generation);
      if (!_isCurrent(generation)) {
        return;
      }
      await _pullInbox(generation);
      if (!_isCurrent(generation)) {
        return;
      }
      try {
        final MeshNodeStatus syncedStatus = await getMeshNodeStatus();
        if (!_isCurrent(generation)) {
          return;
        }
        latestStatus = syncedStatus;
      } on Object catch (error) {
        if (!_isCurrent(generation)) {
          return;
        }
        _warn('Post-sync status failed: ${_describeError(error)}');
      }
      if (!_isCurrent(generation)) {
        return;
      }
      final bool outOfSync =
          !sync.ok ||
          sync.publish.remaining > 0 ||
          sync.publish.exhausted ||
          (latestStatus?.outboxSize ?? 0) > 0 ||
          (latestStatus?.inboxSize ?? 0) > 0 ||
          offlineRemaining > 0;
      try {
        final MeshTransferStats nextTransfers = await getMeshTransferStats();
        _setTransfers(generation, nextTransfers);
      } on Object catch (error) {
        if (!_isCurrent(generation)) {
          return;
        }
        _warn('Transfer stats failed: ${_describeError(error)}');
      }
      _setStatus(
        generation,
        MeshRuntimeStatus(
          phase: outOfSync ? MeshSyncPhase.outOfSync : MeshSyncPhase.synced,
          nodeId: identity.nodeId,
          outboxCount: latestStatus?.outboxSize ?? sync.publish.remaining,
          inboxCount: latestStatus?.inboxSize ?? 0,
          offlineCount: offlineRemaining,
          groupCount: latestStatus?.groupCount ?? 0,
          eventCount: latestStatus?.eventCount ?? 0,
          lastError: outOfSync ? _syncFailureDescription(sync) : null,
        ),
      );
    } on Object catch (error) {
      if (!_isCurrent(generation)) {
        return;
      }
      final String description = _describeError(error);
      _warn('Initialization failed: $description');
      _setStatus(
        generation,
        MeshRuntimeStatus(
          phase: MeshSyncPhase.outOfSync,
          lastError: description,
        ),
      );
    }
  }

  Future<void> _configureInboxSession(int generation) async {
    final String? apiBaseUrl = _inboxApiBaseUrl;
    final String? authToken = _inboxAuthToken;
    if (apiBaseUrl == null || authToken == null) {
      debugPrint('[FluxerMesh] Inbox session not configured');
      return;
    }
    try {
      await configureMeshInbox(
        apiBaseUrl: apiBaseUrl,
        authToken: formatSessionAuthorizationHeader(authToken),
      );
      if (!_isCurrent(generation)) {
        return;
      }
      final MeshInboxDeviceRegistration registration =
          await registerMeshInboxDevice();
      if (!_isCurrent(generation)) {
        return;
      }
      debugPrint(
        '[FluxerMesh] Inbox device registered node=${registration.device.nodeId} '
        'created=${registration.created}',
      );
    } on Object catch (error) {
      if (!_isCurrent(generation)) {
        return;
      }
      _warn('Inbox session setup failed: ${_describeError(error)}');
    }
  }

  void _startContentPlane(int generation) {
    if (_disposed || !_isCurrent(generation) || _content != null) {
      return;
    }
    try {
      final RelayMeshContentSignaling signaling = RelayMeshContentSignaling();
      final String? userId = _activeUserId;
      final MeshChatAttachmentStore? chatStore = userId == null
          ? null
          : MeshChatAttachmentStore(userId);
      final MeshExpressionStore? expressionStore = userId == null
          ? null
          : MeshExpressionStore(userId);
      _chatStore = chatStore;
      _expressionStore = expressionStore;
      final MeshContentService service = MeshContentService(
        signaling: signaling,
        iceServers: MeshConfig.iceServers,
        store: chatStore == null || expressionStore == null
            ? const NativeMeshContentStore()
            : MeshChatCompositeContentStore(
                chat: chatStore,
                expressions: expressionStore,
                native: const NativeMeshContentStore(),
              ),
        onChunkServed: (String messageEventId, String _, int bytes) =>
            unawaited(_recordContentServedFor(messageEventId, bytes)),
      );
      _contentSignaling = signaling;
      _content = service;
      service.start();
      final StreamSubscription<MeshContentSignalEnvelope>? oldSubscription =
          _contentSignalSubscription;
      if (oldSubscription != null) {
        unawaited(oldSubscription.cancel());
      }
      _contentSignalSubscription = signaling.incoming.listen(
        _handleContentSignal,
      );
      _seederRefreshTimer?.cancel();
      _seederRefreshTimer = Timer.periodic(const Duration(minutes: 2), (_) {
        unawaited(_refreshChatSeederAnnouncements());
        unawaited(_refreshExpressionSeederAnnouncements());
      });
      unawaited(_migrateChatStorageAndRefreshSeeders(chatStore, generation));
      unawaited(_refreshExpressionSeederAnnouncements());
      debugPrint(
        '[FluxerMesh] Content plane started '
        'iceServers=${MeshConfig.iceServers.length}',
      );
    } on Object catch (error) {
      _warn('Content plane failed to start: ${_describeError(error)}');
    }
  }

  Future<void> _disposeContentPlane() {
    final MeshContentService? service = _content;
    final RelayMeshContentSignaling? signaling = _contentSignaling;
    final StreamSubscription<MeshContentSignalEnvelope>? subscription =
        _contentSignalSubscription;
    _content = null;
    _contentSignaling = null;
    _contentSignalSubscription = null;
    if (subscription != null) {
      unawaited(subscription.cancel());
    }
    _seederRefreshTimer?.cancel();
    _seederRefreshTimer = null;
    final Future<void>? previous = _contentDisposeFuture;
    final Future<void> disposal = () async {
      if (previous != null) {
        await previous;
      }
      await service?.dispose();
      await signaling?.dispose();
    }();
    _contentDisposeFuture = disposal;
    return disposal;
  }

  Future<List<String>> _contentCandidates(String spaceId) async {
    final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
    final Set<String> candidates = <String>{};
    bool foundGroup = false;
    for (final MeshGroup group in await listMeshGroups()) {
      if (group.spaceId != spaceId) {
        continue;
      }
      foundGroup = true;
      for (final MeshGroupMember member in group.members) {
        final String deviceId = member.deviceId;
        if (deviceId.isNotEmpty && deviceId != selfNodeId) {
          candidates.add(deviceId);
        }
      }
    }
    if (!foundGroup) {
      for (final String origin in _knownOrigins) {
        if (origin.isNotEmpty && origin != selfNodeId) {
          candidates.add(origin);
        }
      }
    }
    return candidates.toList(growable: false);
  }

  void _rememberOrigins(MeshSyncSummary sync) {
    for (final MeshPullSummary pull in sync.pulls) {
      if (pull.origin.isNotEmpty) {
        _knownOrigins.add(pull.origin);
      }
    }
  }

  void _setStatus(int generation, MeshRuntimeStatus next) {
    if (!_isCurrent(generation)) {
      return;
    }
    status.value = next;
  }

  Future<void> _publishTrafficVisibility() async {
    try {
      await setMeshTrafficVisibility(visible: _shareOwnTraffic);
    } on Object catch (error) {
      _warn('Traffic visibility update failed: ${_describeError(error)}');
    }
  }

  Future<void> _refreshTransfers() async {
    if (_disposed || !_nodeInitialized || !_meshConfigured) {
      return;
    }
    final int generation = _generation;
    try {
      final MeshTransferStats next = await getMeshTransferStats();
      if (_isCurrent(generation)) {
        _setTransfers(generation, next);
      }
    } on Object catch (error) {
      _warn('Transfer stats failed: ${_describeError(error)}');
    }
  }

  void _setTransfers(int generation, MeshTransferStats next) {
    if (!_isCurrent(generation)) {
      return;
    }
    _nativeTransfers = next;
    transfers.value = _mergeContentTraffic(next);
  }

  MeshTransferStats _mergeContentTraffic(MeshTransferStats native) {
    final Map<
      String,
      ({int sentBytes, int receivedBytes, int sentEvents, int receivedEvents})
    >
    merged =
        <
          String,
          ({
            int sentBytes,
            int receivedBytes,
            int sentEvents,
            int receivedEvents,
          })
        >{};
    void addBytes(String userId, {int sent = 0, int received = 0}) {
      if (sent <= 0 && received <= 0) {
        return;
      }
      final current =
          merged[userId] ??
          (sentBytes: 0, receivedBytes: 0, sentEvents: 0, receivedEvents: 0);
      merged[userId] = (
        sentBytes: current.sentBytes + sent,
        receivedBytes: current.receivedBytes + received,
        sentEvents: current.sentEvents,
        receivedEvents: current.receivedEvents,
      );
    }

    final Map<String, ({int sentBytes, int receivedBytes})> spaceMerged =
        <String, ({int sentBytes, int receivedBytes})>{};
    void addSpaceBytes(String? spaceId, {int sent = 0, int received = 0}) {
      final String? normalized = _normalizeSpaceId(spaceId);
      if (normalized == null || (sent <= 0 && received <= 0)) {
        return;
      }
      final current =
          spaceMerged[normalized] ?? (sentBytes: 0, receivedBytes: 0);
      spaceMerged[normalized] = (
        sentBytes: current.sentBytes + sent,
        receivedBytes: current.receivedBytes + received,
      );
    }

    for (final MapEntry<String, _MeshContentTraffic> entry
        in _spaceContentTraffic.entries) {
      addSpaceBytes(
        entry.key,
        sent: entry.value.sentBytes,
        received: entry.value.receivedBytes,
      );
    }

    for (final MeshUserTransferStats user in native.users) {
      merged[user.userId] = (
        sentBytes: user.sentBytes,
        receivedBytes: user.receivedBytes,
        sentEvents: user.sentEvents,
        receivedEvents: user.receivedEvents,
      );
    }
    var contentTotal = 0;
    for (final MapEntry<String, _MeshContentTraffic> entry
        in _contentTraffic.entries) {
      final _MeshContentTraffic traffic = entry.value;
      if (traffic.sentBytes <= 0 && traffic.receivedBytes <= 0) {
        continue;
      }
      addBytes(
        entry.key,
        sent: traffic.sentBytes,
        received: traffic.receivedBytes,
      );
      contentTotal += traffic.sentBytes + traffic.receivedBytes;
    }
    var liveTotal = 0;
    final String? selfUserId = _activeUserId;
    for (final _MeshLiveTransfer live in _liveTransfers.values) {
      final int received = live.receivedBytes;
      if (received <= 0) {
        continue;
      }
      if (selfUserId != null) {
        addBytes(selfUserId, received: received);
        addSpaceBytes(live.spaceId, received: received);
        liveTotal += received;
      }
      final String? author = live.authorUserId?.trim();
      if (author != null && author.isNotEmpty && author != selfUserId) {
        addBytes(author, sent: received);
        liveTotal += received;
      }
    }
    final List<MeshUserTransferStats> users =
        merged.entries
            .map(
              (
                MapEntry<
                  String,
                  ({
                    int sentBytes,
                    int receivedBytes,
                    int sentEvents,
                    int receivedEvents,
                  })
                >
                entry,
              ) => MeshUserTransferStats(
                userId: entry.key,
                sentBytes: entry.value.sentBytes,
                receivedBytes: entry.value.receivedBytes,
                sentEvents: entry.value.sentEvents,
                receivedEvents: entry.value.receivedEvents,
              ),
            )
            .toList(growable: false)
          ..sort((MeshUserTransferStats a, MeshUserTransferStats b) {
            final int totalA = a.sentBytes + a.receivedBytes;
            final int totalB = b.sentBytes + b.receivedBytes;
            if (totalA != totalB) {
              return totalB.compareTo(totalA);
            }
            final int sent = b.sentBytes.compareTo(a.sentBytes);
            if (sent != 0) {
              return sent;
            }
            return a.userId.compareTo(b.userId);
          });
    final Set<String> hidden = Set<String>.of(native.hiddenUserIds);
    if (!_shareOwnTraffic && _activeUserId != null) {
      hidden.add(_activeUserId!);
    }
    final Map<String, MeshSpaceTransferStats> spacesById =
        <String, MeshSpaceTransferStats>{
          for (final MeshSpaceTransferStats space in native.spaces)
            space.spaceId: space,
        };
    if (selfUserId != null) {
      for (final MapEntry<String, ({int sentBytes, int receivedBytes})> entry
          in spaceMerged.entries) {
        final int sent = entry.value.sentBytes;
        final int received = entry.value.receivedBytes;
        if (sent <= 0 && received <= 0) {
          continue;
        }
        final MeshSpaceTransferStats? existing = spacesById[entry.key];
        if (existing == null) {
          spacesById[entry.key] = MeshSpaceTransferStats(
            spaceId: entry.key,
            kind: '',
            name: entry.key,
            totalBytes: sent + received,
            totalEvents: 0,
            users: <MeshUserTransferStats>[
              MeshUserTransferStats(
                userId: selfUserId,
                sentBytes: sent,
                receivedBytes: received,
                sentEvents: 0,
                receivedEvents: 0,
              ),
            ],
          );
          continue;
        }
        final List<MeshUserTransferStats> spaceUsers =
            List<MeshUserTransferStats>.of(existing.users);
        final int userIndex = spaceUsers.indexWhere(
          (MeshUserTransferStats user) => user.userId == selfUserId,
        );
        if (userIndex >= 0) {
          final MeshUserTransferStats current = spaceUsers[userIndex];
          spaceUsers[userIndex] = MeshUserTransferStats(
            userId: current.userId,
            sentBytes: current.sentBytes + sent,
            receivedBytes: current.receivedBytes + received,
            sentEvents: current.sentEvents,
            receivedEvents: current.receivedEvents,
          );
        } else {
          spaceUsers.add(
            MeshUserTransferStats(
              userId: selfUserId,
              sentBytes: sent,
              receivedBytes: received,
              sentEvents: 0,
              receivedEvents: 0,
            ),
          );
        }
        spaceUsers.sort((MeshUserTransferStats a, MeshUserTransferStats b) {
          final int totalA = a.sentBytes + a.receivedBytes;
          final int totalB = b.sentBytes + b.receivedBytes;
          if (totalA != totalB) {
            return totalB.compareTo(totalA);
          }
          final int sentOrder = b.sentBytes.compareTo(a.sentBytes);
          if (sentOrder != 0) {
            return sentOrder;
          }
          return a.userId.compareTo(b.userId);
        });
        spacesById[entry.key] = MeshSpaceTransferStats(
          spaceId: existing.spaceId,
          kind: existing.kind,
          name: existing.name,
          totalBytes: existing.totalBytes + sent + received,
          totalEvents: existing.totalEvents,
          users: spaceUsers,
        );
      }
    }
    final List<MeshSpaceTransferStats> spaces =
        spacesById.values.toList(growable: false)
          ..sort((MeshSpaceTransferStats a, MeshSpaceTransferStats b) {
            final int totalOrder = b.totalBytes.compareTo(a.totalBytes);
            if (totalOrder != 0) {
              return totalOrder;
            }
            return a.spaceId.compareTo(b.spaceId);
          });
    return MeshTransferStats(
      spaces: spaces,
      users: users,
      totalBytes: native.totalBytes + contentTotal + liveTotal,
      totalEvents: native.totalEvents,
      hiddenUserIds: hidden.toList(growable: false)..sort(),
    );
  }

  String _contentTrafficKey(String userId) =>
      'fluxer_mesh_content_traffic_v1_$userId';

  String _contentSpaceTrafficKey(String userId) =>
      'fluxer_mesh_content_space_traffic_v1_$userId';

  String? _normalizeSpaceId(String? spaceId) {
    final String? trimmed = spaceId?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _loadContentTraffic(String userId) async {
    if (_contentTrafficLoadedFor == userId || _disposed) {
      return;
    }
    _contentTrafficLoadedFor = userId;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_contentTrafficKey(userId));
      if (raw == null || raw.isEmpty || _disposed || _activeUserId != userId) {
        return;
      }
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) {
        return;
      }
      bool changed = false;
      for (final MapEntry<Object?, Object?> entry in decoded.entries) {
        final Object? key = entry.key;
        final Object? value = entry.value;
        if (key is! String || value is! Map<Object?, Object?>) {
          continue;
        }
        final Object? rawSent = value['s'];
        final Object? rawReceived = value['r'];
        final int sent = rawSent is int ? rawSent : 0;
        final int received = rawReceived is int ? rawReceived : 0;
        if (sent <= 0 && received <= 0) {
          continue;
        }
        final _MeshContentTraffic current =
            _contentTraffic[key] ?? const _MeshContentTraffic();
        _contentTraffic[key] = _MeshContentTraffic(
          sentBytes: current.sentBytes + sent,
          receivedBytes: current.receivedBytes + received,
        );
        changed = true;
      }
      final String? rawSpaces = prefs.getString(
        _contentSpaceTrafficKey(userId),
      );
      if (rawSpaces != null &&
          rawSpaces.isNotEmpty &&
          !_disposed &&
          _activeUserId == userId) {
        final Object? decodedSpaces = jsonDecode(rawSpaces);
        if (decodedSpaces is Map<Object?, Object?>) {
          for (final MapEntry<Object?, Object?> entry
              in decodedSpaces.entries) {
            final Object? key = entry.key;
            final Object? value = entry.value;
            if (key is! String || value is! Map<Object?, Object?>) {
              continue;
            }
            final Object? rawSent = value['s'];
            final Object? rawReceived = value['r'];
            final int sent = rawSent is int ? rawSent : 0;
            final int received = rawReceived is int ? rawReceived : 0;
            if (sent <= 0 && received <= 0) {
              continue;
            }
            final _MeshContentTraffic current =
                _spaceContentTraffic[key] ?? const _MeshContentTraffic();
            _spaceContentTraffic[key] = _MeshContentTraffic(
              sentBytes: current.sentBytes + sent,
              receivedBytes: current.receivedBytes + received,
            );
            changed = true;
          }
        }
      }
      if (changed && !_disposed && _activeUserId == userId) {
        transfers.value = _mergeContentTraffic(_nativeTransfers);
      }
    } on Object catch (error) {
      _warn('Content traffic load failed: ${_describeError(error)}');
    }
  }

  void _persistContentTraffic() {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return;
    }
    final Map<String, Object?> payload = <String, Object?>{
      for (final MapEntry<String, _MeshContentTraffic> entry
          in _contentTraffic.entries)
        if (entry.value.sentBytes > 0 || entry.value.receivedBytes > 0)
          entry.key: <String, int>{
            's': entry.value.sentBytes,
            'r': entry.value.receivedBytes,
          },
    };
    final Map<String, Object?> spacePayload = <String, Object?>{
      for (final MapEntry<String, _MeshContentTraffic> entry
          in _spaceContentTraffic.entries)
        if (entry.value.sentBytes > 0 || entry.value.receivedBytes > 0)
          entry.key: <String, int>{
            's': entry.value.sentBytes,
            'r': entry.value.receivedBytes,
          },
    };
    unawaited(_writeContentTraffic(userId, payload));
    unawaited(_writeContentSpaceTraffic(userId, spacePayload));
  }

  Future<void> _writeContentTraffic(
    String userId,
    Map<String, Object?> payload,
  ) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_contentTrafficKey(userId), jsonEncode(payload));
    } on Object catch (error) {
      _warn('Content traffic persist failed: ${_describeError(error)}');
    }
  }

  Future<void> _writeContentSpaceTraffic(
    String userId,
    Map<String, Object?> payload,
  ) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _contentSpaceTrafficKey(userId),
        jsonEncode(payload),
      );
    } on Object catch (error) {
      _warn('Content space traffic persist failed: ${_describeError(error)}');
    }
  }

  Future<void> _recordContentServedFor(String messageEventId, int bytes) async {
    final String? userId = _activeUserId;
    if (_disposed || bytes <= 0 || userId == null) {
      return;
    }
    final String? contentKey =
        MeshChatAttachmentRef.isChatMeshMessageId(messageEventId)
        ? messageEventId.substring('chatm_'.length)
        : null;
    String? spaceId;
    if (contentKey != null) {
      spaceId = _contentSpaceIds[contentKey];
      if (spaceId == null) {
        final MeshChatAttachmentStore? store = _ensureChatStore();
        if (store != null) {
          try {
            spaceId = await store.guildIdForContentKey(contentKey);
          } on Object catch (error) {
            _warn('Content space lookup failed: ${_describeError(error)}');
          }
          if (_disposed || _activeUserId != userId) {
            return;
          }
          if (spaceId != null) {
            _contentSpaceIds[contentKey] = spaceId;
          }
        }
      }
    }
    if (_disposed || _activeUserId != userId) {
      return;
    }
    _recordContentServed(bytes, spaceId: spaceId);
  }

  void _recordContentServed(int bytes, {String? spaceId}) {
    final String? userId = _activeUserId;
    if (bytes <= 0 || userId == null) {
      return;
    }
    final String? normalizedSpace = _normalizeSpaceId(spaceId);
    if (normalizedSpace != null) {
      _addSpaceContentTraffic(normalizedSpace, sent: bytes, notify: false);
    }
    _addContentTraffic(userId, sent: bytes);
  }

  void _recordContentDownloaded(
    int bytes,
    String? authorUserId, {
    String? spaceId,
  }) {
    final String? userId = _activeUserId;
    if (bytes <= 0 || userId == null) {
      return;
    }
    final String? normalizedSpace = _normalizeSpaceId(spaceId);
    if (normalizedSpace != null) {
      _addSpaceContentTraffic(normalizedSpace, received: bytes, notify: false);
    }
    _addContentTraffic(userId, received: bytes, persist: false);
    final String? author = authorUserId?.trim();
    if (author != null && author.isNotEmpty && author != userId) {
      _addContentTraffic(author, sent: bytes);
    } else {
      _persistContentTraffic();
    }
  }

  void _resetLiveDownload(String key) {
    if (_liveTransfers.remove(key) != null && !_disposed) {
      transfers.value = _mergeContentTraffic(_nativeTransfers);
    }
  }

  void _recordLiveDownload(
    String key,
    int bytes,
    String? authorUserId, {
    String? spaceId,
  }) {
    if (_disposed || bytes <= 0 || _activeUserId == null) {
      return;
    }
    final _MeshLiveTransfer? current = _liveTransfers[key];
    final String? author = authorUserId?.trim();
    _liveTransfers[key] = _MeshLiveTransfer(
      authorUserId: author == null || author.isEmpty ? null : author,
      receivedBytes: (current?.receivedBytes ?? 0) + bytes,
      spaceId: _normalizeSpaceId(spaceId) ?? current?.spaceId,
    );
    transfers.value = _mergeContentTraffic(_nativeTransfers);
  }

  Future<MeshContentDownloadOutcome> _runLiveDownload({
    required String key,
    required String? authorUserId,
    String? spaceId,
    required Future<MeshContentDownloadOutcome> Function(
      void Function(int bytes) onBytesReceived,
    )
    run,
  }) async {
    _resetLiveDownload(key);
    MeshContentDownloadOutcome? outcome;
    try {
      outcome = await run(
        (int bytes) =>
            _recordLiveDownload(key, bytes, authorUserId, spaceId: spaceId),
      );
      return outcome;
    } finally {
      if (outcome != MeshContentDownloadOutcome.complete) {
        _clearLiveDownload(key);
      }
    }
  }

  void _finishLiveDownload(
    String key,
    int bytes,
    String? authorUserId, {
    String? spaceId,
  }) {
    final bool hadLive = _liveTransfers.remove(key) != null;
    if (bytes <= 0 || _activeUserId == null) {
      if (hadLive && !_disposed) {
        transfers.value = _mergeContentTraffic(_nativeTransfers);
      }
      return;
    }
    _recordContentDownloaded(bytes, authorUserId, spaceId: spaceId);
  }

  void _clearLiveDownload(String key) {
    if (_liveTransfers.remove(key) != null && !_disposed) {
      transfers.value = _mergeContentTraffic(_nativeTransfers);
    }
  }

  void _addSpaceContentTraffic(
    String spaceId, {
    int sent = 0,
    int received = 0,
    bool notify = true,
  }) {
    if (_disposed || spaceId.isEmpty || (sent <= 0 && received <= 0)) {
      return;
    }
    final _MeshContentTraffic current =
        _spaceContentTraffic[spaceId] ?? const _MeshContentTraffic();
    _spaceContentTraffic[spaceId] = _MeshContentTraffic(
      sentBytes: current.sentBytes + sent,
      receivedBytes: current.receivedBytes + received,
    );
    if (notify) {
      transfers.value = _mergeContentTraffic(_nativeTransfers);
    }
  }

  void _addContentTraffic(
    String userId, {
    int sent = 0,
    int received = 0,
    bool persist = true,
  }) {
    if (_disposed || userId.isEmpty || (sent <= 0 && received <= 0)) {
      return;
    }
    final _MeshContentTraffic current =
        _contentTraffic[userId] ?? const _MeshContentTraffic();
    _contentTraffic[userId] = _MeshContentTraffic(
      sentBytes: current.sentBytes + sent,
      receivedBytes: current.receivedBytes + received,
    );
    transfers.value = _mergeContentTraffic(_nativeTransfers);
    if (persist) {
      _persistContentTraffic();
    }
  }

  bool _isCurrent(int generation) => !_disposed && generation == _generation;

  static String _syncFailureDescription(MeshSyncSummary sync) {
    final MeshSyncErrorInfo? publishError = sync.publish.error;
    if (publishError != null) {
      return 'publish: ${publishError.message}';
    }
    for (final MeshPullSummary pull in sync.pulls) {
      final MeshSyncErrorInfo? pullError = pull.error;
      if (pullError != null) {
        return 'pull ${pull.origin}: ${pullError.message}';
      }
    }
    if (sync.publish.remaining > 0) {
      return 'outbox_pending:${sync.publish.remaining}';
    }
    return 'sync_incomplete';
  }

  static String _describeError(Object error) {
    if (error is PlatformException) {
      final String? message = error.message;
      if (message == null || message.isEmpty) {
        return error.code;
      }
      return '${error.code}: $message';
    }
    return error.toString();
  }

  static void _info(String message) {
    final String line = '[FluxerMesh] $message';
    debugPrint(line);
    talker.info(line);
  }

  static void _warn(String message) {
    final String line = '[FluxerMesh] $message';
    debugPrint(line);
    talker.warning(line);
  }
}

class _MeshChatSeederPresence {
  const _MeshChatSeederPresence({
    required this.activeSeeders,
    required this.registeredSeeders,
    required this.leechers,
  });

  const _MeshChatSeederPresence.empty()
    : activeSeeders = 0,
      registeredSeeders = 0,
      leechers = 0;

  final int activeSeeders;
  final int registeredSeeders;
  final int leechers;
}

class _MeshPexCacheEntry {
  const _MeshPexCacheEntry({
    required this.entry,
    required this.peer,
    required this.expiresAt,
  });

  final MeshSwarmEntry entry;
  final MeshContentPexPeer peer;
  final DateTime expiresAt;
}

class _MeshContentTraffic {
  const _MeshContentTraffic({this.sentBytes = 0, this.receivedBytes = 0});

  final int sentBytes;
  final int receivedBytes;
}

class _MeshLiveTransfer {
  const _MeshLiveTransfer({
    this.authorUserId,
    this.receivedBytes = 0,
    this.spaceId,
  });

  final String? authorUserId;
  final int receivedBytes;
  final String? spaceId;
}
