import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';

class MeshTransferVisibility extends Notifier<bool> {
  @override
  bool build() {
    return ref
        .watch(localSettingsStoreProvider)
        .read(LocalSettingKeys.meshTransferIndicatorsVisible);
  }

  void setVisible(bool value) {
    ref
        .read(localSettingsStoreProvider)
        .write(LocalSettingKeys.meshTransferIndicatorsVisible, value);
    state = value;
  }
}

final NotifierProvider<MeshTransferVisibility, bool>
meshTransferVisibilityProvider = NotifierProvider<MeshTransferVisibility, bool>(
  MeshTransferVisibility.new,
);

class MeshOwnTransferVisibility extends Notifier<bool> {
  @override
  bool build() {
    return ref
        .watch(localSettingsStoreProvider)
        .read(LocalSettingKeys.meshOwnTransferStatsVisible);
  }

  void setVisible(bool value) {
    ref
        .read(localSettingsStoreProvider)
        .write(LocalSettingKeys.meshOwnTransferStatsVisible, value);
    state = value;
    unawaited(ref.read(meshRuntimeProvider).setTrafficSharingEnabled(value));
  }
}

final NotifierProvider<MeshOwnTransferVisibility, bool>
meshOwnTransferVisibilityProvider =
    NotifierProvider<MeshOwnTransferVisibility, bool>(
      MeshOwnTransferVisibility.new,
    );
