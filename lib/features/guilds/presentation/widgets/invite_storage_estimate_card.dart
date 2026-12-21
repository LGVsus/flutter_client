import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_storage_estimate.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

class InviteStorageEstimateCard extends StatelessWidget {
  const InviteStorageEstimateCard({required this.estimate, super.key});

  final InviteStorageEstimate estimate;

  String _formatBytes(int bytes) =>
      formatAttachmentByteSize(bytes) ?? (bytes > 0 ? '$bytes B' : '0 B');

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final Color mutedColor = context.colors.textTertiaryMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.colors.backgroundTertiary.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.colors.borderColor.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              PhosphorIcon(
                PhosphorIconsFill.hardDrives,
                size: 16,
                color: mutedColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.meshStorageEstimateTitle,
                  style: context.textStyles.bodySmall.copyWith(
                    color: context.colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n.meshStorageEstimateApprox(_formatBytes(estimate.totalBytes)),
                style: context.textStyles.bodySmall.copyWith(
                  color: context.colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (estimate.hasExpressions) ...<Widget>[
            const SizedBox(height: 6),
            _EstimateRow(
              label: l10n.meshStorageEstimateExpressions,
              value: l10n.meshStorageEstimateApprox(
                _formatBytes(estimate.expressionBytes),
              ),
              mutedColor: mutedColor,
            ),
          ],
          const SizedBox(height: 4),
          _EstimateRow(
            label: l10n.meshStorageEstimateHistory,
            value: l10n.meshStorageEstimateApprox(
              _formatBytes(estimate.messageHistoryBytes),
            ),
            mutedColor: mutedColor,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.meshStorageEstimateNote,
            style: context.textStyles.smallText.copyWith(color: mutedColor),
          ),
        ],
      ),
    );
  }
}

class _EstimateRow extends StatelessWidget {
  const _EstimateRow({
    required this.label,
    required this.value,
    required this.mutedColor,
  });

  final String label;
  final String value;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: context.textStyles.bodySmall.copyWith(color: mutedColor),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: context.textStyles.bodySmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
