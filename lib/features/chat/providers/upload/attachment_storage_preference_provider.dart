import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';

final NotifierProvider<AttachmentStoragePreference, bool>
attachmentStoragePreferenceProvider =
    NotifierProvider<AttachmentStoragePreference, bool>(
      AttachmentStoragePreference.new,
    );

class AttachmentStoragePreference extends Notifier<bool> {
  @override
  bool build() {
    return ref
        .watch(localSettingsStoreProvider)
        .read(LocalSettingKeys.attachmentPrivateStorage);
  }

  void setPrivateStorage({required bool value}) {
    state = value;
    final LocalSettingsStore store = ref.read(localSettingsStoreProvider);
    store.write(LocalSettingKeys.attachmentPrivateStorage, value);
  }
}
