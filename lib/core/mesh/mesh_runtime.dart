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

class MeshRuntime {
  Future<void> _queue = Future<void>.value();
  int _generation = 0;
  bool _disposed = false;

  Future<void> initializeForUser(String userId) {
    final String normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty || _disposed) {
      return Future<void>.value();
    }
    final int generation = ++_generation;
    return _enqueue(() => _initialize(normalizedUserId, generation));
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _generation++;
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
      return;
    }
    if (!MeshConfig.isConfigured) {
      debugPrint(
        '[FluxerMesh] Disabled: MESH_RELAY_URL is not configured',
      );
      return;
    }
    final String relayUrl = MeshConfig.relayUrl;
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
        final MeshNodeStatus status = await getMeshNodeStatus();
        if (!_isCurrent(generation)) {
          return;
        }
        debugPrint(
          '[FluxerMesh] Store groups=${status.groupCount} '
          'events=${status.eventCount} outbox=${status.outboxSize} '
          'inbox=${status.inboxSize}',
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
    } on Object catch (error) {
      if (!_isCurrent(generation)) {
        return;
      }
      _warn('Initialization failed: ${_describeError(error)}');
    }
  }

  bool _isCurrent(int generation) => !_disposed && generation == _generation;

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
