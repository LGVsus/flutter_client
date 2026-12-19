import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/user_panel_widgets.dart';
import 'package:fluxer_app/features/ui/spinner/fluxer_loading_spinner.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

class MeshSyncIndicator extends ConsumerWidget {
  const MeshSyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
    final double gap = context.layout.s1;
    return ValueListenableBuilder<MeshRuntimeStatus>(
      valueListenable: runtime.status,
      builder:
          (
            BuildContext context,
            MeshRuntimeStatus status,
            Widget? child,
          ) {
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
                icon: const PhosphorIcon(PhosphorIconsFill.warningCircle),
                isActive: true,
                tooltip: l10n.meshSyncOutOfSync,
                semanticHint: l10n.retry,
                onPressed: () => unawaited(runtime.retrySync()),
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
