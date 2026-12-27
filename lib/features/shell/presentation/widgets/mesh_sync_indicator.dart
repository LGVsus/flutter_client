import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/user_panel_widgets.dart';
import 'package:fluxer_app/features/ui/spinner/fluxer_loading_spinner.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

class MeshSyncIndicator extends ConsumerStatefulWidget {
  const MeshSyncIndicator({super.key});

  @override
  ConsumerState<MeshSyncIndicator> createState() => _MeshSyncIndicatorState();
}

class _MeshSyncIndicatorState extends ConsumerState<MeshSyncIndicator> {
  late final MeshRuntime _runtime;
  late MeshRuntimeStatus _lastStatus;
  bool _showingOutOfSync = false;

  @override
  void initState() {
    super.initState();
    _runtime = ref.read(meshRuntimeProvider);
    _lastStatus = _runtime.status.value;
    _runtime.status.addListener(_onStatusChanged);
  }

  @override
  void dispose() {
    _runtime.status.removeListener(_onStatusChanged);
    super.dispose();
  }

  void _onStatusChanged() {
    final MeshRuntimeStatus status = _runtime.status.value;
    final bool becameOutOfSync = !_lastStatus.isOutOfSync && status.isOutOfSync;
    _lastStatus = status;
    if (becameOutOfSync) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_showOutOfSyncPopup());
        }
      });
    }
  }

  Future<void> _showOutOfSyncPopup() async {
    if (!mounted || _showingOutOfSync) {
      return;
    }
    _showingOutOfSync = true;
    try {
      final FluxerLocalizations l10n = FluxerLocalizations.of(context);
      await FluxerConfirmModal.show(
        context,
        title: l10n.meshSyncOutOfSyncTitle,
        description: l10n.meshSyncOutOfSyncDescription,
        confirmLabel: l10n.meshSyncRetryNow,
        onConfirm: () => unawaited(_runtime.retrySync()),
      );
    } finally {
      _showingOutOfSync = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double gap = context.layout.s1;
    return ValueListenableBuilder<MeshRuntimeStatus>(
      valueListenable: _runtime.status,
      builder: (BuildContext context, MeshRuntimeStatus status, Widget? child) {
        if (!status.isActive) {
          return const SizedBox.shrink();
        }
        final FluxerLocalizations l10n = FluxerLocalizations.of(context);
        final Widget button;
        if (status.isSyncing) {
          button = UserPanelControlButton(
            icon: const FluxerLoadingSpinner(
              size: FluxerLoadingSpinnerSize.small,
            ),
            onPressed: null,
            tooltip: l10n.meshSyncSyncing,
          );
        } else if (status.isOutOfSync) {
          button = UserPanelControlButton(
            icon: const _PulsingMeshWarningIcon(),
            isActive: true,
            tooltip: l10n.meshSyncOutOfSync,
            semanticHint: l10n.retry,
            onPressed: () => unawaited(_runtime.retrySync()),
          );
        } else {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: EdgeInsetsDirectional.only(end: gap),
          child: button,
        );
      },
    );
  }
}

class _PulsingMeshWarningIcon extends StatefulWidget {
  const _PulsingMeshWarningIcon();

  @override
  State<_PulsingMeshWarningIcon> createState() =>
      _PulsingMeshWarningIconState();
}

class _PulsingMeshWarningIconState extends State<_PulsingMeshWarningIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 0.9,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: const PhosphorIcon(PhosphorIconsFill.warningCircle),
    );
  }
}
