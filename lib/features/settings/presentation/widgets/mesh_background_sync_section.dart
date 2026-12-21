import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_background_sync.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/mesh_transfer_visibility.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

class MeshBackgroundSyncSection extends ConsumerStatefulWidget {
  const MeshBackgroundSyncSection({super.key});

  @override
  ConsumerState<MeshBackgroundSyncSection> createState() =>
      _MeshBackgroundSyncSectionState();
}

class _MeshBackgroundSyncSectionState
    extends ConsumerState<MeshBackgroundSyncSection> {
  MeshBackgroundSyncState _state = MeshBackgroundSyncState.disabled;
  late final AppLifecycleListener _lifecycleListener;
  String? _userId;
  bool _loaded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => unawaited(_refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final String? userId = _userId;
    if (userId == null) {
      return;
    }
    final MeshBackgroundSyncState state = await ref
        .read(meshRuntimeProvider)
        .backgroundSyncState(userId);
    if (!mounted || userId != _userId) {
      return;
    }
    setState(() {
      _state = state;
      _loaded = true;
    });
  }

  Future<void> _setEnabled({required bool enabled}) async {
    final String? userId = _userId;
    if (userId == null || _busy) {
      return;
    }
    if (enabled) {
      final FluxerLocalizations l10n = FluxerLocalizations.of(context);
      final bool? confirmed = await FluxerConfirmModal.show(
        context,
        title: l10n.meshBackgroundSyncConsentTitle,
        description: l10n.meshBackgroundSyncConsentDescription,
        confirmLabel: l10n.meshBackgroundSyncConsentConfirm,
        onConfirm: () {},
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    setState(() => _busy = true);
    final MeshBackgroundSyncState state = await ref
        .read(meshRuntimeProvider)
        .setBackgroundSyncEnabled(userId: userId, enabled: enabled);
    if (!mounted) {
      return;
    }
    setState(() {
      _state = state;
      _loaded = true;
      _busy = false;
    });
    if (enabled && !state.optedIn) {
      final FluxerLocalizations l10n = FluxerLocalizations.of(context);
      ref
          .read(toastProvider.notifier)
          .show(FluxerToast(message: l10n.meshBackgroundSyncEnableFailed));
      return;
    }
    if (enabled && state.optedIn && !state.batteryExempt) {
      await _requestBatteryExemption();
    }
  }

  Future<void> _requestBatteryExemption() async {
    await requestMeshBackgroundSyncBatteryExemption();
    if (!mounted) {
      return;
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool showTransferIndicators = ref.watch(
      meshTransferVisibilityProvider,
    );
    final bool shareOwnTransferStats = ref.watch(
      meshOwnTransferVisibilityProvider,
    );
    final String userId = watchAccountUserId(ref);
    if (_userId != userId) {
      _userId = userId;
      _loaded = false;
      _state = MeshBackgroundSyncState.disabled;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_refresh());
        }
      });
    }
    return FluxerSettingsSection(
      sectionId: 'mesh-background-sync',
      title: l10n.meshBackgroundSyncSectionTitle,
      description: l10n.meshBackgroundSyncSectionDescription,
      children: [
        FluxerSettingsSwitchItem(
          label: l10n.meshTransferIndicatorLabel,
          description: l10n.meshTransferIndicatorDescription,
          value: showTransferIndicators,
          onChanged: (bool value) => ref
              .read(meshTransferVisibilityProvider.notifier)
              .setVisible(value),
        ),
        FluxerSettingsSwitchItem(
          label: l10n.meshShareTransferStatsLabel,
          description: l10n.meshShareTransferStatsDescription,
          value: shareOwnTransferStats,
          onChanged: (bool value) => ref
              .read(meshOwnTransferVisibilityProvider.notifier)
              .setVisible(value),
        ),
        FluxerSettingsSwitchItem(
          label: l10n.meshBackgroundSyncLabel,
          description: l10n.meshBackgroundSyncDescription,
          value: _state.optedIn,
          enabled: _loaded && !_busy,
          onChanged: (bool value) => unawaited(_setEnabled(enabled: value)),
        ),
        if (_state.optedIn)
          FluxerSettingsConfigureRow(
            title: l10n.meshBackgroundSyncBatteryTitle,
            description: _state.batteryExempt
                ? l10n.meshBackgroundSyncBatteryExemptDescription
                : l10n.meshBackgroundSyncBatteryOptimizedDescription,
            configureLabel: l10n.meshBackgroundSyncBatteryConfigure,
            onConfigure: () => unawaited(_requestBatteryExemption()),
          ),
      ],
    );
  }
}
