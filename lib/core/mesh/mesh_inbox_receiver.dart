import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/gateway/channel_last_message_index.dart';
import 'package:fluxer_app/core/mesh/mesh_message_tail.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_controller.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_state.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_recipients.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/app/ui_lifecycle_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/gateway/performance_providers.dart';
import 'package:fluxer_app/core/push/android/local_notifications.dart';
import 'package:fluxer_app/core/push/push_message.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/core/utils/message_mention_resolver.dart';
import 'package:fluxer_app/features/channels/data/read_state_repository.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/channels/data/read_state_write_batcher.dart';
import 'package:fluxer_app/features/channels/data/unread_settings_resolver.dart';
import 'package:fluxer_app/features/channels/providers/read_state_repository_provider.dart';
import 'package:fluxer_app/features/channels/providers/read_state_write_batcher_provider.dart';
import 'package:fluxer_app/features/chat/data/reaction_delta_utils.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_poll.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/utils/messages/accessibility_summary.dart';
import 'package:fluxer_app/features/dm/domain/channel_types.dart';
import 'package:fluxer_app/features/notifications/providers/mention_filters_provider.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_dart/gateway.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

const String _kMeshChannelSpacePrefix = 'sp_channel_';
final RegExp _kMeshChannelDigits = RegExp(r'^\d{16,20}$');
final RegExp _kCentralMirrorSpaceDigits = RegExp(r'^0\d{19}$');

bool _isCentralMirrorSpaceId(String spaceId) {
  if (!spaceId.startsWith(_kMeshChannelSpacePrefix)) {
    return false;
  }
  final String raw = spaceId.substring(_kMeshChannelSpacePrefix.length);
  return _kCentralMirrorSpaceDigits.hasMatch(raw);
}

final Provider<MeshInboxReceiver> meshInboxReceiverProvider =
    Provider<MeshInboxReceiver>((Ref ref) {
      final MeshInboxReceiver receiver = MeshInboxReceiver(ref);
      ref.onDispose(receiver.dispose);
      return receiver;
    });

class MeshInboxReceiver {
  MeshInboxReceiver(this._ref) : _runtime = _ref.read(meshRuntimeProvider) {
    _runtime.setInboxMessageHandler(_handleInboxMessages);
    _runtime.setOfflineRecipientResolver(_resolveOfflineRecipients);
    _runtime.setOfflineMessageRemovedHandler(_handleOfflineMessagesRemoved);
  }

