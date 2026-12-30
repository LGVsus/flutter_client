import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_state.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_store.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_recipients.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart'
    show MeshInboxTargetStatus, isFluxerMeshSupported;

final NotifierProvider<MeshSyncController, MeshSyncRegistryState>
meshSyncControllerProvider =
    NotifierProvider<MeshSyncController, MeshSyncRegistryState>(
      MeshSyncController.new,
    );

class MeshSyncController extends Notifier<MeshSyncRegistryState> {
  static const Duration _pollInterval = Duration(seconds: 2);

  MeshRuntime get _runtime => ref.read(meshRuntimeProvider);

  MeshSyncStore get _store => ref.read(meshSyncStoreProvider);

  int _generation = 0;
  Timer? _pollTimer;
  bool _polling = false;
  bool _pollRequested = false;

  @override
  MeshSyncRegistryState build() {
    final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
    ref.watch(meshSyncStoreProvider);
    final int generation = ++_generation;
    runtime.status.addListener(_onRuntimeStatusChanged);
    ref.onDispose(() {
      runtime.status.removeListener(_onRuntimeStatusChanged);
      _pollTimer?.cancel();
      _pollTimer = null;
      _pollRequested = false;
    });
    unawaited(_restore(generation));
    return const MeshSyncRegistryState();
  }

  bool get _meshEnabled => isFluxerMeshSupported && MeshConfig.isConfigured;

  MeshSpaceSyncState? stateForScope(MeshSyncScope scope) =>
      state.spaces[scope.key];

  Future<void> _restore(int generation) async {
    final MeshSyncStore store = _store;
    final MeshSyncRegistryState stored = await store.load();
    if (!ref.mounted || generation != _generation) {
      return;
    }
    final Map<String, MeshSpaceSyncState> spaces = <String, MeshSpaceSyncState>{
      ...stored.spaces,
      ...state.spaces,
    };
    final Map<String, List<MeshMissingMessage>> missing =
        <String, List<MeshMissingMessage>>{
          ...stored.missingByChannel,
          ...state.missingByChannel,
        };
    state = MeshSyncRegistryState(
      spaces: Map<String, MeshSpaceSyncState>.unmodifiable(spaces),
      missingByChannel: Map<String, List<MeshMissingMessage>>.unmodifiable(
        missing,
      ),
    );
    _syncPolling();
    if (spaces.isNotEmpty || missing.isNotEmpty) {
      unawaited(_persist());
    }
  }

  void markDesynced(MeshSyncScope scope, {String? channelId}) {
    if (!_meshEnabled) {
      return;
    }
    final MeshSpaceSyncState? existing = state.spaces[scope.key];
    if (existing?.isJoining ?? false) {
      return;
    }
    _setSpace(
      scope,
      status: MeshSyncStatus.desynced,
      reason: MeshSyncReason.desync,
      channelId: channelId ?? existing?.channelId,
      progress: 0,
    );
  }

  Future<void> requestSync(
    MeshSyncScope scope, {
    required String channelId,
  }) async {
    if (!_meshEnabled || channelId.isEmpty) {
      return;
    }
    _setSpace(
      scope,
      status: MeshSyncStatus.syncing,
      reason: MeshSyncReason.desync,
      channelId: channelId,
      progress: 0.2,
    );
    unawaited(_runtime.retrySync());
    await _evaluateScope(scope);
  }

  void beginJoin(MeshSyncScope scope, {required String channelId}) {
    if (!_meshEnabled || channelId.isEmpty) {
      return;
    }
    final MeshSpaceSyncState? existing = state.spaces[scope.key];
    if (existing?.isJoining ?? false) {
      return;
    }
    _setSpace(
      scope,
      status: MeshSyncStatus.joining,
      reason: MeshSyncReason.join,
      channelId: channelId,
      progress: 0.1,
    );
    unawaited(_evaluateScope(scope));
  }

  void dismiss(MeshSyncScope scope) {
    if (!state.spaces.containsKey(scope.key)) {
      return;
    }
    _removeSpace(scope);
  }

  void recordMissingMessage(MeshMissingMessage message) {
    if (!_meshEnabled || message.channelId.isEmpty || message.id.isEmpty) {
      return;
    }
    final List<MeshMissingMessage> existing = state.missingForChannel(
      message.channelId,
    );
    if (existing.any((MeshMissingMessage item) => item.id == message.id)) {
      return;
    }
    _replaceMissing(message.channelId, <MeshMissingMessage>[
      ...existing,
      message,
    ]);
  }

  void removeMissingMessage({
    required String channelId,
    required String messageId,
  }) {
    final List<MeshMissingMessage> existing = state.missingForChannel(
      channelId,
    );
    if (!existing.any((MeshMissingMessage item) => item.id == messageId)) {
      return;
    }
    _replaceMissing(
      channelId,
      existing
          .where((MeshMissingMessage item) => item.id != messageId)
          .toList(growable: false),
    );
  }

  void replaceMissingMessages(
    String channelId,
    List<MeshMissingMessage> messages,
  ) {
    if (channelId.isEmpty) {
      return;
    }
    final List<MeshMissingMessage> filtered = messages
        .where(
          (MeshMissingMessage item) =>
              item.id.isNotEmpty && item.channelId == channelId,
        )
        .toList(growable: false);
    _replaceMissing(channelId, filtered);
  }

