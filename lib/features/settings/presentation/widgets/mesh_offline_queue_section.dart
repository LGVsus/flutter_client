import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/offline/local_send_quota_provider.dart';
import 'package:fluxer_app/core/mesh/offline/local_send_quota_store.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/messages/length_limits_provider.dart';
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
  MeshOfflineQueueSnapshot? _meshSnapshot;
  MeshOfflineQueueSnapshot? _centralSnapshot;
  Map<String, String> _channelNames = const <String, String>{};
  bool _loading = true;
  bool _busy = false;
  Object? _error;
  late final MeshRuntime _runtime;
  LocalSendQuotaStore? _quotaStore;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _runtime = ref.read(meshRuntimeProvider);
    _runtime.meshStorageRevision.addListener(_onStorageChanged);
    final String? userId = accountUserIdOrNull(ref);
    if (userId != null) {
      _userId = userId;
      _bindQuotaStore(userId);
    }
    unawaited(_load());
  }

  @override
  void dispose() {
    _runtime.meshStorageRevision.removeListener(_onStorageChanged);
    _quotaStore?.revision.removeListener(_onQuotaChanged);
    super.dispose();
  }

  void _bindQuotaStore(String userId) {
    final LocalSendQuotaStore store = ref.read(
      localSendQuotaStoreProvider(userId),
    );
    if (identical(store, _quotaStore)) {
      return;
    }
    _quotaStore?.revision.removeListener(_onQuotaChanged);
    _quotaStore = store;
    store.revision.addListener(_onQuotaChanged);
  }

  void _onStorageChanged() {
    if (mounted && !_busy) {
      unawaited(_load());
    }
  }

  void _onQuotaChanged() {
    if (mounted && !_busy) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final LocalSendQuotaStore? quotaStore = _quotaStore;
      final List<MeshOfflineQueueSnapshot> snapshots =
          await Future.wait<MeshOfflineQueueSnapshot>(
            <Future<MeshOfflineQueueSnapshot>>[
              _runtime.loadOfflineQueue(),
              if (quotaStore != null) quotaStore.load(),
            ],
          );
      final MeshOfflineQueueSnapshot meshSnapshot = snapshots.first;
      final MeshOfflineQueueSnapshot? centralSnapshot = snapshots.length > 1
          ? snapshots[1]
          : null;
      final MeshOfflineQueueSnapshot snapshot = _combineSnapshots(snapshots);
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
        _meshSnapshot = meshSnapshot;
        _centralSnapshot = centralSnapshot;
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

  MeshOfflineQueueSnapshot _combineSnapshots(
    List<MeshOfflineQueueSnapshot> snapshots,
  ) {
    if (snapshots.length == 1) {
      return snapshots.single;
    }
    final List<MeshOfflineQueuedMessage> items =
        <MeshOfflineQueuedMessage>[
          for (final MeshOfflineQueueSnapshot snapshot in snapshots)
            ...snapshot.items,
        ]..sort(
          (MeshOfflineQueuedMessage a, MeshOfflineQueuedMessage b) =>
              a.createdAt.compareTo(b.createdAt),
        );
    final Map<String, int> counts = <String, int>{};
    int totalBytes = 0;
    for (final MeshOfflineQueueSnapshot snapshot in snapshots) {
      totalBytes += snapshot.totalBytes;
      snapshot.channelMessageCounts.forEach((String channelId, int count) {
        counts[channelId] = (counts[channelId] ?? 0) + count;
      });
    }
    return MeshOfflineQueueSnapshot(
      items: items,
      totalBytes: totalBytes,
      globalQuotaBytes: snapshots.first.globalQuotaBytes,
      maxMessagesPerChannel: snapshots.first.maxMessagesPerChannel,
      channelMessageCounts: counts,
    );
  }

  String? _contentFor(MeshOfflineQueuedMessage item) {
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
    final int maxLength = ref.read(maxMessageLengthProvider);
    final String? updated = await FluxerBottomSheet.show<String>(
      context,
      useRootNavigator: true,
      title: l10n.meshOfflineEditTitle,
      builder: (sheetContext, close) => _MeshOfflineEditSheet(
        initialContent: initialContent,
        maxLength: maxLength,
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    setState(() => _busy = true);
    bool ok = false;
    try {
      if (item.kind == 'central_message') {
        final dbMessage = await ref
            .read(fluxerDatabaseProvider)
            .messageDao
            .getMessage(item.channelId, item.messageId);
        if (dbMessage != null) {
          final edited = await ref
              .read(messageRepositoryProvider)
              .editMessage(
                channelId: item.channelId,
                messageId: item.messageId,
                content: updated,
              );
          ref.read(chatViewModelProvider.notifier).updateLocalMessage(edited);
          ok = true;
        } else {
          final LocalSendQuotaStore? quotaStore = _quotaStore;
          if (quotaStore != null) {
            final MeshOfflineQueueMutationResult result = await quotaStore
                .updateContent(messageId: item.messageId, content: updated);
            ok = result.ok;
          }
        }
      } else {
        final MeshOfflineQueueMutationResult result = await ref
            .read(meshRuntimeProvider)
            .updateOfflineMessageContent(
              messageId: item.messageId,
              content: updated,
            );
        ok = result.ok;
      }
    } on Object {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: ok
                ? l10n.meshOfflineUpdated
                : l10n.meshOfflineUpdateFailed,
            variant: ok
                ? FluxerToastVariant.success
                : FluxerToastVariant.danger,
          ),
        );
    if (ok) {
      if (item.kind != 'central_message') {
        await ref
            .read(chatViewModelProvider.notifier)
            .updateQueuedMeshMessageContent(
              messageId: item.messageId,
              content: updated,
            );
      }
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
      if (item.kind == 'central_message') {
        final dbMessage = await ref
            .read(fluxerDatabaseProvider)
            .messageDao
            .getMessage(item.channelId, item.messageId);
        if (dbMessage != null) {
          await ref
              .read(messageRepositoryProvider)
              .deleteMessage(
                channelId: item.channelId,
                messageId: item.messageId,
              );
          ref
              .read(chatViewModelProvider.notifier)
              .removeLocalMessage(item.channelId, item.messageId);
          ok = true;
        } else {
          final LocalSendQuotaStore? quotaStore = _quotaStore;
          if (quotaStore != null) {
            await quotaStore.release(item.messageId);
            ok = true;
          }
        }
      } else {
        final MeshOfflineQueueMutationResult result = await ref
            .read(meshRuntimeProvider)
            .removeOfflineMessage(item.messageId);
        ok = result.ok;
      }
    } on Object {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: ok
                ? l10n.meshOfflineDeleted
                : l10n.meshOfflineDeleteFailed,
            variant: ok
                ? FluxerToastVariant.success
                : FluxerToastVariant.danger,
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
    final MeshOfflineQueueSnapshot meshSnapshot =
        _meshSnapshot ?? MeshOfflineQueueSnapshot.empty;
    final MeshOfflineQueueSnapshot? centralSnapshot = _centralSnapshot;
    children.add(
      FluxerSettingsValueRow(
        label: l10n.meshOfflineUsageLabel,
        value: l10n.meshOfflineUsageValue(
          formatAttachmentByteSize(meshSnapshot.totalBytes) ?? '0 B',
          formatAttachmentByteSize(meshSnapshot.globalQuotaBytes) ?? '3 KB',
        ),
      ),
    );
    if (centralSnapshot != null) {
      children.add(
        FluxerSettingsValueRow(
          label: l10n.meshOfflineCentralUsageLabel,
          value: l10n.meshOfflineUsageValue(
            formatAttachmentByteSize(centralSnapshot.totalBytes) ?? '0 B',
            formatAttachmentByteSize(centralSnapshot.globalQuotaBytes) ??
                '3 KB',
          ),
        ),
      );
    }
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
      final int count =
          (item.kind == 'central_message' ? centralSnapshot : meshSnapshot)
              ?.messageCountForChannel(item.channelId) ??
          0;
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
      _bindQuotaStore(userId);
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
  const _MeshOfflineEditSheet({
    required this.initialContent,
    required this.maxLength,
  });

  final String initialContent;
  final int maxLength;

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
    if (content.length > widget.maxLength) {
      setState(
        () => _error = l10n.characterCounterTooLongToast(widget.maxLength),
      );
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
            maxLength: widget.maxLength,
            showCounter: true,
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
