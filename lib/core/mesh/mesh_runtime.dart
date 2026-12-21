import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_relay_signaling.dart';
import 'package:fluxer_app/core/mesh/chat/mesh_chat_attachment_store.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_service.dart';
import 'package:fluxer_app/core/mesh/mesh_background_sync.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

final Provider<MeshRuntime> meshRuntimeProvider = Provider<MeshRuntime>((
  Ref ref,
) {
  final MeshRuntime runtime = MeshRuntime();
  ref.onDispose(runtime.dispose);
  return runtime;
});

enum MeshSyncPhase { disabled, syncing, synced, outOfSync }

class MeshChatDownloadResult {
  const MeshChatDownloadResult({required this.outcome, this.bytes});

  final MeshContentDownloadOutcome outcome;
  final Uint8List? bytes;
}

@immutable
class MeshChatAttachmentState {
  const MeshChatAttachmentState({
    this.downloaded = false,
    this.seeding = false,
    this.remoteSeeders = 0,
  });

  final bool downloaded;
  final bool seeding;
  final int remoteSeeders;

  int get totalSeeders => remoteSeeders + (seeding ? 1 : 0);
}

@immutable
class MeshRuntimeStatus {
  const MeshRuntimeStatus({
    this.phase = MeshSyncPhase.disabled,
    this.nodeId,
    this.outboxCount = 0,
    this.inboxCount = 0,
    this.groupCount = 0,
    this.eventCount = 0,
    this.lastError,
  });

  final MeshSyncPhase phase;
  final String? nodeId;
  final int outboxCount;
  final int inboxCount;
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

  static const Duration _backgroundSyncInterval = Duration(seconds: 30);

  Future<void> _queue = Future<void>.value();
  Timer? _backgroundTimer;
  Timer? _seederRefreshTimer;
  int _generation = 0;
  bool _disposed = false;
  bool _nodeInitialized = false;
  String? _activeUserId;
  String? _activeNodeId;
  bool _shareOwnTraffic = true;
  MeshContentService? _content;
  MeshChatAttachmentStore? _chatStore;
  RelayMeshContentSignaling? _contentSignaling;
  Future<void>? _contentDisposeFuture;
  final Set<String> _knownOrigins = <String>{};

  Future<void> initializeForUser(String userId, {bool? shareOwnTraffic}) {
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
    if (userChanged) {
      _nodeInitialized = false;
      _activeNodeId = null;
      _cancelBackgroundTimer();
      _seederRefreshTimer?.cancel();
      _seederRefreshTimer = null;
      _knownOrigins.clear();
      _setTransfers(generation, MeshTransferStats.empty);
      unawaited(_disposeContentPlane());
      _chatStore = null;
    }
    if (!isFluxerMeshSupported || !MeshConfig.isConfigured) {
      if (isFluxerMeshSupported) {
        unawaited(stopMeshBackgroundSync());
      }
      _setStatus(generation, const MeshRuntimeStatus());
      _setTransfers(generation, MeshTransferStats.empty);
      return Future<void>.value();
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

  Future<void> setTrafficSharingEnabled(bool visible) {
    _shareOwnTraffic = visible;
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

  Future<MeshChatAttachmentDescriptor?> seedChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
    required String filename,
    required String contentType,
    required Uint8List bytes,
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
    );
    _notifyChatAttachmentStateChanged();
    bool announced = false;
    if (_meshActive) {
      try {
        await announceMeshSeeder(
          contentKey: ref.contentKey,
          descriptor: descriptor.encode(),
        );
        announced = true;
      } on Object catch (error) {
        _warn('Seeder announce failed: ${_describeError(error)}');
      }
    }
    _info(
      'Chat seed ready key=${ref.contentKey} attachment=${ref.attachmentId} '
      'size=${descriptor.size} announced=$announced',
    );
    return descriptor;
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
        await withdrawMeshSeeder(contentKey: ref.contentKey);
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
    final int remoteSeeders = _meshActive
        ? await countChatAttachmentSeeders(
            channelId: channelId,
            messageId: messageId,
            attachmentId: attachmentId,
          )
        : 0;
    return MeshChatAttachmentState(
      downloaded: downloaded,
      seeding: seeding,
      remoteSeeders: remoteSeeders,
    );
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
      final List<MeshSeederEntry> entries = await queryMeshSeeders(
        contentKey: ref.contentKey,
      );
      for (final MeshSeederEntry entry in entries) {
        try {
          await store.rememberDescriptor(
            MeshChatAttachmentDescriptor.decode(entry.descriptor),
          );
        } on Object {
          // Ignore malformed descriptors from other nodes.
        }
      }
      final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
      final int remoteCount = entries
          .where((MeshSeederEntry entry) => entry.nodeId != selfNodeId)
          .length;
      _info(
        'Chat seeders key=${ref.contentKey} total=${entries.length} '
        'remote=$remoteCount',
      );
      return remoteCount;
    } on Object catch (error) {
      _warn('Seeder query failed: ${_describeError(error)}');
      return 0;
    }
  }

