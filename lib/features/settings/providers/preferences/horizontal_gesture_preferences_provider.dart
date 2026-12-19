import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/shared/gestures/horizontal_swipe_angle.dart';

@immutable
class HorizontalGesturePreferencesState {
  const HorizontalGesturePreferencesState({required this.angleDegrees});

  final int angleDegrees;

  @override
  bool operator ==(Object other) =>
      other is HorizontalGesturePreferencesState &&
      other.angleDegrees == angleDegrees;

  @override
  int get hashCode => angleDegrees.hashCode;
}

final NotifierProvider<
  HorizontalGesturePreferences,
  HorizontalGesturePreferencesState
>
horizontalGesturePreferencesProvider =
    NotifierProvider<
      HorizontalGesturePreferences,
      HorizontalGesturePreferencesState
    >(
      HorizontalGesturePreferences.new,
    );

class HorizontalGesturePreferences
    extends Notifier<HorizontalGesturePreferencesState> {
  @override
  HorizontalGesturePreferencesState build() {
    final LocalSettingsStore store = ref.watch(localSettingsStoreProvider);
    return HorizontalGesturePreferencesState(
      angleDegrees: clampHorizontalSwipeAngleDegrees(
        store.read(LocalSettingKeys.horizontalSwipeAngleDegrees),
      ),
    );
  }

  void setAngleDegrees(int value) {
    final int clamped = clampHorizontalSwipeAngleDegrees(value);
    state = HorizontalGesturePreferencesState(angleDegrees: clamped);
    ref
        .read(localSettingsStoreProvider)
        .write(LocalSettingKeys.horizontalSwipeAngleDegrees, clamped);
  }
}
