import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/offline/local_send_quota_provider.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_recipients.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/channels/domain/announcement_follow.dart';
import 'package:fluxer_app/features/chat/domain/inline_message_edit.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_attachment_update.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/publish_message_sheets.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/local_mutations.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/providers/messages/inline_message_edit_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/length_limits_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sent_expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_command.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:fluxer_app/features/settings/providers/preferences/interface_extras_preferences_provider.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';
import 'package:fluxer_markdown/fluxer_markdown.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

final RegExp _kMeshSnowflake = RegExp(r'^\d{16,20}$');

class MessageEdits {
  MessageEdits(this._ctx);

  final ViewModelContext _ctx;

  ChatViewState get state => _ctx.state;

  set state(ChatViewState value) => _ctx.state = value;

  Ref get ref => _ctx.ref;

  Message? endingEdit;

  final Map<String, Future<void>> _pendingDeleteFutures =
      <String, Future<void>>{};

  final Map<String, List<_AttachmentOp>> _attachmentOpQueues =
      <String, List<_AttachmentOp>>{};

  final Map<String, Message> _confirmedAttachmentRows = <String, Message>{};

  void deleteFailedMessage(String messageId) {
    final int messageIndex = state.messages.indexWhere(
      (m) => m.id == messageId,
    );
    if (messageIndex == -1 || !state.messages[messageIndex].hasFailed) {
      return;
    }
    _ctx.outbox.discardLocalSend(state.messages[messageIndex]);
  }

  bool _isMeshMessageMutation(Message? message) =>
      message != null &&
      message.isMesh &&
      isFluxerMeshSupported &&
      MeshConfig.isConfigured &&
      _kMeshSnowflake.hasMatch(message.channelId);

  bool _isLocalOnlyReactionTarget(Message message) =>
      message.isMesh ||
      (message.clientNonce != null && message.clientNonce == message.id) ||
      message.isClientSystemMessage ||
      message.isLocalStageLine ||
      message.deliveryState == MessageDeliveryState.sending ||
      message.deliveryState == MessageDeliveryState.queued ||
      message.deliveryState == MessageDeliveryState.failed;

  Future<bool> _sendMeshMessageMutation({
    required String channelId,
    required String kind,
    required Map<String, Object?> body,
    bool notifyIfQueued = false,
  }) async {
    final String? userId = ref.read(currentUserIdProvider);
    if (userId == null || userId.isEmpty) {
      throw Exception('Missing current user for mesh message mutation');
    }
    final database = ref.read(fluxerDatabaseProvider);
    final List<String> recipients = await resolveMeshRecipientUserIds(
      database,
      channelId: channelId,
      currentUserId: userId,
    );
    final MeshRuntime mesh = ref.read(meshRuntimeProvider);
    try {
      final MeshInboxSentMessage? sent = await mesh.sendOrQueueMeshMessage(
        channelId: channelId,
        spaceId: 'sp_channel_${channelId.padLeft(16, '0')}',
        recipientUserIds: recipients,
        bodyJson: jsonEncode(body),
        kind: kind,
      );
      final bool queued = sent == null;
      if (queued && notifyIfQueued) {
        _showMeshWaitingToast();
      }
      return queued;
    } on StateError catch (error) {
      throw Exception(error.message ?? error.toString());
    }
  }

