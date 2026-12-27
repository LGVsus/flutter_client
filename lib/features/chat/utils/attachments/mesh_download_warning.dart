import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

enum _MeshDownloadWarningChoice { download, neverShowAgain, cancel }

bool isMeshDownloadWarningDismissed(BuildContext context) {
  return ProviderScope.containerOf(context, listen: false)
      .read(localSettingsStoreProvider)
      .read(LocalSettingKeys.meshDownloadWarningDismissed);
}

Future<bool> confirmMeshDownloadWarning(
  BuildContext context, {
  bool background = false,
}) async {
  if (!context.mounted) {
    return false;
  }
  if (isMeshDownloadWarningDismissed(context)) {
    return true;
  }
  if (background) {
    return false;
  }
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  final _MeshDownloadWarningChoice? choice =
      await FluxerBottomSheet.show<_MeshDownloadWarningChoice>(
    context,
    useRootNavigator: true,
    title: l10n.meshDownloadWarningTitle,
    builder: (sheetContext, close) {
      final layout = sheetContext.layout;
      final colors = sheetContext.colors;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: layout.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.meshDownloadWarningDescription,
              style: sheetContext.textStyles.bodySmall.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: layout.s5),
            FluxerButton.primary(
              onPressed: () => Navigator.of(sheetContext)
                  .pop(_MeshDownloadWarningChoice.download),
              label: l10n.meshDownloadWarningAccept,
            ),
            SizedBox(height: layout.s2),
            FluxerButton.secondary(
              onPressed: () => Navigator.of(sheetContext)
                  .pop(_MeshDownloadWarningChoice.cancel),
              label: l10n.meshDownloadWarningDismiss,
            ),
            SizedBox(height: layout.s2),
            FluxerButton.ghost(
              onPressed: () => Navigator.of(sheetContext)
                  .pop(_MeshDownloadWarningChoice.neverShowAgain),
              label: l10n.meshDownloadWarningNeverAsk,
            ),
          ],
        ),
      );
    },
  );
  if (choice == null || choice == _MeshDownloadWarningChoice.cancel) {
    return false;
  }
  if (choice == _MeshDownloadWarningChoice.neverShowAgain && context.mounted) {
    final LocalSettingsStore store = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(localSettingsStoreProvider);
    store.write(LocalSettingKeys.meshDownloadWarningDismissed, true);
  }
  return true;
}
