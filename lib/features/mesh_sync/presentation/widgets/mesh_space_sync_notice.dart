import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_controller.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_state.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_size.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart' show isFluxerMeshSupported;

class MeshSpaceSyncNotice extends ConsumerWidget {
  const MeshSpaceSyncNotice({
    required this.scope,
    required this.channelId,
    super.key,
  });

  final MeshSyncScope scope;
  final String channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isFluxerMeshSupported || !MeshConfig.isConfigured) {
      return const SizedBox.shrink();
    }
    final MeshSpaceSyncState? state = ref.watch(
      meshSyncControllerProvider.select(
        (MeshSyncRegistryState registry) => registry.stateForScope(scope),
      ),
    );
    if (state == null || !state.isVisible) {
      return const SizedBox.shrink();
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final MeshSyncController controller = ref.read(
      meshSyncControllerProvider.notifier,
    );
    final bool joining = state.reason == MeshSyncReason.join;
    final String title = joining
        ? l10n.meshJoinProgressTitle
        : l10n.meshSpaceDesyncTitle;
    final String description = joining
        ? switch (state.status) {
            MeshSyncStatus.waitingForSeeders => l10n.meshJoinProgressWaiting,
            MeshSyncStatus.syncing => l10n.meshJoinProgressSyncing,
            _ => l10n.meshJoinProgressDescription,
          }
        : switch (state.status) {
            MeshSyncStatus.syncing => l10n.meshSpaceDesyncSyncing,
            MeshSyncStatus.waitingForSeeders => l10n.meshSpaceDesyncWaiting,
            _ => l10n.meshSpaceDesyncDescription,
          };
    final Color accent = context.colors.accentPrimary;
    final bool syncing = state.status == MeshSyncStatus.syncing;
    return Material(
      color: context.colors.backgroundSecondary,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 9),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: context.colors.borderColor.withValues(alpha: 0.6),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: PhosphorIcon(
                    joining
                        ? PhosphorIconsBold.arrowsClockwise
                        : PhosphorIconsBold.cloudSlash,
                    size: 18,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: context.textStyles.bodySmall.copyWith(
                          color: context.colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: context.textStyles.smallText.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: joining
                  ? <Widget>[
                      FluxerButton.secondary(
                        label: l10n.meshJoinProgressContinue,
                        size: FluxerButtonSize.compact,
                        fitContent: true,
                        onPressed: () => controller.dismiss(scope),
                      ),
                    ]
                  : <Widget>[
                      FluxerButton.secondary(
                        label: l10n.meshSpaceSyncAction,
                        size: FluxerButtonSize.compact,
                        fitContent: true,
                        isLoading: syncing,
                        onPressed: syncing
                            ? null
                            : () => controller.requestSync(
                                scope,
                                channelId: channelId,
                              ),
                      ),
                      const SizedBox(width: 6),
                      FluxerButton.ghost(
                        label: l10n.meshSpaceSyncDismiss,
                        size: FluxerButtonSize.compact,
                        fitContent: true,
                        onPressed: () => controller.dismiss(scope),
                      ),
                    ],
            ),
            if (state.progress > 0 && state.progress < 1) ...<Widget>[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: state.progress,
                  minHeight: 2,
                  color: accent,
                  backgroundColor: context.colors.borderColor.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