  void _showMeshWaitingToast() {
    if (!ref.mounted) {
      return;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: ref.read(appLocalizationsProvider).meshWaitingQueuedToast,
            variant: FluxerToastVariant.warning,
            duration: const Duration(seconds: 6),
          ),
        );
  }

  void _showMeshQueueLimitToast() {
    if (!ref.mounted) {
      return;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: ref.read(appLocalizationsProvider).meshOfflineDescription,
            variant: FluxerToastVariant.warning,
            duration: const Duration(seconds: 6),
          ),
        );
  }

  Future<void> _sendMeshMessageEdit({
    required String channelId,
    required String messageId,
    required String content,
    required DateTime editedTimestamp,
  }) async {
    final String? userId = ref.read(currentUserIdProvider);
    if (userId == null || userId.isEmpty) {
      throw Exception('Missing current user for mesh message edit');
    }
    await _sendMeshMessageMutation(
      channelId: channelId,
      kind: 'message_edit',
      body: <String, Object?>{
        'target_event_id': messageId,
        'author': <String, Object?>{'id': userId},
        'content': content,
        'edited_at': editedTimestamp.toIso8601String(),
      },
    );
    try {
      await ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateMeshMessageContent(
            channelId: channelId,
            messageId: messageId,
            content: content,
            editedTimestamp: editedTimestamp,
          );
    } on Object catch (error, stackTrace) {
      talker.warning(
        '[ChatViewModel] mesh edit persistence failed',
        error,
        stackTrace,
      );
    }
  }

  Future<void> _sendMeshMessageDelete({
    required String channelId,
    required String messageId,
    required bool deleteLocalFiles,
  }) async {
    final String? userId = ref.read(currentUserIdProvider);
    if (userId == null || userId.isEmpty) {
      throw Exception('Missing current user for mesh message delete');
    }
    await _sendMeshMessageMutation(
      channelId: channelId,
      kind: 'message_delete',
      body: <String, Object?>{
        'target_event_id': messageId,
        'author': <String, Object?>{'id': userId},
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
        'delete_local_files': deleteLocalFiles,
      },
    );
    try {
      final database = ref.read(fluxerDatabaseProvider);
      await database.savedMessageDao.removeSavedMessages(<String>[messageId]);
      await database.notificationDao.deleteMentionRows(<String>[messageId]);
      await database.messageDao.deleteMessages(channelId, <String>[messageId]);
    } on Object catch (error, stackTrace) {
      talker.warning(
        '[ChatViewModel] mesh delete persistence failed',
        error,
        stackTrace,
      );
    }
  }

  Future<bool> _sendMeshReactionMutation({
    required String channelId,
    required String messageId,
    required String action,
    String? emoji,
    String? emojiId,
    bool animated = false,
  }) async {
    final String? userId = ref.read(currentUserIdProvider);
    if (userId == null || userId.isEmpty) {
      throw Exception('Missing current user for mesh message reaction');
    }
    return _sendMeshMessageMutation(
      channelId: channelId,
      kind: 'message_reaction',
      notifyIfQueued: true,
      body: <String, Object?>{
        'target_event_id': messageId,
        'author': <String, Object?>{'id': userId},
        'action': action,
        if (emoji != null)
          'emoji': <String, Object?>{
            'name': emoji,
            'id': emojiId,
            'animated': animated,
          },
      },
    );
  }

  Future<void> deleteMessage(
    String messageId, {
    bool deleteLocalFiles = false,
  }) async {
    if (state.channelId.isEmpty) {
      return;
    }
    final pending = _pendingDeleteFutures[messageId];
    if (pending != null) {
      return await pending;
    }
    final String channelId = state.channelId;
    final int messageIndex = state.messages.indexWhere(
      (Message message) => message.id == messageId,
    );
    final Message? deletedSnapshot = messageIndex == -1
        ? null
        : state.messages[messageIndex];
    if (deletedSnapshot?.isQueued ?? false) {
      final MeshRuntime mesh = ref.read(meshRuntimeProvider);
      final result = await mesh.removeOfflineMessage(messageId);
      if (!result.ok) {
        return;
      }
      for (final Attachment attachment in deletedSnapshot!.attachments) {
        try {
          await mesh.deleteChatAttachmentLocalFiles(
            channelId: channelId,
            messageId: messageId,
            attachmentId: attachment.id,
            deletePublicFiles: deleteLocalFiles,
          );
        } on Object catch (error, st) {
          talker.warning(
            '[ChatViewModel] queued mesh attachment delete failed',
            error,
            st,
          );
        }
      }
      await ref.read(fluxerDatabaseProvider).messageDao.deleteQueuedMessages(
        <String>[messageId],
      );
      if (!ref.mounted) {
        return;
      }
      _ctx.outbox.removeLocalMessage(channelId, messageId);
      return;
    }
    final bool clearReply = state.replyingTo?.id == messageId;
    final bool clearEdit = state.editingMessage?.id == messageId;
    final List<Message>? optimisticallyRemoved = _ctx.removeIds(
      state.messages,
      {messageId},
    );
    if (optimisticallyRemoved != null) {
      state = state.copyWith(
        write: (
          messages: optimisticallyRemoved,
          origin: MessagesOrigin.localMutation,
        ),
        replyingTo: clearReply ? null : state.replyingTo,
        replyMentioning: !clearReply && state.replyMentioning,
        editingMessage: clearEdit ? null : state.editingMessage,
        messageText: clearEdit ? '' : state.messageText,
      );
      if (clearReply || clearEdit) {
        unawaited(_ctx.drafts.flushComposerDraftSave());
      }
    }
    final int mutationOrdinal = _ctx.mutations.recordLocalMutation(
      messageId,
      LocalMutationKind.deleteMessage,
    );
    final bool meshDelete = _isMeshMessageMutation(deletedSnapshot);
    final Future<void> deleteFuture = () async {
      try {
        if (meshDelete) {
          await _sendMeshMessageDelete(
            channelId: channelId,
            messageId: messageId,
            deleteLocalFiles: deleteLocalFiles,
          );
        } else {
          await ref
              .read(messageRepositoryProvider)
              .deleteMessage(channelId: channelId, messageId: messageId);
        }
        _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
        await _releaseLocalSendQuota(messageId, deletedSnapshot?.clientNonce);
        await _deleteLocalAttachmentFiles(
          channelId,
          messageId,
          deletedSnapshot?.attachments ?? const <Attachment>[],
          deletePublicFiles: deleteLocalFiles,
        );
      } on Exception catch (e) {
        debugPrint('[ChatViewModel] Failed to delete message: $e');
        if (_ctx.sender.isAlreadyDeleted(e)) {
          _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
          await _releaseLocalSendQuota(messageId, deletedSnapshot?.clientNonce);
          await _deleteLocalAttachmentFiles(
            channelId,
            messageId,
            deletedSnapshot?.attachments ?? const <Attachment>[],
            deletePublicFiles: deleteLocalFiles,
          );
          return;
        }
        _ctx.mutations.withdrawLocalMutation(messageId, mutationOrdinal);
        if (state.channelId != channelId) {
          return;
        }
        if (deletedSnapshot != null) {
          state = state.copyWith(
            write: (
              messages: mergeMessagesSorted(state.messages, [deletedSnapshot]),
              origin: MessagesOrigin.localMutation,
            ),
          );
        }
        unawaited(showApiErrorFromRoot(ApiErrorAction.deleteMessage, e));
      } finally {
        unawaited(_pendingDeleteFutures.remove(messageId));
      }
    }();
    _pendingDeleteFutures[messageId] = deleteFuture;
    return await deleteFuture;
  }

  Future<void> _releaseLocalSendQuota(
    String messageId,
    String? clientNonce,
  ) async {
    try {
      final String userId = readAccountUserId(ref);
      final store = ref.read(localSendQuotaStoreProvider(userId));
      await store.release(messageId);
      if (clientNonce != null &&
          clientNonce.isNotEmpty &&
          clientNonce != messageId) {
        await store.release(clientNonce);
      }
    } on Object catch (error, st) {
      talker.warning(
        '[ChatViewModel] local send quota release failed',
        error,
        st,
      );
    }
  }

  Future<void> deleteMessageAttachment({
    required String messageId,
    required String attachmentId,
    bool deleteLocalFiles = false,
  }) => _enqueueAttachmentOp(
    messageId,
    _AttachmentOp(
      kind: LocalMutationKind.removeAttachment,
      attachmentId: attachmentId,
      deleteLocalFiles: deleteLocalFiles,
    ),
  );

  Future<void> _deleteLocalAttachmentFiles(
    String channelId,
    String messageId,
    Iterable<Attachment> attachments, {
    required bool deletePublicFiles,
  }) async {
    final MeshRuntime runtime = ref.read(meshRuntimeProvider);
    for (final Attachment attachment in attachments) {
      if (attachment.id.isEmpty) {
        continue;
      }
      try {
        await runtime.deleteChatAttachmentLocalFiles(
          channelId: channelId,
          messageId: messageId,
          attachmentId: attachment.id,
          deletePublicFiles: deletePublicFiles,
        );
      } on Object catch (error) {
        talker.warning(
          '[ChatViewModel] local attachment cleanup failed: $error',
        );
      }
    }
  }

  Future<void> editAttachmentAltText({
    required String messageId,
    required String attachmentId,
    required String? description,
  }) => _enqueueAttachmentOp(
    messageId,
    _AttachmentOp(
      kind: LocalMutationKind.setAttachmentAlt,
      attachmentId: attachmentId,
      description: description,
    ),
  );

  Future<void> _enqueueAttachmentOp(String messageId, _AttachmentOp op) {
    if (state.channelId.isEmpty) {
      return Future<void>.value();
    }
    final int messageIndex = state.messages.indexWhere(
      (Message message) => message.id == messageId,
    );
    if (messageIndex == -1) {
      return Future<void>.value();
    }
    final Message message = state.messages[messageIndex];
    if (!message.attachments.any((Attachment a) => a.id == op.attachmentId)) {
      return Future<void>.value();
    }
    final String channelId = state.channelId;
    op.overlayOrdinal = _ctx.mutations.recordLocalMutation(
      messageId,
      op.kind,
      attachmentId: op.attachmentId,
      description: op.description,
    );
    final List<_AttachmentOp> queue = _attachmentOpQueues.putIfAbsent(
      messageId,
      () {
        _confirmedAttachmentRows[messageId] = message;
        return <_AttachmentOp>[];
      },
    )..add(op);
    _rederiveAttachmentRow(messageId);
    if (queue.length == 1) {
      unawaited(_runAttachmentOpQueue(messageId, channelId));
    }
    return op.done.future;
  }

  Future<void> _runAttachmentOpQueue(String messageId, String channelId) async {
    while (true) {
      final List<_AttachmentOp>? queue = _attachmentOpQueues[messageId];
      final Message? confirmed = _confirmedAttachmentRows[messageId];
      if (queue == null || queue.isEmpty || confirmed == null) {
        break;
      }
      final _AttachmentOp op = queue.first;
      try {
        switch (op.kind) {
          case LocalMutationKind.removeAttachment:
            await ref
                .read(messageRepositoryProvider)
                .deleteAttachment(
                  channelId: channelId,
                  messageId: messageId,
                  attachmentId: op.attachmentId,
                );
            final Attachment? removed = confirmed.attachments
                .where((Attachment a) => a.id == op.attachmentId)
                .firstOrNull;
            if (removed != null) {
              await _deleteLocalAttachmentFiles(channelId, messageId, [
                removed,
              ], deletePublicFiles: op.deleteLocalFiles);
            }
            _confirmedAttachmentRows[messageId] = _applyAttachmentOp(
              confirmed,
              op,
            );
          case LocalMutationKind.setAttachmentAlt:
            final Message intended = _applyAttachmentOp(confirmed, op);
            final Message acked = await ref
                .read(messageRepositoryProvider)
                .editMessageAttachments(
                  channelId: channelId,
                  messageId: messageId,
                  attachmentUpdates: <MessageAttachmentUpdate>[
                    for (final Attachment a in intended.attachments)
                      if (a.id == op.attachmentId)
                        MessageAttachmentUpdate.withDescription(
                          id: a.id,
                          description: a.description,
                        )
                      else
                        MessageAttachmentUpdate(id: a.id),
                  ],
                );
            _confirmedAttachmentRows[messageId] = acked;
          case LocalMutationKind.deleteMessage:
          case LocalMutationKind.editContent:
            break;
        }
        _ctx.mutations.acknowledgeLocalMutation(messageId, op.overlayOrdinal);
      } on Exception catch (e) {
        debugPrint('[ChatViewModel] Attachment mutation failed: $e');
        _ctx.mutations.withdrawLocalMutation(messageId, op.overlayOrdinal);
        if (state.channelId == channelId) {
          unawaited(
            showApiErrorFromRoot(
              op.kind == LocalMutationKind.removeAttachment
                  ? ApiErrorAction.deleteAttachment
                  : ApiErrorAction.updateAltText,
              e,
            ),
          );
        }
      }
      queue.removeAt(0);
      _rederiveAttachmentRow(messageId);
      if (queue.isEmpty) {
        _attachmentOpQueues.remove(messageId);
        _confirmedAttachmentRows.remove(messageId);
      }
      op.done.complete();
    }
  }

  Message _applyAttachmentOp(Message row, _AttachmentOp op) {
    switch (op.kind) {
      case LocalMutationKind.removeAttachment:
        return row.copyWith(
          attachments: row.attachments
              .where((Attachment a) => a.id != op.attachmentId)
              .toList(),
        );
      case LocalMutationKind.setAttachmentAlt:
        return row.copyWith(
          attachments: <Attachment>[
            for (final Attachment a in row.attachments)
              if (a.id == op.attachmentId)
                a.copyWithDescription(op.description)
              else
                a,
          ],
        );
      case LocalMutationKind.deleteMessage:
      case LocalMutationKind.editContent:
        return row;
    }
  }

  void _rederiveAttachmentRow(String messageId) {
    final Message? confirmed = _confirmedAttachmentRows[messageId];
    if (confirmed == null) {
      return;
    }
    final int index = state.messages.indexWhere(
      (Message m) => m.id == messageId,
    );
    if (index == -1) {
      return;
    }
    Message derived = confirmed;
    for (final _AttachmentOp op
        in _attachmentOpQueues[messageId] ?? const <_AttachmentOp>[]) {
      derived = _applyAttachmentOp(derived, op);
    }
    final List<Message> next = List<Message>.from(state.messages);
    next[index] = next[index].copyWith(attachments: derived.attachments);
    state = state.copyWith(
      write: (messages: next, origin: MessagesOrigin.localMutation),
    );
  }

  String? get currentEditMessageId =>
      ref.read(inlineMessageEditProvider)[state.channelId]?.messageId ??
      state.editingMessage?.id;

  bool get isInlineEditActive =>
      ref.read(inlineMessageEditProvider)[state.channelId] != null;

  void startEdit(Message message) {
    if (readInlineMessageEditEnabled(ref)) {
      final Message? composerEdit = state.editingMessage;
      if (composerEdit != null) {
        unawaited(_ctx.drafts.endEditRestoringDraft(composerEdit));
      }
      ref.read(inlineMessageEditProvider.notifier).start(message);
      return;
    }
    endingEdit = null;
    unawaited(_ctx.drafts.flushComposerDraftSave());
    _ctx.navigation.userComposerModeMessageId = message.id;
    state = state.copyWith(
      editingMessage: message,
      replyingTo: null,
      replyMentioning: false,
      messageText: message.content,
    );
  }

  void cancelEdit() {
    final Message? editing = state.editingMessage;
    if (editing != null) {
      unawaited(_ctx.drafts.endEditRestoringDraft(editing));
    }
  }

  void cancelInlineEdit() {
    final InlineMessageEdit? active = ref.read(
      inlineMessageEditProvider,
    )[state.channelId];
    if (active == null) {
      return;
    }
    ref
        .read(inlineMessageEditProvider.notifier)
        .end(active.channelId, active.messageId);
  }

  Future<void> saveEditedMessage({String? text}) async {
    final Message? editingMessage = state.editingMessage;
    if (editingMessage == null || identical(editingMessage, endingEdit)) {
      return;
    }
    await _commitMessageEdit(
      editingMessage: editingMessage,
      text: text ?? state.messageText,
      inline: false,
    );
  }

  Future<void> saveInlineEdit({
    required Message message,
    required String text,
  }) async {
    if (!ref
        .read(inlineMessageEditProvider.notifier)
        .isEditing(message.channelId, message.id)) {
      return;
    }
    await _commitMessageEdit(editingMessage: message, text: text, inline: true);
  }

  Future<bool> _endEdit(Message editing, {required bool inline}) {
    if (!inline) {
      return _ctx.drafts.endEditRestoringDraft(editing);
    }
    ref
        .read(inlineMessageEditProvider.notifier)
        .end(editing.channelId, editing.id);
    return Future<bool>.value(true);
  }

  Future<void> _commitMessageEdit({
    required Message editingMessage,
    required String text,
    required bool inline,
  }) async {
    final String sanitized = _ctx.sender.maybeSanitizeOutgoing(text.trim());
    final String editedContent = hasVisibleContent(sanitized) ? sanitized : '';
    final bool keepAttachmentsOnly =
        editedContent.isEmpty &&
        editingMessage.content.isNotEmpty &&
        editingMessage.attachments.isNotEmpty &&
        ref.read(
          interfaceExtrasPreferencesProvider,
        )[InterfaceExtraFlag.keepAttachmentsOnEmptyEdit];
    if ((editedContent.isEmpty && !keepAttachmentsOnly) ||
        editedContent == editingMessage.content) {
      talker.debug(
        '[ChatViewModel] edit save noop messageId=${editingMessage.id}',
      );
      final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.chatEditNoChanges,
              variant: FluxerToastVariant.warning,
            ),
          );
      await _endEdit(editingMessage, inline: inline);
      return;
    }
    final int maxMessageLength = ref.read(maxMessageLengthProvider);
    if (editedContent.length > maxMessageLength) {
      final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.characterCounterTooLongToast(maxMessageLength),
              variant: FluxerToastVariant.warning,
            ),
          );
      return;
    }
    if (editingMessage.isQueued) {
      final MeshRuntime mesh = ref.read(meshRuntimeProvider);
      final result = await mesh.updateOfflineMessageContent(
        messageId: editingMessage.id,
        content: editedContent,
      );
      final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
      if (!result.ok) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.meshOfflineUpdateFailed,
                variant: FluxerToastVariant.danger,
              ),
            );
        return;
      }
      await ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateQueuedMessageContent(
            messageId: editingMessage.id,
            content: editedContent,
          );
      if (state.channelId == editingMessage.channelId) {
        final List<Message>? next = _ctx.replaceById(
          state.messages,
          editingMessage.copyWith(content: editedContent),
        );
        if (next != null) {
          state = state.copyWith(
            write: (messages: next, origin: MessagesOrigin.localMutation),
          );
        }
      }
      await _endEdit(editingMessage, inline: inline);
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.meshOfflineUpdated,
              variant: FluxerToastVariant.success,
            ),
          );
      return;
    }
    if (editingMessage.isCrossposted) {
      final BuildContext? sheetContext = rootNavigatorKey.currentContext;
      if (sheetContext == null || !sheetContext.mounted) {
        return;
      }
      final bool confirmed = await confirmPublishedMessageEdit(sheetContext);
      if (!confirmed) {
        return;
      }
    }
    final String channelId = editingMessage.channelId;
    final String messageId = editingMessage.id;
    final Message? original = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    final DateTime optimisticEditedAt = DateTime.now().toUtc();
    final int mutationOrdinal = _ctx.mutations.recordLocalMutation(
      messageId,
      LocalMutationKind.editContent,
      content: editedContent,
      editedTimestamp: optimisticEditedAt,
    );
    if (original != null) {
      state = state.copyWith(
        write: (
          messages: _ctx.replaceById(
            state.messages,
            original.copyWith(
              content: editedContent,
              editedTimestamp: optimisticEditedAt,
            ),
          )!,
          origin: MessagesOrigin.localMutation,
        ),
      );
    }
    final Future<bool> editEnded = _endEdit(editingMessage, inline: inline);
    final bool meshEdit = _isMeshMessageMutation(editingMessage);
    try {
      if (meshEdit) {
        await _sendMeshMessageEdit(
          channelId: channelId,
          messageId: messageId,
          content: editedContent,
          editedTimestamp: optimisticEditedAt,
        );
        _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
        return;
      }
      final Message updatedMessage = await ref
          .read(messageRepositoryProvider)
          .editMessage(
            channelId: channelId,
            messageId: messageId,
            content: editedContent,
          );
      _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
      if (state.channelId != channelId ||
          _hasNewerContentEdit(messageId, mutationOrdinal)) {
        return;
      }
      final List<Message>? nextMessages = _ctx.replaceById(
        state.messages,
        updatedMessage,
      );
      state = state.copyWith(
        write: (
          messages: nextMessages ?? state.messages,
          origin: MessagesOrigin.localMutation,
        ),
        errorMessage: null,
      );
    } on DioException catch (error) {
      _revertOptimisticEdit(
        messageId: messageId,
        original: original,
        mutationOrdinal: mutationOrdinal,
        editedContent: editedContent,
      );
      debugPrint('[ChatViewModel] Failed to edit message: $error');
      final String? code = apiErrorCodeFromDioException(error);
      final bool explained =
          code == kPublishedMessageEditRateLimited ||
          _explainedEditErrorCodes.contains(code);
      if (code == kPublishedMessageEditRateLimited) {
        final BuildContext? sheetContext = rootNavigatorKey.currentContext;
        if (sheetContext != null && sheetContext.mounted) {
          unawaited(
            showPublishedEditLimitSheet(
              sheetContext,
              retryAfterMs: retryAfterMsFromDioException(error),
            ),
          );
        }
      } else if (explained) {
        unawaited(
          showApiErrorFromRoot(
            ApiErrorAction.editMessage,
            error,
            details: ApiErrorDetails(
              selfHosted: ref.read(instanceRuntimeConfigProvider).selfHosted,
            ),
          ),
        );
      }
      await editEnded;
      _recoverFailedEdit(
        channelId: channelId,
        inline: inline,
        messageId: messageId,
        editedContent: editedContent,
        announce: !explained,
      );
    } on Exception catch (e) {
      _revertOptimisticEdit(
        messageId: messageId,
        original: original,
        mutationOrdinal: mutationOrdinal,
        editedContent: editedContent,
      );
      debugPrint('[ChatViewModel] Failed to edit message: $e');
      await editEnded;
      _recoverFailedEdit(
        channelId: channelId,
        inline: inline,
        messageId: messageId,
        editedContent: editedContent,
      );
    }
  }

  static const Set<String> _explainedEditErrorCodes = <String>{
    'RATE_LIMITED',
    'FEATURE_TEMPORARILY_DISABLED',
    'CONTENT_BLOCKED',
    'ACCOUNT_LIMITED',
    'NEW_CONVERSATIONS_LIMITED',
  };

  void _recoverFailedEdit({
    required String channelId,
    required String messageId,
    required String editedContent,
    required bool inline,
    bool announce = true,
  }) {
    final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
    final bool inChannel =
        state.channelId == channelId &&
        state.messages.any((Message m) => m.id == messageId);
    final bool composerEmpty = inline
        ? ref.read(inlineMessageEditProvider)[channelId] == null
        : state.editingMessage == null &&
              state.replyingTo == null &&
              state.messageText.trim().isEmpty;
    final FluxerToastAction? action;
    if (!inChannel) {
      action = FluxerToastAction(
        label: l10n.chatMessageCopyText,
        onPressed: () => unawaited(_copyFailedEdit(editedContent)),
      );
    } else if (composerEmpty) {
      _resumeFailedEdit(channelId, messageId, editedContent, inline: inline);
      if (!announce) {
        return;
      }
      action = null;
    } else if (!announce) {
      return;
    } else {
      action = FluxerToastAction(
        label: l10n.chatEditFailedEditAgain,
        onPressed: () => _resumeFailedEdit(
          channelId,
          messageId,
          editedContent,
          inline: inline,
        ),
      );
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.chatEditFailed,
            variant: FluxerToastVariant.danger,
            action: action,
          ),
        );
  }

  void _resumeFailedEdit(
    String channelId,
    String messageId,
    String editedContent, {
    required bool inline,
  }) {
    if (state.channelId != channelId) {
      return;
    }
    final Message? message = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    if (message == null) {
      return;
    }
    if (!inline) {
      startEdit(message);
      if (state.editingMessage?.id == messageId) {
        state = state.copyWith(messageText: editedContent);
        return;
      }
    }
    ref
        .read(inlineMessageEditProvider.notifier)
        .start(message, text: editedContent);
  }

  Future<void> _copyFailedEdit(String editedContent) async {
    await Clipboard.setData(ClipboardData(text: editedContent));
    final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.copiedToClipboard,
            variant: FluxerToastVariant.success,
          ),
        );
  }

  bool _hasNewerContentEdit(String messageId, int startOrdinal) =>
      (_ctx.mutations.localMutations[messageId] ?? const <LocalMutation>[]).any(
        (LocalMutation op) =>
            op.kind == LocalMutationKind.editContent &&
            op.startOrdinal > startOrdinal,
      );

  void _revertOptimisticEdit({
    required String messageId,
    required Message? original,
    required int mutationOrdinal,
    required String editedContent,
  }) {
    _ctx.mutations.withdrawLocalMutation(messageId, mutationOrdinal);
    if (original == null ||
        state.channelId != original.channelId ||
        _hasNewerContentEdit(messageId, mutationOrdinal)) {
      return;
    }
    final Message? current = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    if (current == null || current.content != editedContent) {
      return;
    }
    state = state.copyWith(
      write: (
        messages: _ctx.replaceById(
          state.messages,
          current.copyWith(
            content: original.content,
            editedTimestamp: original.editedTimestamp,
          ),
        )!,
        origin: MessagesOrigin.localMutation,
      ),
    );
  }

  Future<void> applyComposerReplace({
    required String source,
    required String replacement,
    required bool global,
  }) async {
    final String? currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null || currentUserId.isEmpty) {
      return;
    }
    Message? target;
    for (int i = state.messages.length - 1; i >= 0; i--) {
      final Message candidate = state.messages[i];
      if (candidate.authorId != currentUserId) {
        continue;
      }
      if (candidate.deliveryState != MessageDeliveryState.sent) {
        continue;
      }
      if (candidate.type != messageTypeDefault &&
          candidate.type != messageTypeReply) {
        continue;
      }
      target = candidate;
      break;
    }
    if (target == null) {
      return;
    }
    final String newContent = executeReplace(
      target.content,
      ComposerReplaceCommand(
        source: source,
        replacement: replacement,
        global: global,
      ),
    );
    if (newContent == target.content) {
      return;
    }
    try {
      final Message updatedMessage = await ref
          .read(messageRepositoryProvider)
          .editMessage(
            channelId: target.channelId,
            messageId: target.id,
            content: newContent,
          );
      final List<Message>? nextMessages = _ctx.replaceById(
        state.messages,
        updatedMessage,
      );
      state = state.copyWith(
        write: (
          messages: nextMessages ?? state.messages,
          origin: MessagesOrigin.localMutation,
        ),
        errorMessage: null,
      );
    } on Exception catch (e) {
      debugPrint('[ChatViewModel] Failed to apply replace command: $e');
      unawaited(showApiErrorFromRoot(ApiErrorAction.editMessage, e));
    }
  }

  Future<bool> reactWithShorthand(ReactionShorthandEmoji reaction) async {
    Message? target = state.replyingTo;
    if (target == null) {
      for (final Message message in state.messages.reversed) {
        if (message.deliveryState == MessageDeliveryState.sent &&
            !message.isClientSystemMessage &&
            !message.isLocalStageLine) {
          target = message;
          break;
        }
      }
    }
    if (target == null) {
      return false;
    }
    if (state.replyingTo != null) {
      _ctx.navigation.cancelReply();
    }
    final bool alreadyReacted = target.reactions.any(
      (Reaction r) =>
          r.hasReacted &&
          r.emoji == reaction.emoji &&
          r.emojiId == reaction.emojiId,
    );
    if (!alreadyReacted) {
      await toggleReaction(
        target.id,
        reaction.emoji,
        emojiId: reaction.emojiId,
        animated: reaction.animated,
      );
    }
    return true;
  }

  Future<void> toggleReaction(
    String messageId,
    String emoji, {
    String? emojiId,
    bool animated = false,
  }) async {
    final msgIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (msgIndex == -1) {
      return;
    }

    final msg = state.messages[msgIndex];
    final String channelId = msg.channelId;
    if (channelId.isEmpty) {
      return;
    }
    final bool meshMessage = _isMeshMessageMutation(msg);
    final bool localOnly = meshMessage || _isLocalOnlyReactionTarget(msg);
    final previousReactions = msg.reactions;
    final existingIdx = msg.reactions.indexWhere(
      (r) => r.emoji == emoji && r.emojiId == emojiId,
    );
    final hasReacted =
        existingIdx != -1 && msg.reactions[existingIdx].hasReacted;
    if (!hasReacted) {
      unawaited(
        ref
            .read(sentExpressionUsageProvider)
            .recordReaction(name: emoji, emojiId: emojiId),
      );
    }

    final updatedReactions = List<Reaction>.from(msg.reactions);
    if (hasReacted) {
      final old = updatedReactions[existingIdx];
      if (old.count <= 1) {
        updatedReactions.removeAt(existingIdx);
      } else {
        updatedReactions[existingIdx] = Reaction(
          emoji: emoji,
          emojiId: emojiId,
          animated: animated,
          count: old.count - 1,
        );
      }
    } else if (existingIdx != -1) {
      final old = updatedReactions[existingIdx];
      updatedReactions[existingIdx] = Reaction(
        emoji: emoji,
        emojiId: emojiId,
        animated: animated,
        count: old.count + 1,
        hasReacted: true,
      );
    } else {
      updatedReactions.add(
        Reaction(
          emoji: emoji,
          emojiId: emojiId,
          animated: animated,
          count: 1,
          hasReacted: true,
        ),
      );
    }

    final updatedMessages = List<Message>.from(state.messages);
    updatedMessages[msgIndex] = msg.copyWith(reactions: updatedReactions);
    state = state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.localMutation),
    );
    unawaited(
      ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateReactions(
            msg.channelId,
            messageId,
            jsonEncode(updatedReactions.map((r) => r.toJson()).toList()),
          ),
    );

    final reaction = Reaction(
      emoji: emoji,
      emojiId: emojiId,
      animated: animated,
      count: 0,
    );
    final ApiErrorAction errorAction = hasReacted
        ? ApiErrorAction.removeReaction
        : ApiErrorAction.addReaction;

    if (localOnly) {
      if (!meshMessage) {
        return;
      }
      try {
        await _sendMeshReactionMutation(
          channelId: channelId,
          messageId: messageId,
          action: hasReacted ? 'remove' : 'add',
          emoji: emoji,
          emojiId: emojiId,
          animated: animated,
        );
      } on Exception catch (e, st) {
        talker.error('[ChatViewModel] Mesh reaction failed', e, st);
        _restoreMessageReactions(messageId, previousReactions);
        if (e is MeshOfflineQueueException) {
          _showMeshQueueLimitToast();
        } else {
          unawaited(showApiErrorFromRoot(errorAction, e));
        }
      }
      return;
    }

    try {
      final repo = ref.read(messageRepositoryProvider);
      if (hasReacted) {
        await repo.removeReaction(
          channelId: channelId,
          messageId: messageId,
          emoji: reaction.apiParam,
        );
      } else {
        await repo.addReaction(
          channelId: channelId,
          messageId: messageId,
          emoji: reaction.apiParam,
        );
      }
    } on Exception catch (e) {
      talker.error('[ChatViewModel] Reaction failed', e);
      _restoreMessageReactions(messageId, previousReactions);
      unawaited(showApiErrorFromRoot(errorAction, e));
    }
  }

  Future<void> sendDeferredReactionsAfterDelivery({
    required Message previous,
    required Message delivered,
  }) async {
    final bool meshDelivered = _isMeshMessageMutation(delivered);
    if (delivered.deliveryState == MessageDeliveryState.mesh) {
      if (!meshDelivered) {
        return;
      }
    } else if (delivered.deliveryState != MessageDeliveryState.sent ||
        meshDelivered) {
      return;
    }
    for (final Reaction reaction in previous.reactions) {
      if (!reaction.hasReacted) {
        continue;
      }
      final int index = state.messages.indexWhere(
        (Message message) => message.id == delivered.id,
      );
      if (index == -1) {
        return;
      }
      final Message current = state.messages[index];
      if (meshDelivered) {
        try {
          await _sendMeshReactionMutation(
            channelId: current.channelId,
            messageId: current.id,
            action: 'add',
            emoji: reaction.emoji,
            emojiId: reaction.emojiId,
            animated: reaction.animated,
          );
        } on Exception catch (e, st) {
          talker.error('[ChatViewModel] Mesh deferred reaction failed', e, st);
          if (e is MeshOfflineQueueException) {
            _showMeshQueueLimitToast();
          } else {
            unawaited(showApiErrorFromRoot(ApiErrorAction.addReaction, e));
          }
        }
        continue;
      }
      final bool alreadyApplied = current.reactions.any(
        (Reaction existing) =>
            existing.emoji == reaction.emoji &&
            existing.emojiId == reaction.emojiId &&
            existing.hasReacted,
      );
      if (alreadyApplied) {
        continue;
      }
      await toggleReaction(
        current.id,
        reaction.emoji,
        emojiId: reaction.emojiId,
        animated: reaction.animated,
      );
    }
  }

  void _restoreMessageReactions(String messageId, List<Reaction> reactions) {
    final int rollbackIndex = state.messages.indexWhere(
      (Message m) => m.id == messageId,
    );
    if (rollbackIndex == -1) {
      return;
    }
    final List<Message> rollback = List<Message>.from(state.messages);
    final String channelId = rollback[rollbackIndex].channelId;
    rollback[rollbackIndex] = rollback[rollbackIndex].copyWith(
      reactions: reactions,
    );
    state = state.copyWith(
      write: (messages: rollback, origin: MessagesOrigin.localMutation),
    );
    unawaited(
      ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateReactions(
            channelId,
            messageId,
            jsonEncode(reactions.map((Reaction r) => r.toJson()).toList()),
          ),
    );
  }

  Future<void> removeAllReactionsOnMessage(String messageId) async {
    final msgIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (msgIndex == -1) {
      return;
    }
    final msg = state.messages[msgIndex];
    if (msg.reactions.isEmpty) {
      return;
    }
    final String channelId = msg.channelId;
    if (channelId.isEmpty) {
      return;
    }
    final bool meshMessage = _isMeshMessageMutation(msg);
    final bool localOnly = meshMessage || _isLocalOnlyReactionTarget(msg);
    final previousReactions = msg.reactions;
    final updatedMessages = List<Message>.from(state.messages);
    updatedMessages[msgIndex] = msg.copyWith(reactions: const <Reaction>[]);
    state = state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.localMutation),
    );
    unawaited(
      ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateReactions(channelId, messageId, '[]'),
    );
    if (localOnly) {
      if (!meshMessage) {
        return;
      }
      try {
        await _sendMeshReactionMutation(
          channelId: channelId,
          messageId: messageId,
          action: 'clear',
        );
      } on Exception catch (e, st) {
        talker.error('[ChatViewModel] Mesh removeAllReactions failed', e, st);
        _restoreMessageReactions(messageId, previousReactions);
        if (e is MeshOfflineQueueException) {
          _showMeshQueueLimitToast();
        }
      }
      return;
    }
    try {
      await ref
          .read(messageRepositoryProvider)
          .removeAllReactions(channelId: channelId, messageId: messageId);
    } on Exception catch (e, st) {
      talker.error('[ChatViewModel] removeAllReactions failed', e, st);
      _restoreMessageReactions(messageId, previousReactions);
    }
  }

  Future<void> removeAllReactionsForEmojiOnMessage(
    String messageId,
    String emoji, {
    String? emojiId,
  }) async {
    final int msgIndex = state.messages.indexWhere(
      (Message m) => m.id == messageId,
    );
    if (msgIndex == -1) {
      return;
    }
    final Message msg = state.messages[msgIndex];
    final String channelId = msg.channelId;
    if (channelId.isEmpty) {
      return;
    }
    final List<Reaction> previousReactions = msg.reactions;
    final List<Reaction> updatedReactions = <Reaction>[
      for (final Reaction reaction in previousReactions)
        if (reaction.emoji != emoji || reaction.emojiId != emojiId) reaction,
    ];
    if (updatedReactions.length == previousReactions.length) {
      return;
    }
    final List<Message> updatedMessages = List<Message>.from(state.messages);
    updatedMessages[msgIndex] = msg.copyWith(reactions: updatedReactions);
    state = state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.localMutation),
    );
    unawaited(
      ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateReactions(
            channelId,
            messageId,
            jsonEncode(
              updatedReactions.map((Reaction r) => r.toJson()).toList(),
            ),
          ),
    );
    final bool meshMessage = _isMeshMessageMutation(msg);
    final bool localOnly = meshMessage || _isLocalOnlyReactionTarget(msg);
    if (localOnly) {
      if (!meshMessage) {
        return;
      }
      try {
        await _sendMeshReactionMutation(
          channelId: channelId,
          messageId: messageId,
          action: 'remove_emoji',
          emoji: emoji,
          emojiId: emojiId,
        );
      } on Exception catch (e, st) {
        talker.error(
          '[ChatViewModel] Mesh removeAllReactionsForEmoji failed',
          e,
          st,
        );
        _restoreMessageReactions(messageId, previousReactions);
        if (e is MeshOfflineQueueException) {
          _showMeshQueueLimitToast();
        } else {
          unawaited(showApiErrorFromRoot(ApiErrorAction.removeReaction, e));
        }
      }
      return;
    }
    try {
      await ref
          .read(messageRepositoryProvider)
          .removeAllReactionsForEmoji(
            channelId: channelId,
            messageId: messageId,
            emoji: emojiId == null ? emoji : '$emoji:$emojiId',
          );
    } on Exception catch (e, st) {
      talker.error('[ChatViewModel] removeAllReactionsForEmoji failed', e, st);
      _restoreMessageReactions(messageId, previousReactions);
      unawaited(showApiErrorFromRoot(ApiErrorAction.removeReaction, e));
    }
  }

  void reset() {
    _pendingDeleteFutures.clear();
  }
}

class _AttachmentOp {
  _AttachmentOp({
    required this.kind,
    required this.attachmentId,
    this.description,
    this.deleteLocalFiles = false,
  });

  final LocalMutationKind kind;
  final String attachmentId;
  final String? description;
  final bool deleteLocalFiles;
  final Completer<void> done = Completer<void>();

  int overlayOrdinal = 0;
}
