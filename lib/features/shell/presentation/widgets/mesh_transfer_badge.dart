import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

class MeshUserTransferBadge extends ConsumerWidget {
  const MeshUserTransferBadge({
    required this.userId,
    this.compact = false,
    super.key,
  });

  final String userId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
    return ValueListenableBuilder<MeshRuntimeStatus>(
      valueListenable: runtime.status,
      builder:
          (
            BuildContext context,
            MeshRuntimeStatus status,
            Widget? child,
          ) => ValueListenableBuilder<MeshTransferStats>(
            valueListenable: runtime.transfers,
            builder:
                (
                  BuildContext context,
                  MeshTransferStats stats,
                  Widget? child,
                ) {
                  final MeshUserTransferStats? user = stats.userStatsFor(
                    userId,
                  );
                  if (!status.isActive ||
                      user == null ||
                      (user.sentBytes == 0 && user.receivedBytes == 0)) {
                    return const SizedBox.shrink();
                  }
                  final String sent = formatAttachmentByteSize(
                    user.sentBytes,
                  ) ?? '0 B';
                  final String received = formatAttachmentByteSize(
                    user.receivedBytes,
                  ) ?? '0 B';
                  final String tooltip = FluxerLocalizations.of(
                    context,
                  ).meshTransferTooltip(sent, received);
                  final Widget sentItem = _MeshTransferValue(
                    icon: PhosphorIconsRegular.uploadSimple,
                    label: sent,
                    color: context.colors.textSecondary,
                  );
                  final Widget receivedItem = _MeshTransferValue(
                    icon: PhosphorIconsRegular.downloadSimple,
                    label: received,
                    color: context.colors.textSecondary,
                  );
                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: compact ? 4 : 6,
                    ),
                    child: FluxerTooltip(
                      message: tooltip,
                      excludeFromSemantics: true,
                      child: Semantics(
                        label: tooltip,
                        child: ExcludeSemantics(
                          child: Container(
                            padding: compact
                                ? const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  )
                                : const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 3,
                                  ),
                            decoration: BoxDecoration(
                              color: context.colors.backgroundSecondaryAlt,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: compact
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: <Widget>[
                                      sentItem,
                                      receivedItem,
                                    ],
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      sentItem,
                                      const SizedBox(width: 8),
                                      receivedItem,
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
          ),
    );
  }
}

class _MeshTransferValue extends StatelessWidget {
  const _MeshTransferValue({
    required this.icon,
    required this.label,
    required this.color,
  });

  final PhosphorIconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        PhosphorIcon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: context.textStyles.bodySmall.copyWith(
            color: color,
            fontSize: 10,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}
