import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_recipients.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

const String _kMeshChannelSpacePrefix = 'sp_channel_';
final RegExp _kMeshChannelDigits = RegExp(r'^\d{16,20}$');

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
    final List<String> ids = <String>[
      for (final MeshOfflineQueuedMessage message in messages)
        message.messageId,
    ];
    final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
    final messageDao = database.messageDao;
    if (reason == MeshOfflineQueueRemovalReason.delivered) {
      await messageDao.markQueuedMessagesDelivered(ids);
    } else {
      await messageDao.deleteQueuedMessages(ids);
    }
    if (_disposed) {
      return;
    }
    final ChatViewModel chat = _ref.read(chatViewModelProvider.notifier);
    if (reason == MeshOfflineQueueRemovalReason.delivered) {
      for (final String id in ids) {
        chat.markLocalMessageDelivered(id);
      }
      return;
    }
    final String activeChannelId = _ref.read(chatViewModelProvider).channelId;
    for (final MeshOfflineQueuedMessage message in messages) {
      if (message.channelId == activeChannelId) {
        chat.removeLocalMessage(message.channelId, message.messageId);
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
        await _runtime.ackInboxMessage(
          senderNodeId: opened.senderNodeId,
          messageId: opened.messageId,
        );
      } on FormatException catch (error) {
        talker.warning(
          '[FluxerMesh] Ignoring malformed inbox message '
          '${opened.messageId}: $error',
        );
        await _ack(opened);
      } on Object catch (error, stackTrace) {
        talker.warning(
          '[FluxerMesh] Inbox message apply failed ${opened.messageId}',
          error,
          stackTrace,
        );
      }
    }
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
    if (opened.kind != 'message') {
      return;
    }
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
    if (contentRaw.trim().isEmpty && attachments.isEmpty) {
      throw const FormatException('Missing mesh message content');
    }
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
    final int authorFlags =
        authorFlagsRaw is int && authorFlagsRaw >= 0 ? authorFlagsRaw : 0;
    final Object? flagsRaw = decoded['flags'];
    final int flags = flagsRaw is int && flagsRaw >= 0 ? flagsRaw : 0;
    final DateTime createdAt = DateTime.tryParse(opened.createdAt) ??
        (throw const FormatException('Invalid mesh message timestamp'));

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
      timestamp: createdAt,
      replyToId: replyToId,
      messageReference: messageReference,
      type: messageReference == null ? messageTypeDefault : messageTypeReply,
      flags: flags,
      deliveryState: MessageDeliveryState.mesh,
    );

    await _ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .upsertMessage(message.toCompanion());
    if (_ref.read(chatViewModelProvider).channelId == channelId) {
      _ref.read(chatViewModelProvider.notifier).insertLocalMessage(message);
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
