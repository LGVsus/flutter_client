import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_transfer_visibility.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

class MeshBackgroundSyncSection extends ConsumerWidget {
  const MeshBackgroundSyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool showTransferIndicators = ref.watch(
      meshTransferVisibilityProvider,
    );
    final bool shareOwnTransferStats = ref.watch(
      meshOwnTransferVisibilityProvider,
    );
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
      ],
    );
  }
}
