import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_state.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kMeshSyncRegistryKey = 'mesh_sync_registry_v1';

class MeshSyncStore {
  const MeshSyncStore({String? userId, SharedPreferencesAsync? preferences})
    : _userId = userId,
      _preferences = preferences;

  final String? _userId;
  final SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _prefs => _preferences ?? SharedPreferencesAsync();

  String get _key {
    final String userId = _userId ?? '';
    return userId.isEmpty
        ? _kMeshSyncRegistryKey
        : '${_kMeshSyncRegistryKey}_$userId';
  }

  Future<MeshSyncRegistryState> load() async {
    try {
      final String? raw = await _prefs.getString(_key);
      if (raw == null || raw.isEmpty) {
        return const MeshSyncRegistryState();
      }
      return MeshSyncRegistryState.fromJson(jsonDecode(raw));
    } on Object {
      return const MeshSyncRegistryState();
    }
  }

  Future<void> save(MeshSyncRegistryState state) async {
    try {
      await _prefs.setString(_key, jsonEncode(state.toJson()));
    } on Object {}
  }
}

final Provider<MeshSyncStore> meshSyncStoreProvider = Provider<MeshSyncStore>(
  (Ref ref) => MeshSyncStore(userId: accountUserIdOrNull(ref, watch: true)),
);