  Future<MeshChatDownloadResult> downloadChatAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
    void Function(int received, int total)? onProgress,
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
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.unavailable,
      );
    }
    final MeshContentService? service = _content;
    if (service == null) {
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.unavailable,
      );
    }
    try {
      final List<MeshSeederEntry> entries = await queryMeshSeeders(
        contentKey: ref.contentKey,
      );
      final String? selfNodeId = _activeNodeId ?? status.value.nodeId;
      final List<String> candidates = <String>[];
      for (final MeshSeederEntry entry in entries) {
        if (entry.nodeId == selfNodeId || entry.nodeId.isEmpty) {
          continue;
        }
        try {
          await store.rememberDescriptor(
            MeshChatAttachmentDescriptor.decode(entry.descriptor),
          );
          if (!candidates.contains(entry.nodeId)) {
            candidates.add(entry.nodeId);
          }
        } on Object {
          // Ignore malformed descriptors from other nodes.
        }
      }
      if (candidates.isEmpty) {
        _info(
          'Chat download no seeders key=${ref.contentKey} '
          'entries=${entries.length}',
        );
        return const MeshChatDownloadResult(
          outcome: MeshContentDownloadOutcome.noSeeders,
        );
      }
      _info(
        'Chat download key=${ref.contentKey} candidates=${candidates.length}',
      );
      final MeshContentDownloadOutcome outcome = await service.download(
        messageEventId: ref.meshMessageEventId,
        attachmentId: ref.meshAttachmentId,
        candidates: candidates,
        onProgress: onProgress,
      );
      if (outcome == MeshContentDownloadOutcome.complete) {
        final Uint8List? data = await store.readCompleteData(ref);
        if (data != null) {
          try {
            await store.setSeedingForRef(ref, true);
          } on Object catch (error) {
            _warn('Seeder mark failed: ${_describeError(error)}');
          }
          try {
            final MeshChatAttachmentDescriptor? descriptor = await store
                .currentDescriptor(ref);
            if (descriptor != null) {
              await announceMeshSeeder(
                contentKey: ref.contentKey,
                descriptor: descriptor.encode(),
              );
            }
          } on Object catch (error) {
            _warn('Seeder announce failed: ${_describeError(error)}');
          }
        }
        _notifyChatAttachmentStateChanged();
        _info(
          'Chat download complete key=${ref.contentKey} '
          'bytes=${data?.length ?? 0}',
        );
        return MeshChatDownloadResult(outcome: outcome, bytes: data);
      }
      _info(
        'Chat download ended key=${ref.contentKey} outcome=${outcome.name}',
      );
      return MeshChatDownloadResult(outcome: outcome);
    } on Object catch (error) {
      _warn('Chat attachment download failed: ${_describeError(error)}');
      return const MeshChatDownloadResult(
        outcome: MeshContentDownloadOutcome.interrupted,
      );
    }
  }

  Future<void> _announceChatDescriptor(
    MeshChatAttachmentRef ref,
    MeshChatAttachmentStore store,
  ) async {
    if (!_meshActive) {
      return;
    }
    try {
      final MeshChatAttachmentDescriptor? descriptor = await store
          .currentDescriptor(ref);
      if (descriptor == null) {
        return;
      }
      await announceMeshSeeder(
        contentKey: ref.contentKey,
        descriptor: descriptor.encode(),
      );
    } on Object catch (error) {
      _warn('Seeder announce failed: ${_describeError(error)}');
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
        try {
          await announceMeshSeeder(
            contentKey: key,
            descriptor: descriptor.encode(),
          );
        } on Object catch (error) {
          _warn('Seeder refresh failed: ${_describeError(error)}');
        }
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

  Future<MeshBackgroundSyncState> setBackgroundSyncEnabled({
    required String userId,
    required bool enabled,
  }) async {
    final String normalizedUserId = userId.trim();
    if (!isFluxerMeshSupported || normalizedUserId.isEmpty) {
      return MeshBackgroundSyncState.disabled;
    }
    final MeshBackgroundSyncState next = await setMeshBackgroundSyncEnabled(
      userId: normalizedUserId,
      enabled: enabled,
    );
    if (_disposed || _activeUserId != normalizedUserId) {
      return next;
    }
    if (enabled && next.optedIn) {
      _scheduleBackgroundSync(normalizedUserId, _generation);
      unawaited(retrySync());
    } else if (!enabled) {
      _cancelBackgroundTimer();
    }
    return next;
  }

  Future<void> deactivateBackgroundSync() async {
    _cancelBackgroundTimer();
    await stopMeshBackgroundSync();
  }

  void _notifyChatAttachmentStateChanged() {
    if (!_disposed) {
      chatAttachmentStateRevision.value++;
    }
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _generation++;
    _cancelBackgroundTimer();
    unawaited(_disposeContentPlane());
    status.dispose();
    transfers.dispose();
    chatAttachmentStateRevision.dispose();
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
          (latestStatus?.inboxSize ?? 0) > 0;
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
      debugPrint('[FluxerMesh] Initialized node=${identity.nodeId}');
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
          (latestStatus?.inboxSize ?? 0) > 0;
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
      _chatStore = chatStore;
      final MeshContentService service = MeshContentService(
        signaling: signaling,
        iceServers: MeshConfig.iceServers,
        store: chatStore == null
            ? const NativeMeshContentStore()
            : MeshChatCompositeContentStore(
                chat: chatStore,
                native: const NativeMeshContentStore(),
              ),
      );
      _contentSignaling = signaling;
      _content = service;
      service.start();
      _seederRefreshTimer?.cancel();
      _seederRefreshTimer = Timer.periodic(
        const Duration(minutes: 2),
        (_) => unawaited(_refreshChatSeederAnnouncements()),
      );
      unawaited(_refreshChatSeederAnnouncements());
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
    _content = null;
    _contentSignaling = null;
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
    try {
      final MeshTransferStats next = await getMeshTransferStats();
      if (_disposed) {
        return;
      }
      transfers.value = next;
    } on Object catch (error) {
      _warn('Transfer stats failed: ${_describeError(error)}');
    }
  }

  void _setTransfers(int generation, MeshTransferStats next) {
    if (!_isCurrent(generation)) {
      return;
    }
    transfers.value = next;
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
