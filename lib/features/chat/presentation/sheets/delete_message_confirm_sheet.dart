import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/confirm_preview.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_confirm_sheet.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

BuildContext? _deleteConfirmSheetContext(BuildContext? fallback) {
  final BuildContext? root = rootNavigatorKey.currentContext;
  if (root != null && root.mounted) {
    return root;
  }
  if (fallback != null && fallback.mounted) {
    return fallback;
  }
  return null;
}

Future<Map<String, MeshChatLocalStorageKind>> _attachmentLocalStorage(
  WidgetRef ref, {
  required String channelId,
  required String messageId,
  required Iterable<String> attachmentIds,
}) async {
  try {
    return await ref
        .read(meshRuntimeProvider)
        .chatAttachmentLocalStorageKinds(
          channelId: channelId,
          messageId: messageId,
          attachmentIds: attachmentIds,
        );
  } on Object {
    return const <String, MeshChatLocalStorageKind>{};
  }
}

bool _hasUserStorageFiles(Map<String, MeshChatLocalStorageKind> kinds) =>
    kinds.values.any(
      (MeshChatLocalStorageKind kind) =>
          kind == MeshChatLocalStorageKind.userStorage,
    );

Future<bool?> showDeleteMessageConfirmSheet(
  BuildContext? context,
  WidgetRef ref, {
  required Message message,
  String? guildId,
}) async {
  final BuildContext? sheetContext = _deleteConfirmSheetContext(context);
  if (sheetContext == null) {
    return null;
  }
  final String messageId = message.id;
  final Map<String, MeshChatLocalStorageKind> localStorage =
      await _attachmentLocalStorage(
        ref,
        channelId: message.channelId,
        messageId: message.id,
        attachmentIds: message.attachments.map((Attachment a) => a.id),
      );
  if (!sheetContext.mounted) {
    return null;
  }
  final l10n = FluxerLocalizations.of(sheetContext);
  bool deleteLocalFiles = false;
  final bool showDeleteLocalFiles = _hasUserStorageFiles(localStorage);
  final bool? confirmed = await FluxerConfirmSheet.show(
    sheetContext,
    title: l10n.chatMessageDeleteConfirmTitle,
    description: message.isCrossposted
        ? l10n.chatMessageDeletePublished
        : l10n.chatMessageDeleteConfirmDescription,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MessageConfirmPreview(message: message, guildId: guildId),
        if (showDeleteLocalFiles) ...[
          const SizedBox(height: 12),
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setSheetState) {
              void toggle() {
                setSheetState(() => deleteLocalFiles = !deleteLocalFiles);
              }

              return InkWell(
                onTap: toggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: deleteLocalFiles,
                        onChanged: (bool? value) {
                          setSheetState(() => deleteLocalFiles = value ?? false);
                        },
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.chatDeleteLocalFilesLabel)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    ),
    confirmLabel: l10n.chatMessageDelete,
    isDanger: true,
  );
  if (confirmed ?? false) {
    unawaited(
      ref
          .read(chatViewModelProvider.notifier)
          .deleteMessage(messageId, deleteLocalFiles: deleteLocalFiles),
    );
  }
  return confirmed;
}

Future<bool?> showDeleteAttachmentConfirmSheet(
  BuildContext? context,
  WidgetRef ref, {
  required String channelId,
  required String messageId,
  required Attachment attachment,
}) async {
  final BuildContext? sheetContext = _deleteConfirmSheetContext(context);
  if (sheetContext == null) {
    return null;
  }
  final Map<String, MeshChatLocalStorageKind> localStorage =
      await _attachmentLocalStorage(
        ref,
        channelId: channelId,
        messageId: messageId,
        attachmentIds: <String>[attachment.id],
      );
  if (!sheetContext.mounted) {
    return null;
  }
  final l10n = FluxerLocalizations.of(sheetContext);
  bool deleteLocalFiles = false;
  final bool showDeleteLocalFiles = _hasUserStorageFiles(localStorage);
  final bool? confirmed = await FluxerConfirmSheet.show(
    sheetContext,
    title: l10n.chatMessageDeleteAttachment,
    description: l10n.chatMessageDeleteAttachmentConfirmDescription,
    body: showDeleteLocalFiles
        ? StatefulBuilder(
            builder: (BuildContext context, StateSetter setSheetState) {
              void toggle() {
                setSheetState(() => deleteLocalFiles = !deleteLocalFiles);
              }

              return InkWell(
                onTap: toggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: deleteLocalFiles,
                        onChanged: (bool? value) {
                          setSheetState(
                            () => deleteLocalFiles = value ?? false,
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.chatDeleteLocalFilesLabel)),
                    ],
                  ),
                ),
              );
            },
          )
        : const SizedBox.shrink(),
    confirmLabel: l10n.chatMessageDeleteAttachment,
    isDanger: true,
  );
  if (confirmed ?? false) {
    unawaited(
      ref
          .read(chatViewModelProvider.notifier)
          .deleteMessageAttachment(
            messageId: messageId,
            attachmentId: attachment.id,
            deleteLocalFiles: deleteLocalFiles,
          ),
    );
  }
  return confirmed;
}
