import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_metadata.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_service.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_confirm_sheet.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_configure_row.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_section.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_value_row.dart';
import 'package:fluxer_app/features/ui/spinner/fluxer_loading_spinner.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

class MeshStorageSection extends ConsumerStatefulWidget {
  const MeshStorageSection({
    required this.scope,
    super.key,
    this.description,
    this.prejoinNote,
  });

  final MeshStorageScope scope;
  final String? description;
  final String? prejoinNote;

  @override
  ConsumerState<MeshStorageSection> createState() => _MeshStorageSectionState();
}

class _MeshStorageSectionState extends ConsumerState<MeshStorageSection> {
  MeshStorageSnapshot? _snapshot;
  bool _loading = true;
  bool _busy = false;
  Object? _error;
  late final MeshRuntime _runtime;

  @override
  void initState() {
    super.initState();
    _runtime = ref.read(meshRuntimeProvider);
    _runtime.meshStorageRevision.addListener(_onMeshStorageChanged);
    unawaited(_load());
  }

  @override
  void dispose() {
    _runtime.meshStorageRevision.removeListener(_onMeshStorageChanged);
    super.dispose();
  }

  void _onMeshStorageChanged() {
    if (mounted && !_busy) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final String userId = readAccountUserId(ref);
      final MeshStorageSnapshot snapshot = await loadMeshStorageSnapshot(
        userId: userId,
        database: ref.read(fluxerDatabaseProvider),
        scope: widget.scope,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _snapshot = snapshot;
        _loading = false;
        _error = null;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  Future<void> _deleteItem(MeshStorageItem item) async {
    if (_busy) {
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool? confirmed = await showFluxerSettingsConfirmSheet(
      context,
      title: l10n.meshStorageDeleteTitle,
      description: l10n.meshStorageDeleteBody,
      confirmLabel: l10n.delete,
      isDanger: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    bool deleted = false;
    try {
      deleted = await ref
          .read(meshRuntimeProvider)
          .deleteLocalContent(item.contentKey, expression: item.isExpression);
    } on Object {
      deleted = false;
    }
    if (!mounted) {
      return;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: deleted
                ? l10n.meshStorageDeleted
                : l10n.meshStorageDeleteFailed,
            variant: deleted
                ? FluxerToastVariant.success
                : FluxerToastVariant.danger,
          ),
        );
    if (deleted) {
      await _load();
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  String _kindLabel(FluxerLocalizations l10n, MeshStorageEntryKind kind) {
    return switch (kind) {
      MeshStorageEntryKind.emoji => l10n.meshStorageKindEmoji,
      MeshStorageEntryKind.sticker => l10n.meshStorageKindSticker,
      MeshStorageEntryKind.attachment => l10n.meshStorageKindAttachment,
    };
  }

  IconData _kindIcon(MeshStorageEntryKind kind) {
    return switch (kind) {
      MeshStorageEntryKind.emoji => PhosphorIconsFill.smiley,
      MeshStorageEntryKind.sticker => PhosphorIconsFill.sticker,
      MeshStorageEntryKind.attachment => PhosphorIconsBold.paperclip,
    };
  }

  List<Widget> _buildChildren(
    BuildContext context,
    FluxerLocalizations l10n,
    MeshStorageSnapshot? snapshot,
  ) {
    final List<Widget> children = <Widget>[];
    if (widget.prejoinNote != null) {
      children.add(
        Text(
          widget.prejoinNote!,
          style: context.textStyles.bodySmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      );
    }
    if (_loading) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: FluxerLoadingSpinner()),
        ),
      );
      return children;
    }
    if (_error != null) {
      children.add(
        FluxerSettingsConfigureRow(
          title: l10n.meshStorageLoadFailed,
          onConfigure: () => unawaited(_load()),
          configureLabel: l10n.retry,
        ),
      );
      return children;
    }
    final MeshStorageSnapshot? loaded = snapshot;
    if (loaded == null || loaded.items.isEmpty) {
      if (widget.prejoinNote == null) {
        children.add(
          Text(
            l10n.meshStorageEmpty,
            style: context.textStyles.bodySmall.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        );
      }
      return children;
    }
    children.add(
      FluxerSettingsValueRow(
        label: l10n.meshStorageUsageLabel,
        value: formatAttachmentByteSize(loaded.totalBytes) ?? '0 B',
      ),
    );
    if (loaded.seedingCount > 0) {
      final String seedingSize =
          formatAttachmentByteSize(loaded.seedingBytes) ?? '0 B';
      children.add(
        FluxerSettingsValueRow(
          label: l10n.meshStorageSharingLabel,
          value: '$seedingSize (${loaded.seedingCount})',
        ),
      );
    }
    for (final MeshStorageItem item in loaded.items) {
      final String size = formatAttachmentByteSize(item.sizeBytes) ?? '0 B';
      final String description = item.seeding
          ? '${_kindLabel(l10n, item.kind)} · ${l10n.meshStorageSharingBadge}'
          : _kindLabel(l10n, item.kind);
      children.add(
        FluxerSettingsConfigureRow(
          title: item.label,
          description: description,
          onConfigure: _busy ? () {} : () => unawaited(_deleteItem(item)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: <Widget>[
              PhosphorIcon(
                _kindIcon(item.kind),
                size: 16,
                color: context.colors.textSecondary,
              ),
              Text(
                size,
                style: context.textStyles.bodySmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: _busy
                    ? null
                    : () => unawaited(_deleteItem(item)),
                icon: PhosphorIcon(
                  PhosphorIconsBold.trash,
                  size: 18,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return children;
  }

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    return FluxerSettingsSection(
      title: l10n.meshStorageTitle,
      description: widget.description ?? l10n.meshStorageDescription,
      children: _buildChildren(context, l10n, _snapshot),
    );
  }
}
