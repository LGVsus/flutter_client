import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_metadata.dart';
import 'package:fluxer_app/features/settings/domain/guild/settings_tab.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/guild/page_shell.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/mesh_storage_section.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/wide_settings_content_layout.dart';
import 'package:fluxer_app/material_ui.dart';

class SettingsStoragePage extends ConsumerWidget {
  const SettingsStoragePage({required this.guildId, super.key});

  final String guildId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GuildSettingsPageShell(
      guildId: guildId,
      tab: GuildSettingsTab.storage,
      body: SingleChildScrollView(
        padding: settingsScrollPadding(context),
        child: MeshStorageSection(scope: MeshStorageScope.guild(guildId)),
      ),
    );
  }
}
