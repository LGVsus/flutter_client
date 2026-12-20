import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_relay_signaling.dart';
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

  static const Duration _backgroundSyncInterval = Duration(seconds: 30);

  Future<void> _queue = Future<void>.value();
  Timer? _backgroundTimer;
  int _generation = 0;
  bool _disposed = false;
  bool _nodeInitialized = false;
  String? _activeUserId;
  String? _activeNodeId;
  MeshContentService? _content;
  RelayMeshContentSignaling? _contentSignaling;
  Future<void>? _contentDisposeFuture;
  final Set<String> _knownOrigins = <String>{};

  Future<void> initializeForUser(String userId) {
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
      _knownOrigins.clear();
      _setTransfers(generation, MeshTransferStats.empty);
      unawaited(_disposeContentPlane());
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
      final MeshContentService service = MeshContentService(
        signaling: signaling,
        iceServers: MeshConfig.iceServers,
      );
      _contentSignaling = signaling;
      _content = service;
      service.start();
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

  static void _warn(String message) {
    final String line = '[FluxerMesh] $message';
    debugPrint(line);
    talker.warning(line);
  }
}
