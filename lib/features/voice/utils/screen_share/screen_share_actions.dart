import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_confirm_sheet.dart';
import 'package:fluxer_app/features/voice/domain/screen_share_picker.dart';
import 'package:fluxer_app/features/voice/domain/screen_share_source.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/screen_share_picker/picker_modal.dart';
import 'package:fluxer_app/features/voice/providers/active_screen_share_source_provider.dart';
import 'package:fluxer_app/features/voice/providers/active_self_voice_state_provider.dart';
import 'package:fluxer_app/features/voice/providers/p2p_mode_provider.dart';
import 'package:fluxer_app/features/voice/providers/session_provider.dart';
import 'package:fluxer_app/features/voice/utils/e2ee/p2p_mode.dart';
import 'package:fluxer_app/features/voice/utils/screen_share/screen_share_capability.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

const Duration _kStandardCallSwitchTimeout = Duration(seconds: 20);

bool _switchingToStandardForScreenShare = false;

Future<void> startOrStopScreenShare(BuildContext context, WidgetRef ref) async {
  if (!_isSelfStreaming(ref) && usesScreenShareSourcePicker) {
    return showVoiceScreenSharePicker(context);
  }
  if (!_isSelfStreaming(ref) && _shouldSwitchToStandardForScreenShare(ref)) {
    return _switchToStandardForScreenShare(context);
  }
  return _toggleSelfStream(context, ref);
}

bool _shouldSwitchToStandardForScreenShare(WidgetRef ref) {
  if (!Platform.isIOS) {
    return false;
  }
  return ref.read(activeVoiceChannelModeProvider) == VoiceChannelMode.p2p;
}

Future<void> _switchToStandardForScreenShare(BuildContext context) async {
  if (_switchingToStandardForScreenShare) {
    return;
  }
  _switchingToStandardForScreenShare = true;
  try {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool? confirmed = await showFluxerSettingsConfirmSheet(
      context,
      title: l10n.voiceP2pSwitchToStandard,
      description:
          '${l10n.voiceP2pScreenShareUnavailable}\n\n'
          '${l10n.voiceP2pSwitchToStandardDescription}',
      confirmLabel: l10n.voiceP2pSwitchToStandard,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    container.read(voiceSessionProvider.notifier).switchToStandardCall();
    final bool converted = await _waitForStandardCall(container);
    if (!converted || !context.mounted) {
      return;
    }
    await container
        .read(voiceSessionProvider.notifier)
        .toggleSelfStream(
          screenShareNotificationText:
              l10n.voiceScreenShareNotificationText,
        );
  } finally {
    _switchingToStandardForScreenShare = false;
  }
}

Future<bool> _waitForStandardCall(ProviderContainer container) async {
  final DateTime deadline = DateTime.now().add(_kStandardCallSwitchTimeout);
  while (DateTime.now().isBefore(deadline)) {
    final session = container.read(voiceSessionProvider);
    if (session.isConnected &&
        session.mesh == null &&
        session.liveKitRoom != null) {
      return true;
    }
    if (!session.isInVoice && !session.isConnecting) {
      return false;
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  return false;
}

Future<void> stopScreenShare(BuildContext context, WidgetRef ref) async {
  if (_isSelfStreaming(ref)) {
    await _toggleSelfStream(context, ref);
  }
}

Future<void> changeScreenShareSource(BuildContext context, WidgetRef ref) {
  final ScreenShareSource? active = ref.read(activeScreenShareSourceProvider);
  return showVoiceScreenSharePicker(
    context,
    mode: ScreenSharePickerMode.change,
    initialTab: active == null
        ? ScreenSharePickerTab.entireScreen
        : ScreenSharePickerTab.forKind(active.kind),
  );
}

bool _isSelfStreaming(WidgetRef ref) =>
    ref.read(activeSelfVoiceStateProvider)?.selfStream ?? false;

Future<void> _toggleSelfStream(BuildContext context, WidgetRef ref) {
  return ref
      .read(voiceSessionProvider.notifier)
      .toggleSelfStream(
        screenShareNotificationText: FluxerLocalizations.of(
          context,
        ).voiceScreenShareNotificationText,
      );
}