  final Ref _ref;
  final MeshRuntime _runtime;
  bool _disposed = false;

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _runtime.setInboxMessageHandler(null);
    _runtime.setOfflineRecipientResolver(null);
    _runtime.setOfflineMessageRemovedHandler(null);
  }

  ChannelLastMessageIndex? _channelLastMessageIndex() {
    final String? userId = accountUserIdOrNull(_ref);
    return userId == null
        ? null
        : _ref.read(channelLastMessageIndexProvider(userId));
  }

  Future<List<String>> _resolveOfflineRecipients(String channelId) async {
    final String? userId = accountUserIdOrNull(_ref);
    if (userId == null || userId.trim().isEmpty) {
      return const <String>[];
    }
    return resolveMeshRecipientUserIds(
      _ref.read(fluxerDatabaseProvider),
      channelId: channelId,
      currentUserId: userId,
    );
  }

  Future<void> _handleOfflineMessagesRemoved(
    List<MeshOfflineQueuedMessage> messages,
    MeshOfflineQueueRemovalReason reason,
  ) async {
    if (_disposed || messages.isEmpty) {
      return;
    }
    final List<MeshOfflineQueuedMessage> messageEvents =
        <MeshOfflineQueuedMessage>[
          for (final MeshOfflineQueuedMessage message in messages)
            if (message.kind == 'message') message,
        ];
    if (messageEvents.isEmpty) {
      return;
    }
    final List<MeshOfflineQueuedMessage> centralMirrors =
        <MeshOfflineQueuedMessage>[
          for (final MeshOfflineQueuedMessage message in messageEvents)
            if (_isCentralMirrorSpaceId(message.spaceId)) message,
        ];
    final List<MeshOfflineQueuedMessage> regularEvents =
        <MeshOfflineQueuedMessage>[
          for (final MeshOfflineQueuedMessage message in messageEvents)
            if (!_isCentralMirrorSpaceId(message.spaceId)) message,
        ];
    if (centralMirrors.isNotEmpty) {
      await _handleCentralMirrorRemoved(centralMirrors, reason);
    }
    if (regularEvents.isEmpty || _disposed) {
      return;
    }
    final List<String> ids = <String>[
      for (final MeshOfflineQueuedMessage message in regularEvents)
        message.messageId,
    ];
    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final messageDao = database.messageDao;
    if (reason == MeshOfflineQueueRemovalReason.delivered) {
      await messageDao.markQueuedMessagesDelivered(ids);
      final ChannelLastMessageIndex? index = _channelLastMessageIndex();
      for (final MeshOfflineQueuedMessage queued in regularEvents) {
        final db.Message? stored = await messageDao.getMessage(
          queued.channelId,
          queued.messageId,
        );
        if (stored == null) {
          continue;
        }
        await publishMeshMessageTail(
          database,
          message: Message.fromRow(stored),
          channelLastMessageIndex: index,
        );
      }
    } else {
      await messageDao.deleteQueuedMessages(ids);
    }
    if (_disposed) {
      return;
    }
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    if (reason == MeshOfflineQueueRemovalReason.delivered) {
      final String activeChannelId = _ref.read(chatViewModelProvider).channelId;
      for (final MeshOfflineQueuedMessage message in regularEvents) {
        chat.markLocalMessageDelivered(message.messageId);
        if (message.channelId != activeChannelId) {
          await _ref
              .read(readStateRepositoryProvider)
              .ackUpTo(message.channelId, message.messageId);
        }
      }
      return;
    }
    final String activeChannelId = _ref.read(chatViewModelProvider).channelId;
    for (final MeshOfflineQueuedMessage message in regularEvents) {
      if (message.channelId == activeChannelId) {
        chat.removeLocalMessage(message.channelId, message.messageId);
      }
    }
  }

  Future<void> _handleCentralMirrorRemoved(
    List<MeshOfflineQueuedMessage> messages,
    MeshOfflineQueueRemovalReason reason,
  ) async {
    if (reason != MeshOfflineQueueRemovalReason.expired) {
      return;
    }
    final activeChannelId = _ref.read(chatViewModelProvider).channelId;
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    for (final MeshOfflineQueuedMessage message in messages) {
      try {
        await _ref
            .read(messageRepositoryProvider)
            .deleteMessage(
              channelId: message.channelId,
              messageId: message.messageId,
            );
        if (!_disposed && message.channelId == activeChannelId) {
          chat.removeLocalMessage(message.channelId, message.messageId);
        }
      } on Object catch (error, st) {
        talker.warning(
          '[FluxerMesh] Failed to delete expired central mirror '
          'messageId=${message.messageId}',
          error,
          st,
        );
      }
    }
  }

  Future<void> _handleInboxMessages(
    List<MeshOpenedInboxMessage> messages,
  ) async {
    for (final MeshOpenedInboxMessage opened in messages) {
      if (_disposed) {
        return;
      }
      try {
        await _apply(opened);
        _clearMissingMessageAfterApply(opened);
        await _runtime.ackInboxMessage(
          senderNodeId: opened.senderNodeId,
          messageId: opened.messageId,
        );
      } on FormatException catch (error) {
        talker.warning(
          '[FluxerMesh] Ignoring malformed inbox message '
          '${opened.messageId}: $error',
        );
        unawaited(_markInboxApplyFailure(opened));
        await _ack(opened);
      } on Object catch (error, stackTrace) {
        talker.warning(
          '[FluxerMesh] Inbox message apply failed ${opened.messageId}',
          error,
          stackTrace,
        );
        unawaited(_markInboxApplyFailure(opened));
      }
    }
  }

  void _clearMissingMessageAfterApply(MeshOpenedInboxMessage opened) {
    if (opened.kind != 'message' || _isCentralMirrorSpaceId(opened.spaceId)) {
      return;
    }
    final String? channelId = _channelIdFromSpaceId(opened.spaceId);
    if (channelId == null) {
      return;
    }
    _ref
        .read(meshSyncControllerProvider.notifier)
        .removeMissingMessage(
          channelId: channelId,
          messageId: opened.messageId,
        );
  }

  Future<void> _markInboxApplyFailure(MeshOpenedInboxMessage opened) async {
    if (_isCentralMirrorSpaceId(opened.spaceId)) {
      return;
    }
    final String? channelId = _channelIdFromSpaceId(opened.spaceId);
    if (channelId == null) {
      return;
    }
    try {
      final MeshSyncScope? scope = await _meshScopeForChannel(channelId);
      if (scope == null) {
        return;
      }
      final MeshSyncController sync = _ref.read(
        meshSyncControllerProvider.notifier,
      );
      sync.markDesynced(scope, channelId: channelId);
      if (opened.kind != 'message') {
        return;
      }
      String? authorId;
      String? authorName;
      try {
        final Object? decoded = jsonDecode(opened.bodyJson);
        if (decoded is Map<Object?, Object?>) {
          final Object? authorRaw = decoded['author'];
          if (authorRaw is Map<Object?, Object?>) {
            final Object? id = authorRaw['id'];
            if (id is String && id.isNotEmpty) {
              authorId = id;
            }
            final Map<String, dynamic> author = <String, dynamic>{
              for (final MapEntry<Object?, Object?> entry in authorRaw.entries)
                if (entry.key is String) entry.key! as String: entry.value,
            };
            final String name = resolveMessageAuthorNameFromJson(author);
            if (name.isNotEmpty) {
              authorName = name;
            }
          }
        }
      } on Object {}
      sync.recordMissingMessage(
        MeshMissingMessage(
          id: opened.messageId,
          channelId: channelId,
          timestamp:
              DateTime.tryParse(opened.createdAt)?.toUtc() ??
              DateTime.now().toUtc(),
          authorId: authorId,
          authorName: authorName,
        ),
      );
    } on Object catch (error, stackTrace) {
      talker.warning(
        '[FluxerMesh] Failed to record missing message ${opened.messageId}',
        error,
        stackTrace,
      );
    }
  }

  Future<MeshSyncScope?> _meshScopeForChannel(String channelId) async {
    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final db.DmChannel? dm = await database.dmChannelDao.getDmChannelById(
      channelId,
    );
    if (dm != null) {
      return isDmGroupType(dm.type) ? MeshSyncScope.groupDm(channelId) : null;
    }
    final db.Channel? channel = await database.channelDao.getChannelById(
      channelId,
    );
    if (channel == null || channel.guildId.isEmpty) {
      return null;
    }
    return MeshSyncScope.guild(channel.guildId);
  }

  Future<void> _ack(MeshOpenedInboxMessage opened) async {
    try {
      await _runtime.ackInboxMessage(
        senderNodeId: opened.senderNodeId,
        messageId: opened.messageId,
      );
    } on Object catch (error, stackTrace) {
      talker.warning(
        '[FluxerMesh] Inbox message ack failed ${opened.messageId}',
        error,
        stackTrace,
      );
    }
  }

  Future<void> _apply(MeshOpenedInboxMessage opened) async {
    switch (opened.kind) {
      case 'message':
        await _applyMessage(opened);
      case 'message_edit':
        await _applyMessageEdit(opened);
      case 'message_delete':
        await _applyMessageDelete(opened);
      case 'message_reaction':
        await _applyMessageReaction(opened);
    }
  }

  Future<void> _applyMessage(MeshOpenedInboxMessage opened) async {
    final String? channelId = _channelIdFromSpaceId(opened.spaceId);
    if (channelId == null) {
      throw const FormatException('Invalid mesh channel space id');
    }
    final Object? decoded = jsonDecode(opened.bodyJson);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid mesh message body');
    }
    final Object? contentRaw = decoded['content'];
    if (contentRaw is! String) {
      throw const FormatException('Invalid mesh message content');
    }
    final List<Attachment> attachments = _parseAttachments(
      decoded['attachments'],
    );
    final List<MessageSticker> stickers = _parseStickers(
      decoded['stickers'],
      decoded['sticker_ids'],
    );
    final Object? authorRaw = decoded['author'];
    if (authorRaw is! Map<Object?, Object?>) {
      throw const FormatException('Missing mesh message author');
    }
    final Map<String, dynamic> author = <String, dynamic>{};
    for (final MapEntry<Object?, Object?> entry in authorRaw.entries) {
      if (entry.key is! String) {
        throw const FormatException('Invalid mesh author key');
      }
      author[entry.key! as String] = entry.value;
    }
    final Object? authorId = author['id'];
    if (authorId is! String || authorId.isEmpty) {
      throw const FormatException('Invalid mesh author id');
    }
    final Object? username = author['username'];
    if (username is! String) {
      throw const FormatException('Invalid mesh author username');
    }
    final Object? globalName = author['global_name'];
    if (globalName != null && globalName is! String) {
      throw const FormatException('Invalid mesh author display name');
    }
    final Object? avatar = author['avatar'];
    if (avatar != null && avatar is! String) {
      throw const FormatException('Invalid mesh author avatar');
    }
    final Object? avatarColor = author['avatar_color'];
    if (avatarColor != null && avatarColor is! int) {
      throw const FormatException('Invalid mesh author avatar color');
    }
    final Object? bot = author['bot'];
    if (bot != null && bot is! bool) {
      throw const FormatException('Invalid mesh author bot flag');
    }
    final Object? system = author['system'];
    if (system != null && system is! bool) {
      throw const FormatException('Invalid mesh author system flag');
    }
    final Object? authorFlagsRaw = author['flags'];
    final int authorFlags = authorFlagsRaw is int && authorFlagsRaw >= 0
        ? authorFlagsRaw
        : 0;
    final Object? flagsRaw = decoded['flags'];
    final int flags = flagsRaw is int && flagsRaw >= 0 ? flagsRaw : 0;
    final DateTime createdAt =
        DateTime.tryParse(opened.createdAt) ??
        (throw const FormatException('Invalid mesh message timestamp'));
    final MessagePoll? poll = _parsePoll(decoded['poll']);
    if (contentRaw.trim().isEmpty &&
        attachments.isEmpty &&
        stickers.isEmpty &&
        poll == null) {
      throw const FormatException('Missing mesh message content');
    }

    MessageReference? messageReference;
    String? replyToId;
    final Object? referenceRaw = decoded['message_reference'];
    if (referenceRaw != null) {
      if (referenceRaw is! Map<Object?, Object?>) {
        throw const FormatException('Invalid mesh message reference');
      }
      final Map<String, dynamic> reference = <String, dynamic>{};
      for (final MapEntry<Object?, Object?> entry in referenceRaw.entries) {
        if (entry.key is! String) {
          throw const FormatException('Invalid mesh reference key');
        }
        reference[entry.key! as String] = entry.value;
      }
      final Object? refChannelId = reference['channel_id'];
      final Object? refMessageId = reference['message_id'];
      final Object? refGuildId = reference['guild_id'];
      final Object? refType = reference['type'];
      if (refChannelId is String &&
          (refMessageId == null || refMessageId is String) &&
          (refGuildId == null || refGuildId is String) &&
          (refType == null || refType is int)) {
        final MessageReference parsed = MessageReference.fromJson(reference);
        messageReference = parsed;
        replyToId = parsed.messageId;
      } else {
        throw const FormatException('Invalid mesh message reference fields');
      }
    }

    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final String? currentUserId = accountUserIdOrNull(_ref);
    final parsedMentions = parseMessageMentionsFromContent(contentRaw);
    final Object? replyMentionRaw = decoded['reply_mention'];
    final Object? replyMentionAuthorRaw = decoded['reply_mention_author_id'];
    final String? replyMentionAuthorId =
        replyToId != null &&
            replyMentionRaw == true &&
            replyMentionAuthorRaw is String &&
            replyMentionAuthorRaw.isNotEmpty
        ? replyMentionAuthorRaw
        : null;
    final Set<String> mentionedUserIds = <String>{
      ...parsedMentions.userIds,
      if (replyMentionAuthorId != null) replyMentionAuthorId,
    };
    final bool mentionsCurrentUser = await resolveMessageMentionsUser(
      database,
      currentUserId: currentUserId,
      channelId: channelId,
      authorId: authorId,
      mentionedUserIds: mentionedUserIds.toList(growable: false),
      mentionEveryone: parsedMentions.mentionEveryone,
      mentionRoleIds: parsedMentions.roleIds,
    );
    final int messageType = messageReference == null
        ? messageTypeDefault
        : messageTypeReply;
    final bool isOwn = countsAsOwnMessage(
      authorId: authorId,
      type: messageType,
      currentUserId: currentUserId,
    );
    final bool isMentioned = mentionsCurrentUser;
    final Message message = Message(
      id: opened.messageId,
      channelId: channelId,
      authorId: authorId,
      authorName: resolveMessageAuthorNameFromJson(author),
      authorAvatar: avatar as String?,
      authorAvatarColor: avatarColor as int?,
      authorIsBot: bot as bool? ?? false,
      authorIsSystem: system as bool? ?? false,
      authorPublicFlags: authorFlags,
      content: contentRaw,
      attachments: attachments,
      stickers: stickers,
      poll: poll,
      timestamp: createdAt,
      replyToId: replyToId,
      messageReference: messageReference,
      type: messageType,
      flags: flags,
      deliveryState: MessageDeliveryState.mesh,
      isMentioned: isMentioned,
      mentionEveryone: parsedMentions.mentionEveryone,
      mentionedUserIds: mentionedUserIds.toList(growable: false),
      mentionRoles: parsedMentions.roleIds,
    );

    await database.messageDao.upsertMessage(message.toCompanion());
    await publishMeshMessageTail(
      database,
      message: message,
      channelLastMessageIndex: _channelLastMessageIndex(),
    );
    if (_disposed) {
      return;
    }
    final db.Channel? channel = await database.channelDao.getChannelById(
      channelId,
    );
    final bool isDm = channel == null || channel.guildId.isEmpty;
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    final bool isActiveChannel =
        _ref.read(chatViewModelProvider).channelId == channelId;
    if (!isOwn) {
      final ReadStateWriteBatcher batcher = _ref.read(
        readStateWriteBatcherProvider,
      );
      final ReadStateAckCursor cursor = await batcher.ensureCursor(channelId);
      final bool shouldMention = isDm
          ? !await _isDmMuted(database, channelId)
          : isMentioned;
      final String? seedAckCandidate = cursor.lastMessageId == null && !isDm
          ? snowflakeAtPreviousMillisecond(message.id)
          : null;
      batcher.enqueueUnread(
        channelId: channelId,
        messageId: message.id,
        shouldMention: shouldMention,
        isDm: isDm,
        seedAckCandidate: seedAckCandidate,
      );
      if (isMentioned && !isDm) {
        final filters = _ref.read(mentionFiltersPreferencesProvider);
        if (filters.includes(
          inGuild: true,
          mentionsEveryone: parsedMentions.mentionEveryone,
          mentionsRoles: parsedMentions.roleIds.isNotEmpty,
        )) {
          _ref
              .read(mentionFeedWriteBatcherProvider)
              .enqueue(messageId: message.id, channelId: channelId);
        }
      }
    }
    if (isActiveChannel) {
      chat.insertLocalMessage(message);
    }
    if (isOwn) {
      if (isActiveChannel) {
        unawaited(chat.ackCurrentChannel(force: true));
      } else {
        await _ref
            .read(readStateRepositoryProvider)
            .ackUpTo(channelId, message.id);
      }
    } else if (!_ref.read(appUiForegroundProvider)) {
      unawaited(
        _notifyMeshMessage(
          database: database,
          message: message,
          channel: channel,
          currentUserId: currentUserId,
        ).catchError((Object error, StackTrace stackTrace) {
          talker.warning(
            '[FluxerMesh] Failed to show mesh notification: $error',
            error,
            stackTrace,
          );
        }),
      );
    }
  }

  ({
    String channelId,
    String targetId,
    String authorId,
    Map<String, Object?> body,
  })
  _parseMessageMutation(MeshOpenedInboxMessage opened) {
    final String? channelId = _channelIdFromSpaceId(opened.spaceId);
    if (channelId == null) {
      throw const FormatException('Invalid mesh channel space id');
    }
    final Object? decoded = jsonDecode(opened.bodyJson);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid mesh message mutation body');
    }
    final Object? targetRaw = decoded['target_event_id'];
    if (targetRaw is! String || targetRaw.trim().isEmpty) {
      throw const FormatException('Invalid mesh mutation target message');
    }
    final Object? authorRaw = decoded['author'];
    if (authorRaw is! Map<Object?, Object?>) {
      throw const FormatException('Missing mesh mutation author');
    }
    final Object? authorId = authorRaw['id'];
    if (authorId is! String || authorId.isEmpty) {
      throw const FormatException('Invalid mesh mutation author id');
    }
    return (
      channelId: channelId,
      targetId: targetRaw,
      authorId: authorId,
      body: decoded,
    );
  }

  Future<void> _applyMessageEdit(MeshOpenedInboxMessage opened) async {
    final mutation = _parseMessageMutation(opened);
    final Object? contentRaw = mutation.body['content'];
    if (contentRaw is! String) {
      throw const FormatException('Invalid mesh message edit content');
    }
    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final db.Message? stored = await database.messageDao.getMessage(
      mutation.channelId,
      mutation.targetId,
    );
    if (stored == null) {
      return;
    }
    if (stored.authorId != mutation.authorId) {
      throw const FormatException('Mesh edit author mismatch');
    }
    final Message current = Message.fromRow(stored);
    if (contentRaw.trim().isEmpty && current.attachments.isEmpty) {
      throw const FormatException('Missing mesh message edit content');
    }
    final Object? editedAtRaw = mutation.body['edited_at'];
    final DateTime editedAt =
        (editedAtRaw is String ? DateTime.tryParse(editedAtRaw) : null)
            ?.toUtc() ??
        DateTime.now().toUtc();
    final DateTime? existingEditedAt = current.editedTimestamp;
    if (existingEditedAt != null && !editedAt.isAfter(existingEditedAt)) {
      return;
    }
    final int updated = await database.messageDao.updateMeshMessageContent(
      channelId: mutation.channelId,
      messageId: mutation.targetId,
      content: contentRaw,
      editedTimestamp: editedAt,
    );
    if (updated == 0 || _disposed) {
      return;
    }
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    chat.updateLocalMessage(
      current.copyWith(content: contentRaw, editedTimestamp: editedAt),
    );
  }

  Future<void> _applyMessageDelete(MeshOpenedInboxMessage opened) async {
    final mutation = _parseMessageMutation(opened);
    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final db.Message? stored = await database.messageDao.getMessage(
      mutation.channelId,
      mutation.targetId,
    );
    if (stored == null) {
      return;
    }
    if (stored.authorId != mutation.authorId) {
      throw const FormatException('Mesh delete author mismatch');
    }
    final Message deleted = Message.fromRow(stored);
    await database.transaction(() async {
      await database.savedMessageDao.removeSavedMessages(<String>[
        mutation.targetId,
      ]);
      await database.notificationDao.deleteMentionRows(<String>[
        mutation.targetId,
      ]);
      await database.messageDao.deleteMessages(mutation.channelId, <String>[
        mutation.targetId,
      ]);
    });
    if (_disposed) {
      return;
    }
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    chat.removeLocalMessage(mutation.channelId, mutation.targetId);
    final bool deleteLocalFiles = mutation.body['delete_local_files'] == true;
    for (final Attachment attachment in deleted.attachments) {
      if (attachment.id.isEmpty) {
        continue;
      }
      try {
        await _runtime.deleteChatAttachmentLocalFiles(
          channelId: mutation.channelId,
          messageId: mutation.targetId,
          attachmentId: attachment.id,
          deletePublicFiles: deleteLocalFiles,
        );
      } on Object catch (error, stackTrace) {
        talker.warning(
          '[FluxerMesh] Mesh delete attachment cleanup failed',
          error,
          stackTrace,
        );
      }
    }
  }

  Future<void> _applyMessageReaction(MeshOpenedInboxMessage opened) async {
    final mutation = _parseMessageMutation(opened);
    final Object? actionRaw = mutation.body['action'];
    if (actionRaw is! String ||
        !const <String>{
          'add',
          'remove',
          'remove_emoji',
          'clear',
        }.contains(actionRaw)) {
      throw const FormatException('Invalid mesh message reaction action');
    }
    final String action = actionRaw;
    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final db.Message? stored = await database.messageDao.getMessage(
      mutation.channelId,
      mutation.targetId,
    );
    if (stored == null) {
      return;
    }
    final Message current = Message.fromRow(stored);
    final List<Map<String, dynamic>> reactions = <Map<String, dynamic>>[
      for (final Reaction reaction in current.reactions) reaction.toJson(),
    ];
    var changed = false;
    if (action == 'clear') {
      if (reactions.isNotEmpty) {
        reactions.clear();
        changed = true;
      }
    } else {
      final Object? emojiRaw = mutation.body['emoji'];
      if (emojiRaw is! Map<Object?, Object?>) {
        throw const FormatException('Invalid mesh message reaction emoji');
      }
      final Object? nameRaw = emojiRaw['name'];
      if (nameRaw is! String || nameRaw.isEmpty) {
        throw const FormatException('Invalid mesh message reaction emoji name');
      }
      final String emojiName = nameRaw;
      final Object? idRaw = emojiRaw['id'];
      if (idRaw != null && idRaw is! String) {
        throw const FormatException('Invalid mesh message reaction emoji id');
      }
      final String? emojiId = idRaw as String?;
      final Object? animatedRaw = emojiRaw['animated'];
      final bool animated = animatedRaw is bool && animatedRaw;
      if (action == 'remove_emoji') {
        final int before = reactions.length;
        reactions.removeWhere(
          (Map<String, dynamic> reaction) =>
              reaction['emoji'] == emojiName && reaction['emojiId'] == emojiId,
        );
        changed = reactions.length != before;
      } else {
        final String? currentUserId = accountUserIdOrNull(_ref);
        changed = applyMessageReactionDelta(
          reactions,
          ReactionEmoji(name: emojiName, id: emojiId, animated: animated),
          isAdd: action == 'add',
          isCurrentUser:
              currentUserId != null && currentUserId == mutation.authorId,
        );
      }
    }
    if (!changed) {
      return;
    }
    await database.messageDao.updateReactions(
      mutation.channelId,
      mutation.targetId,
      jsonEncode(reactions),
    );
    if (_disposed) {
      return;
    }
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    chat.updateLocalMessage(
      current.copyWith(
        reactions: <Reaction>[
          for (final Map<String, dynamic> reaction in reactions)
            Reaction.fromJson(reaction),
        ],
      ),
    );
  }

  Future<void> _notifyMeshMessage({
    required db.FluxerDatabase database,
    required Message message,
    required db.Channel? channel,
    required String? currentUserId,
  }) async {
    final DateTime now = DateTime.now();
    final bool isDm = channel == null || channel.guildId.isEmpty;
    if (channel != null) {
      final settingsRow = await database.userGuildSettingsDao.getByGuildId(
        isDm ? '@me' : channel.guildId,
      );
      final settingsRowValue = settingsRow;
      final settings = settingsRowValue == null
          ? null
          : decodeUserGuildSettings(settingsRowValue.data);
      if (isGuildOrCategoryOrChannelMuted(
        channel: channel,
        guildSettings: settings,
        now: now,
      )) {
        return;
      }
      final resolved = resolveChannelUnreadSettings(
        channel: channel,
        guildSettings: settings,
        now: now,
      );
      final treatAsMention = message.isMentioned || isDm;
      final allowed = treatAsMention
          ? resolved.allowsMentionUnread
          : resolved.allowsMessageUnread;
      if (!allowed) {
        return;
      }
    }
    final mentionNames = <String, String>{};
    if (message.mentionedUserIds.isNotEmpty) {
      final users = await database.userDao.getUsersByIds(
        message.mentionedUserIds,
      );
      for (final user in users) {
        final globalName = user.globalName?.trim();
        mentionNames[user.id] = (globalName != null && globalName.isNotEmpty)
            ? globalName
            : user.username;
      }
    }
    final l10n = _ref.read(appLocalizationsProvider);
    var plainBody = plainTextFromMessageContent(
      message.content,
      l10n,
      userName: (id) => mentionNames[id],
    ).trim();
    if (plainBody.isEmpty) {
      plainBody = message.attachments.isNotEmpty
          ? message.attachments.first.filename
          : l10n.notificationNewMessageFallback;
    }
    final String body = truncateAccessibilitySummary(plainBody);
    String title = message.authorName;
    if (channel != null && !isDm) {
      final server = await database.guildDao.getServerById(channel.guildId);
      final serverName = server?.name.trim();
      title = (serverName == null || serverName.isEmpty)
          ? '${message.authorName} (#${channel.name})'
          : '${message.authorName} (#${channel.name}, $serverName)';
    }
    final payload = <String, String>{
      'channel_id': message.channelId,
      'message_id': message.id,
      'author_id': message.authorId,
      if (channel != null) 'channel_name': channel.name,
      if (!isDm) 'guild_id': channel.guildId,
      if (currentUserId != null && currentUserId.isNotEmpty)
        'target_user_id': currentUserId,
    };
    await LocalPushNotifications().showPushMessage(
      PushMessage(id: message.id, title: title, body: body, payload: payload),
    );
  }

  Future<bool> _isDmMuted(db.FluxerDatabase database, String channelId) async {
    final settingsRow = await database.userGuildSettingsDao.getByGuildId('@me');
    final settings = settingsRow == null
        ? null
        : decodeUserGuildSettings(settingsRow.data);
    return isChannelOverrideMuted(
      settings?.channelOverrides?[channelId],
      now: DateTime.now(),
    );
  }

  List<MessageSticker> _parseStickers(
    Object? rawStickers,
    Object? rawStickerIds,
  ) {
    final List<MessageSticker> stickers = <MessageSticker>[];
    if (rawStickers != null) {
      if (rawStickers is! List<Object?>) {
        throw const FormatException('Invalid mesh stickers list');
      }
      for (final Object? item in rawStickers) {
        if (item is! Map<Object?, Object?>) {
          throw const FormatException('Invalid mesh sticker entry');
        }
        final Map<String, dynamic> json = <String, dynamic>{};
        for (final MapEntry<Object?, Object?> entry in item.entries) {
          if (entry.key is! String) {
            throw const FormatException('Invalid mesh sticker key');
          }
          json[entry.key! as String] = entry.value;
        }
        final Object? id = json['id'];
        if (id is! String || id.trim().isEmpty) {
          throw const FormatException('Invalid mesh sticker id');
        }
        stickers.add(MessageSticker.fromJson(json));
      }
    }
    if (stickers.isEmpty && rawStickerIds != null) {
      if (rawStickerIds is! List<Object?>) {
        throw const FormatException('Invalid mesh sticker ids list');
      }
      for (final Object? id in rawStickerIds) {
        if (id is! String || id.trim().isEmpty) {
          throw const FormatException('Invalid mesh sticker id');
        }
        stickers.add(MessageSticker(id: id, name: '', animated: false));
      }
    }
    return List<MessageSticker>.unmodifiable(stickers);
  }

  MessagePoll? _parsePoll(Object? raw) {
    if (raw == null) {
      return null;
    }
    if (raw is! Map<Object?, Object?>) {
      throw const FormatException('Invalid mesh poll payload');
    }
    final Map<String, dynamic> json = <String, dynamic>{};
    for (final MapEntry<Object?, Object?> entry in raw.entries) {
      if (entry.key is! String) {
        throw const FormatException('Invalid mesh poll key');
      }
      json[entry.key! as String] = entry.value;
    }
    try {
      return MessagePoll.fromJson(json);
    } on Object {
      throw const FormatException('Invalid mesh poll fields');
    }
  }

  List<Attachment> _parseAttachments(Object? raw) {
    if (raw == null) {
      return const <Attachment>[];
    }
    if (raw is! List<Object?>) {
      throw const FormatException('Invalid mesh attachments list');
    }
    final List<Attachment> attachments = <Attachment>[];
    for (final Object? item in raw) {
      if (item is! Map<Object?, Object?>) {
        throw const FormatException('Invalid mesh attachment entry');
      }
      final Map<String, dynamic> json = <String, dynamic>{};
      for (final MapEntry<Object?, Object?> entry in item.entries) {
        if (entry.key is! String) {
          throw const FormatException('Invalid mesh attachment key');
        }
        json[entry.key! as String] = entry.value;
      }
      final Object? id = json['id'];
      final Object? filename = json['filename'];
      if (id is! String ||
          id.trim().isEmpty ||
          filename is! String ||
          filename.trim().isEmpty) {
        throw const FormatException('Invalid mesh attachment identity');
      }
      final Object? size = json['size'];
      if (size != null && (size is! int || size < 0)) {
        throw const FormatException('Invalid mesh attachment size');
      }
      final Object? width = json['width'];
      if (width != null && (width is! int || width < 0)) {
        throw const FormatException('Invalid mesh attachment width');
      }
      final Object? height = json['height'];
      if (height != null && (height is! int || height < 0)) {
        throw const FormatException('Invalid mesh attachment height');
      }
      final Object? flags = json['flags'];
      if (flags != null && (flags is! int || flags < 0)) {
        throw const FormatException('Invalid mesh attachment flags');
      }
      try {
        attachments.add(Attachment.fromJson(json));
      } on Object {
        throw const FormatException('Invalid mesh attachment fields');
      }
    }
    return List<Attachment>.unmodifiable(attachments);
  }

  String? _channelIdFromSpaceId(String spaceId) {
    if (!spaceId.startsWith(_kMeshChannelSpacePrefix)) {
      return null;
    }
    final String raw = spaceId.substring(_kMeshChannelSpacePrefix.length);
    if (!_kMeshChannelDigits.hasMatch(raw)) {
      return null;
    }
    final String channelId = raw.replaceFirst(RegExp(r'^0+'), '');
    if (channelId.isEmpty || channelId.length > 20) {
      return null;
    }
    return channelId;
  }
}
