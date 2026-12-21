import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/mesh_transfer_visibility.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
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
    if (!ref.watch(meshTransferVisibilityProvider)) {
      return const SizedBox.shrink();
    }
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
                (BuildContext context, MeshTransferStats stats, Widget? child) {
                  final MeshUserTransferStats? user = stats.userStatsFor(
                    userId,
                  );
                  if (!status.isActive ||
                      user == null ||
                      !stats.isUserTrafficVisible(userId) ||
                      (user.sentBytes == 0 && user.receivedBytes == 0)) {
                    return const SizedBox.shrink();
                  }
                  final String sent =
                      formatAttachmentByteSize(user.sentBytes) ?? '0 B';
                  final String received =
                      formatAttachmentByteSize(user.receivedBytes) ?? '0 B';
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
                    padding: EdgeInsetsDirectional.only(start: compact ? 4 : 6),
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
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: <Widget>[sentItem, receivedItem],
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

class MeshSpaceTransferBadge extends ConsumerWidget {
  const MeshSpaceTransferBadge({
    required this.spaceId,
    this.compact = false,
    this.iconOnly = false,
    super.key,
  });

  final String spaceId;
  final bool compact;
  final bool iconOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(meshTransferVisibilityProvider)) {
      return const SizedBox.shrink();
    }
    final String? userId = accountUserIdOrNull(ref, watch: true);
    if (userId == null) {
      return const SizedBox.shrink();
    }
    final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
    return ValueListenableBuilder<MeshRuntimeStatus>(
      valueListenable: runtime.status,
      builder: (BuildContext context, MeshRuntimeStatus status, Widget? child) {
        if (!status.isActive) {
          return const SizedBox.shrink();
        }
        return ValueListenableBuilder<MeshTransferStats>(
          valueListenable: runtime.transfers,
          builder:
              (BuildContext context, MeshTransferStats stats, Widget? child) {
                final MeshSpaceTransferStats? space = stats.spaceStatsFor(
                  spaceId,
                );
                final MeshUserTransferStats? user = _spaceUserStats(
                  space,
                  userId,
                );
                if (user == null ||
                    !stats.isUserTrafficVisible(userId) ||
                    (user.sentBytes == 0 && user.receivedBytes == 0)) {
                  return const SizedBox.shrink();
                }
                final String sent =
                    formatAttachmentByteSize(user.sentBytes) ?? '0 B';
                final String received =
                    formatAttachmentByteSize(user.receivedBytes) ?? '0 B';
                final String tooltip = FluxerLocalizations.of(
                  context,
                ).meshTransferTooltip(sent, received);
                final Color color = context.colors.textSecondary;
                if (iconOnly) {
                  return FluxerTooltip(
                    message: tooltip,
                    excludeFromSemantics: true,
                    child: Semantics(
                      label: tooltip,
                      child: ExcludeSemantics(
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: context.colors.backgroundSecondaryAlt,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              PhosphorIcon(
                                PhosphorIconsRegular.uploadSimple,
                                size: 8,
                                color: color,
                              ),
                              PhosphorIcon(
                                PhosphorIconsRegular.downloadSimple,
                                size: 8,
                                color: color,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                final Widget sentItem = _MeshTransferValue(
                  icon: PhosphorIconsRegular.uploadSimple,
                  label: sent,
                  color: color,
                );
                final Widget receivedItem = _MeshTransferValue(
                  icon: PhosphorIconsRegular.downloadSimple,
                  label: received,
                  color: color,
                );
                return Padding(
                  padding: EdgeInsetsDirectional.only(start: compact ? 4 : 6),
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
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: <Widget>[sentItem, receivedItem],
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
        );
      },
    );
  }
}

class MeshUsersTransferBadge extends ConsumerWidget {
  const MeshUsersTransferBadge({
    required this.userIds,
    this.compact = false,
    super.key,
  });

  final List<String> userIds;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(meshTransferVisibilityProvider)) {
      return const SizedBox.shrink();
    }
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
                (BuildContext context, MeshTransferStats stats, Widget? child) {
                  if (!status.isActive) {
                    return const SizedBox.shrink();
                  }
                  var sentBytes = 0;
                  var receivedBytes = 0;
                  var hasVisibleUser = false;
                  for (final String userId in userIds.toSet()) {
                    if (!stats.isUserTrafficVisible(userId)) {
                      continue;
                    }
                    final MeshUserTransferStats? user = stats.userStatsFor(
                      userId,
                    );
                    if (user == null) {
                      continue;
                    }
                    hasVisibleUser = true;
                    sentBytes += user.sentBytes;
                    receivedBytes += user.receivedBytes;
                  }
                  if (!hasVisibleUser ||
                      (sentBytes == 0 && receivedBytes == 0)) {
                    return const SizedBox.shrink();
                  }
                  final String sent =
                      formatAttachmentByteSize(sentBytes) ?? '0 B';
                  final String received =
                      formatAttachmentByteSize(receivedBytes) ?? '0 B';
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
                    padding: EdgeInsetsDirectional.only(start: compact ? 4 : 6),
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
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: <Widget>[sentItem, receivedItem],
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

MeshUserTransferStats? _spaceUserStats(
  MeshSpaceTransferStats? space,
  String userId,
) {
  if (space == null) {
    return null;
  }
  for (final MeshUserTransferStats user in space.users) {
    if (user.userId == userId) {
      return user;
    }
  }
  return null;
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
