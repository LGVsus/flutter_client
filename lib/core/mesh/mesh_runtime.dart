import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<void> _queue = Future<void>.value();
  int _generation = 0;
  bool _disposed = false;
  String? _activeUserId;

  Future<void> initializeForUser(String userId) {
    final String normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty || _disposed) {
      return Future<void>.value();
    }
    final bool userChanged = _activeUserId != normalizedUserId;
    _activeUserId = normalizedUserId;
    final int generation = ++_generation;
    if (userChanged) {
      _setTransfers(generation, MeshTransferStats.empty);
    }
    if (!isFluxerMeshSupported || !MeshConfig.isConfigured) {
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
    return _enqueue(() => _initialize(normalizedUserId, generation));
  }

  Future<void> retrySync() {
    final String? userId = _activeUserId;
    if (userId == null || _disposed) {
      return Future<void>.value();
    }
    return initializeForUser(userId);
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _generation++;
    status.dispose();
    transfers.dispose();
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
      debugPrint(
        '[FluxerMesh] Disabled: MESH_RELAY_URL is not configured',
      );
      _setStatus(generation, const MeshRuntimeStatus());
      return;
    }
    final String relayUrl = MeshConfig.relayUrl;
    MeshNodeStatus? latestStatus;
    debugPrint('[FluxerMesh] Initializing user=$userId relay=$relayUrl');
    try {
      final MeshNodeIdentity identity = await initializeMeshNode(
        userId: userId,
        relayUrl: relayUrl,
      );
      if (!_isCurrent(generation)) {
        return;
      }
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
      final MeshSyncSummary sync = await syncMeshNode();
      if (!_isCurrent(generation)) {
        return;
      }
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
