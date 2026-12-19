import 'package:flutter/services.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

const MethodChannel _meshBackgroundSyncChannel = MethodChannel(
  'fluxer_app/mesh_background_sync',
);

class MeshBackgroundSyncState {
  const MeshBackgroundSyncState({
    required this.optedIn,
    required this.batteryExempt,
    required this.running,
  });

  factory MeshBackgroundSyncState.fromMap(Map<Object?, Object?>? map) {
    return MeshBackgroundSyncState(
      optedIn: map?['optedIn'] == true,
      batteryExempt: map?['batteryExempt'] == true,
      running: map?['running'] == true,
    );
  }

  static const MeshBackgroundSyncState disabled = MeshBackgroundSyncState(
    optedIn: false,
    batteryExempt: false,
    running: false,
  );

  final bool optedIn;
  final bool batteryExempt;
  final bool running;
}

bool _isSupported(String userId) =>
    isFluxerMeshSupported && userId.trim().isNotEmpty;

Future<MeshBackgroundSyncState> getMeshBackgroundSyncState(
  String userId,
) async {
  if (!_isSupported(userId)) {
    return MeshBackgroundSyncState.disabled;
  }
  try {
    final Map<String, Object?>? state =
        await _meshBackgroundSyncChannel.invokeMapMethod<String, Object?>(
          'getState',
          <String, Object?>{'userId': userId.trim()},
        );
    return MeshBackgroundSyncState.fromMap(state);
  } on PlatformException {
    return MeshBackgroundSyncState.disabled;
  } on MissingPluginException {
    return MeshBackgroundSyncState.disabled;
  }
}

Future<MeshBackgroundSyncState> syncMeshBackgroundSyncForUser(
  String userId,
) async {
  if (!_isSupported(userId)) {
    return MeshBackgroundSyncState.disabled;
  }
  try {
    final Map<String, Object?>? state =
        await _meshBackgroundSyncChannel.invokeMapMethod<String, Object?>(
          'syncForUser',
          <String, Object?>{'userId': userId.trim()},
        );
    return MeshBackgroundSyncState.fromMap(state);
  } on PlatformException {
    return MeshBackgroundSyncState.disabled;
  } on MissingPluginException {
    return MeshBackgroundSyncState.disabled;
  }
}

Future<MeshBackgroundSyncState> setMeshBackgroundSyncEnabled({
  required String userId,
  required bool enabled,
}) async {
  if (!_isSupported(userId)) {
    return MeshBackgroundSyncState.disabled;
  }
  try {
    final Map<String, Object?>? state =
        await _meshBackgroundSyncChannel.invokeMapMethod<String, Object?>(
          'setEnabled',
          <String, Object?>{
            'userId': userId.trim(),
            'enabled': enabled,
          },
        );
    return MeshBackgroundSyncState.fromMap(state);
  } on PlatformException {
    return MeshBackgroundSyncState.disabled;
  } on MissingPluginException {
    return MeshBackgroundSyncState.disabled;
  }
}

Future<void> stopMeshBackgroundSync() async {
  if (!isFluxerMeshSupported) {
    return;
  }
  try {
    await _meshBackgroundSyncChannel.invokeMethod<void>('stop');
  } on PlatformException {
    return;
  } on MissingPluginException {
    return;
  }
}

Future<bool> requestMeshBackgroundSyncBatteryExemption() async {
  if (!isFluxerMeshSupported) {
    return false;
  }
  try {
    final bool? launched = await _meshBackgroundSyncChannel
        .invokeMethod<bool>('requestBatteryExemption');
    return launched ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