  void _replaceMissing(String channelId, List<MeshMissingMessage> messages) {
    final Map<String, List<MeshMissingMessage>> next =
        Map<String, List<MeshMissingMessage>>.of(state.missingByChannel);
    if (messages.isEmpty) {
      next.remove(channelId);
    } else {
      final List<MeshMissingMessage> sorted = <MeshMissingMessage>[...messages]
        ..sort(compareMeshMissingMessages);
      next[channelId] = List<MeshMissingMessage>.unmodifiable(sorted);
    }
    state = state.copyWith(
      missingByChannel: Map<String, List<MeshMissingMessage>>.unmodifiable(
        next,
      ),
    );
    unawaited(_persist());
  }

  void _setSpace(
    MeshSyncScope scope, {
    required MeshSyncStatus status,
    required MeshSyncReason reason,
    String? channelId,
    required double progress,
  }) {
    final MeshSpaceSyncState? existing = state.spaces[scope.key];
    final String? resolvedChannelId = channelId ?? existing?.channelId;
    if (status == MeshSyncStatus.synced) {
      _removeSpace(scope);
      return;
    }
    final MeshSpaceSyncState next = MeshSpaceSyncState(
      scope: scope,
      status: status,
      reason: reason,
      channelId: resolvedChannelId,
      progress: progress.clamp(0, 1),
      updatedAt: DateTime.now().toUtc(),
    );
    state = state.copyWith(
      spaces: Map<String, MeshSpaceSyncState>.unmodifiable(
        <String, MeshSpaceSyncState>{...state.spaces, scope.key: next},
      ),
    );
    _syncPolling();
    unawaited(_persist());
  }

  void _removeSpace(MeshSyncScope scope) {
    if (!state.spaces.containsKey(scope.key)) {
      return;
    }
    final Map<String, MeshSpaceSyncState> next =
        Map<String, MeshSpaceSyncState>.of(state.spaces)..remove(scope.key);
    state = state.copyWith(
      spaces: Map<String, MeshSpaceSyncState>.unmodifiable(next),
    );
    _syncPolling();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      await _store.save(state);
    } on Object {}
  }

  void _onRuntimeStatusChanged() {
    if (!ref.mounted) {
      return;
    }
    if (_runtime.status.value.phase == MeshSyncPhase.synced) {
      unawaited(_pollPending());
    } else {
      _syncPolling();
    }
  }

  void _syncPolling() {
    final bool hasPending = state.spaces.values.any(
      (MeshSpaceSyncState item) =>
          item.isPending && (item.channelId?.isNotEmpty ?? false),
    );
    if (!hasPending || !_meshEnabled) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }
    _pollTimer ??= Timer.periodic(_pollInterval, (Timer timer) {
      unawaited(_pollPending());
    });
  }

  Future<void> _pollPending() async {
    if (!_meshEnabled || !ref.mounted) {
      return;
    }
    if (_polling) {
      _pollRequested = true;
      return;
    }
    _polling = true;
    final int generation = _generation;
    try {
      do {
        _pollRequested = false;
        final List<MeshSyncScope> scopes = state.spaces.values
            .where(
              (MeshSpaceSyncState item) =>
                  item.isPending && (item.channelId?.isNotEmpty ?? false),
            )
            .map((MeshSpaceSyncState item) => item.scope)
            .toList(growable: false);
        for (final MeshSyncScope scope in scopes) {
          if (!ref.mounted || generation != _generation) {
            return;
          }
          await _evaluateScope(scope);
        }
      } while (_pollRequested &&
          _meshEnabled &&
          ref.mounted &&
          generation == _generation);
    } finally {
      _polling = false;
      if (ref.mounted) {
        _syncPolling();
      }
    }
  }

  Future<void> _evaluateScope(MeshSyncScope scope) async {
    if (!_meshEnabled || !ref.mounted) {
      return;
    }
    final int generation = _generation;
    final MeshSpaceSyncState? current = state.spaces[scope.key];
    final String? channelId = current?.channelId;
    if (current == null || !current.isPending || channelId == null) {
      _syncPolling();
      return;
    }
    final bool hasPeer = await _hasOnlineMeshPeer(channelId);
    if (!ref.mounted || generation != _generation) {
      return;
    }
    final MeshSpaceSyncState? latest = state.spaces[scope.key];
    if (latest == null ||
        !latest.isPending ||
        latest.reason != current.reason) {
      return;
    }
    if (!hasPeer) {
      _setSpace(
        scope,
        status: MeshSyncStatus.waitingForSeeders,
        reason: latest.reason,
        channelId: channelId,
        progress: math.max(latest.progress, 0.35),
      );
      return;
    }
    if (_runtime.status.value.phase == MeshSyncPhase.synced) {
      _setSpace(
        scope,
        status: MeshSyncStatus.synced,
        reason: latest.reason,
        channelId: channelId,
        progress: 1,
      );
      return;
    }
    _setSpace(
      scope,
      status: MeshSyncStatus.syncing,
      reason: latest.reason,
      channelId: channelId,
      progress: math.max(latest.progress, 0.7),
    );
  }

  Future<bool> _hasOnlineMeshPeer(String channelId) async {
    final String? currentUserId = accountUserIdOrNull(ref);
    if (currentUserId == null || currentUserId.isEmpty) {
      return false;
    }
    List<String> recipients;
    try {
      recipients = await resolveMeshRecipientUserIds(
        ref.read(fluxerDatabaseProvider),
        channelId: channelId,
        currentUserId: currentUserId,
      );
    } on Object {
      return false;
    }
    if (recipients.isEmpty || !ref.mounted) {
      return false;
    }
    try {
      final MeshInboxTargetStatus status = await _runtime.inboxTargetStatus(
        channelId: channelId,
        recipientUserIds: recipients,
      );
      return status.onlineTarget;
    } on Object {
      return false;
    }
  }
}
