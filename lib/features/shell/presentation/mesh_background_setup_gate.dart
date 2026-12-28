import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_background_sync.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/providers/app/startup_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart' show isFluxerMeshSupported;

class MeshBackgroundSetupGate extends ConsumerStatefulWidget {
  const MeshBackgroundSetupGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MeshBackgroundSetupGate> createState() =>
      _MeshBackgroundSetupGateState();
}

class _MeshBackgroundSetupGateState
    extends ConsumerState<MeshBackgroundSetupGate> {
  MeshBackgroundSyncState _state = MeshBackgroundSyncState.disabled;
  late final AppLifecycleListener _lifecycleListener;
  String? _userId;
  bool _loaded = false;
  bool _refreshing = false;
  bool _refreshScheduled = false;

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

  void _scheduleRefresh() {
    if (_refreshScheduled) {
      return;
    }
    _refreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshScheduled = false;
      if (mounted) {
        unawaited(_refresh());
      }
    });
  }

  Future<void> _refresh() async {
    final String? userId = _userId;
    if (userId == null || !mounted) {
      return;
    }
    setState(() => _refreshing = true);
    final MeshBackgroundSyncState state = await ref
        .read(meshRuntimeProvider)
        .backgroundSyncState(userId);
    if (!mounted || userId != _userId) {
      return;
    }
    setState(() {
      _state = state;
      _loaded = true;
      _refreshing = false;
    });
  }

  Future<void> _openBackgroundSettings() async {
    await openMeshBackgroundSyncSettings();
    if (mounted) {
      unawaited(_refresh());
    }
  }

  Future<void> _openBatterySettings() async {
    await requestMeshBackgroundSyncBatteryExemption();
    if (mounted) {
      unawaited(_refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = ref.watch(currentUserIdProvider)?.trim();
    final bool eligible =
        isFluxerNativeAndroid &&
        isFluxerMeshSupported &&
        MeshConfig.isConfigured &&
        ref.watch(authStateProvider) &&
        ref.watch(appStartupProvider).hasValue &&
        userId != null &&
        userId.isNotEmpty;
    if (!eligible) {
      _userId = null;
      _loaded = false;
      _refreshing = false;
      _state = MeshBackgroundSyncState.disabled;
      return widget.child;
    }
    if (_userId != userId) {
      _userId = userId;
      _loaded = false;
      _refreshing = false;
      _state = MeshBackgroundSyncState.disabled;
      _scheduleRefresh();
    }
    final bool needsSetup =
        _loaded && (!_state.backgroundAllowed || !_state.batteryExempt);
    if (!needsSetup) {
      return widget.child;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(child: IgnorePointer(child: widget.child)),
        Positioned.fill(child: _buildSetupScreen(context)),
      ],
    );
  }

  Widget _buildSetupScreen(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final layout = context.layout;
    final colors = context.colors;
    final textStyles = context.textStyles;
    return Material(
      color: colors.backgroundPrimary,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: layout.s6,
              vertical: layout.s6,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: PhosphorIcon(
                      PhosphorIconsBold.gear,
                      size: 40,
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: layout.s4),
                  Text(
                    l10n.meshBackgroundSetupTitle,
                    style: textStyles.heading,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: layout.s3),
                  Text(
                    l10n.meshBackgroundSetupDescription,
                    style: textStyles.bodyMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: layout.s6),
                  _buildStep(
                    title: l10n.meshBackgroundSetupBackgroundTitle,
                    description: l10n.meshBackgroundSetupBackgroundDescription,
                    complete: _state.backgroundAllowed,
                    configuredLabel: l10n.meshBackgroundSetupReady,
                    onConfigure: () => unawaited(_openBackgroundSettings()),
                  ),
                  SizedBox(height: layout.s3),
                  _buildStep(
                    title: l10n.meshBackgroundSetupBatteryTitle,
                    description: l10n.meshBackgroundSetupBatteryDescription,
                    complete: _state.batteryExempt,
                    configuredLabel: l10n.meshBackgroundSetupReady,
                    onConfigure: () => unawaited(_openBatterySettings()),
                  ),
                  SizedBox(height: layout.s4),
                  Text(
                    l10n.meshBackgroundSetupFooter,
                    style: textStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: layout.s5),
                  FluxerButton.primary(
                    onPressed: _refreshing ? null : () => unawaited(_refresh()),
                    label: l10n.meshBackgroundSetupRecheck,
                    isLoading: _refreshing,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep({
    required String title,
    required String description,
    required bool complete,
    required String configuredLabel,
    required VoidCallback onConfigure,
  }) {
    final colors = context.colors;
    final layout = context.layout;
    final textStyles = context.textStyles;
    return Container(
      padding: EdgeInsets.all(layout.s4),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: complete
              ? colors.statusOnline.withValues(alpha: 0.4)
              : colors.borderColor,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: layout.s1 / 2),
            child: PhosphorIcon(
              complete
                  ? PhosphorIconsBold.checkCircle
                  : PhosphorIconsBold.warningCircle,
              size: 20,
              color: complete ? colors.statusOnline : colors.textSecondary,
            ),
          ),
          SizedBox(width: layout.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyles.bodyMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: layout.s1),
                Text(
                  description,
                  style: textStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: layout.s3),
                if (complete)
                  Text(
                    configuredLabel,
                    style: textStyles.bodySmall.copyWith(
                      color: colors.statusOnline,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  FluxerButton.secondary(
                    size: FluxerButtonSize.compact,
                    fitContent: true,
                    onPressed: onConfigure,
                    label: FluxerLocalizations.of(context)
                        .systemPermissionSettingsOpenSettings,
                    icon: PhosphorIconsBold.gear,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
