import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/input/fluxer_input.dart';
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

class MeshOfflineQueueSection extends ConsumerStatefulWidget {
  const MeshOfflineQueueSection({super.key});

  @override
  ConsumerState<MeshOfflineQueueSection> createState() =>
      _MeshOfflineQueueSectionState();
}

class _MeshOfflineQueueSectionState
    extends ConsumerState<MeshOfflineQueueSection> {
  MeshOfflineQueueSnapshot? _snapshot;
  Map<String, String> _channelNames = const <String, String>{};
  bool _loading = true;
  bool _busy = false;
  Object? _error;
  late final MeshRuntime _runtime;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _runtime = ref.read(meshRuntimeProvider);
    _runtime.meshStorageRevision.addListener(_onStorageChanged);
    unawaited(_load());
  }

  @override
  void dispose() {
    _runtime.meshStorageRevision.removeListener(_onStorageChanged);
    super.dispose();
  }

  void _onStorageChanged() {
    if (mounted && !_busy) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final MeshOfflineQueueSnapshot snapshot =
          await _runtime.loadOfflineQueue();
      final List<String> channelIds = snapshot.channelMessageCounts.keys.toList(
        growable: false,
      );
      final Map<String, String> names = <String, String>{};
      if (channelIds.isNotEmpty) {
        final channels = await ref
            .read(fluxerDatabaseProvider)
            .channelDao
            .getChannelsByIds(channelIds);
        for (final channel in channels) {
          names[channel.id] = channel.name.trim().isNotEmpty
              ? channel.name.trim()
              : '#${channel.id}';
        }
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _snapshot = snapshot;
        _channelNames = names;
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

  String? _contentFor(MeshOfflineQueuedMessage item) {
    if (item.kind != 'message') {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(item.bodyJson);
      if (decoded is Map<String, Object?>) {
        final Object? content = decoded['content'];
        if (content is String) {
          return content;
        }
      }
    } on Object {
      return null;
    }
    return null;
  }

  String _titleFor(FluxerLocalizations l10n, MeshOfflineQueuedMessage item) {
    final String? content = _contentFor(item);
    if (content == null || content.trim().isEmpty) {
      return l10n.meshOfflineMessageFallback;
    }
    final String compact = content.trim().replaceAll(RegExp(r'\s+'), ' ');
    return compact.length > 120 ? '${compact.substring(0, 120)}…' : compact;
  }

  Future<void> _editMessage(MeshOfflineQueuedMessage item) async {
    if (_busy) {
      return;
    }
    final String? initialContent = _contentFor(item);
    if (initialContent == null) {
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String? updated = await FluxerBottomSheet.show<String>(
      context,
      useRootNavigator: true,
      title: l10n.meshOfflineEditTitle,
      builder: (sheetContext, close) =>
          _MeshOfflineEditSheet(initialContent: initialContent),
    );
    if (updated == null || !mounted) {
      return;
    }
    setState(() => _busy = true);
    bool ok = false;
    try {
      final MeshOfflineQueueMutationResult result =
          await ref.read(meshRuntimeProvider).updateOfflineMessageContent(
                messageId: item.messageId,
                content: updated,
              );
      ok = result.ok;
    } on Object {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    ref.read(toastProvider.notifier).show(
          FluxerToast(
            message:
                ok ? l10n.meshOfflineUpdated : l10n.meshOfflineUpdateFailed,
            variant:
                ok ? FluxerToastVariant.success : FluxerToastVariant.danger,
          ),
        );
    if (ok) {
      await ref
          .read(chatViewModelProvider.notifier)
          .updateQueuedMeshMessageContent(
            messageId: item.messageId,
            content: updated,
          );
      await _load();
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _deleteMessage(MeshOfflineQueuedMessage item) async {
    if (_busy) {
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool? confirmed = await showFluxerSettingsConfirmSheet(
      context,
      title: l10n.meshOfflineDeleteTitle,
      description: l10n.meshOfflineDeleteBody,
      confirmLabel: l10n.delete,
      isDanger: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    bool ok = false;
    try {
      final MeshOfflineQueueMutationResult result = await ref
          .read(meshRuntimeProvider)
          .removeOfflineMessage(item.messageId);
      ok = result.ok;
    } on Object {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    ref.read(toastProvider.notifier).show(
          FluxerToast(
            message:
                ok ? l10n.meshOfflineDeleted : l10n.meshOfflineDeleteFailed,
            variant:
                ok ? FluxerToastVariant.success : FluxerToastVariant.danger,
          ),
        );
    if (ok) {
      await _load();
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  List<Widget> _buildChildren(
    BuildContext context,
    FluxerLocalizations l10n,
    MeshOfflineQueueSnapshot? snapshot,
  ) {
    final List<Widget> children = <Widget>[];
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
          title: l10n.meshOfflineLoadFailed,
          onConfigure: () => unawaited(_load()),
          configureLabel: l10n.retry,
        ),
      );
      return children;
    }
    final MeshOfflineQueueSnapshot loaded =
        snapshot ?? MeshOfflineQueueSnapshot.empty;
    final String used = formatAttachmentByteSize(loaded.totalBytes) ?? '0 B';
    final String total =
        formatAttachmentByteSize(loaded.globalQuotaBytes) ?? '3 KB';
    children.add(
      FluxerSettingsValueRow(
        label: l10n.meshOfflineUsageLabel,
        value: l10n.meshOfflineUsageValue(used, total),
      ),
    );
    if (loaded.items.isEmpty) {
      children.add(
        Text(
          l10n.meshOfflineEmpty,
          style: context.textStyles.bodySmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      );
      return children;
    }
    for (final MeshOfflineQueuedMessage item in loaded.items) {
      final String channelName =
          _channelNames[item.channelId] ?? '#${item.channelId}';
      final int count = loaded.messageCountForChannel(item.channelId);
      final String size = formatAttachmentByteSize(item.sizeBytes) ?? '0 B';
      children.add(
        FluxerSettingsConfigureRow(
          title: _titleFor(l10n, item),
          description: l10n.meshOfflineChannelCount(
            channelName,
            count,
            loaded.maxMessagesPerChannel,
          ),
          onConfigure: _busy ? () {} : () => unawaited(_editMessage(item)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: <Widget>[
              Text(
                size,
                style: context.textStyles.bodySmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              IconButton(
                tooltip: l10n.chatMessageEdit,
                onPressed: _busy ? null : () => unawaited(_editMessage(item)),
                icon: PhosphorIcon(
                  PhosphorIconsBold.pencilSimple,
                  size: 18,
                  color: context.colors.textSecondary,
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: _busy ? null : () => unawaited(_deleteMessage(item)),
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
    final String userId = watchAccountUserId(ref);
    if (_userId != userId) {
      _userId = userId;
      _loading = true;
      _snapshot = null;
      _error = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_load());
        }
      });
    }
    return FluxerSettingsSection(
      sectionId: 'mesh-offline-queue',
      title: l10n.meshOfflineTitle,
      description: l10n.meshOfflineDescription,
      children: _buildChildren(context, l10n, _snapshot),
    );
  }
}

class _MeshOfflineEditSheet extends StatefulWidget {
  const _MeshOfflineEditSheet({required this.initialContent});

  final String initialContent;

  @override
  State<_MeshOfflineEditSheet> createState() => _MeshOfflineEditSheetState();
}

class _MeshOfflineEditSheetState extends State<_MeshOfflineEditSheet> {
  late final TextEditingController _contentController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String content = _contentController.text.trim();
    if (content.isEmpty) {
      setState(() => _error = l10n.meshOfflineEditEmptyError);
      return;
    }
    Navigator.of(context).pop(content);
  }

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.layout.s4,
        context.layout.s4,
        context.layout.s4,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FluxerInput(
            controller: _contentController,
            hint: l10n.meshOfflineEditHint,
            autofocus: true,
          ),
          if (_error != null) ...<Widget>[
            SizedBox(height: context.layout.s2),
            Text(
              _error!,
              style: context.textStyles.bodySmall.copyWith(
                color: context.colors.textDanger,
              ),
            ),
          ],
          SizedBox(height: context.layout.s4),
          FluxerButton.primary(label: l10n.save, onPressed: _submit),
        ],
      ),
    );
  }
}
