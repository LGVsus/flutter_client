import 'dart:convert';

import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart' as sdk;

typedef BookmarkItem = sdk.SavedMessageItemResponse;

Map<String, Object?> bookmarkJson(BookmarkItem item) =>
    jsonDecode(jsonEncode(item.toJson())) as Map<String, Object?>;

BookmarkItem bookmarkFromJson(Map<String, Object?> json) =>
    sdk.SavedMessageItemResponse.fromJson(json);

BookmarkItem bookmarkWithName(BookmarkItem item, String? name) =>
    sdk.SavedMessageItemResponse(
      id: item.id,
      kind: item.kind,
      name: name,
      tags: item.tags,
      savedAt: item.savedAt,
      snapshotAt: item.snapshotAt,
      snapshot: item.snapshot,
      snapshotSource: item.snapshotSource,
      source: item.source,
      available: item.available,
      message: item.message,
      origin: item.origin,
      editedSinceSaved: item.editedSinceSaved,
      contentHidden: item.contentHidden,
    );

bool bookmarkHasFiles(BookmarkItem item) =>
    (item.message?.attachments?.length ?? 0) > 0;

Map<String, Object?> _embedWithoutMedia(Map<String, Object?> embed) {
  Map<String, Object?>? withoutIcon(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      ...value.cast<String, Object?>(),
      'icon_url': null,
      'proxy_icon_url': null,
    };
  }

  return <String, Object?>{
    ...embed,
    'html': null,
    'image': null,
    'thumbnail': null,
    'video': null,
    'audio': null,
    'author': withoutIcon(embed['author']),
    'footer': withoutIcon(embed['footer']),
    'children': null,
  };
}

List<Map<String, Object?>> _maps(Object? value) => <Map<String, Object?>>[
  if (value is List)
    for (final Object? entry in value)
      if (entry is Map) entry.cast<String, Object?>(),
];

BookmarkItem bookmarkWithoutLiveParts(BookmarkItem item) {
  if (!item.available) {
    return item;
  }
  final Map<String, Object?> json = bookmarkJson(item)
    ..remove('edited_since_saved')
    ..['available'] = false;
  final Object? rawMessage = json['message'];
  if (rawMessage is Map) {
    final Map<String, Object?> message = rawMessage.cast<String, Object?>();
    json['message'] = <String, Object?>{
      ...message,
      'attachments': <Map<String, Object?>>[
        for (final Map<String, Object?> attachment in _maps(
          message['attachments'],
        ))
          <String, Object?>{
            ...attachment,
            'url': null,
            'proxy_url': null,
            'expires_at': null,
            'expired': null,
          },
      ],
      'embeds': _maps(message['embeds']).map(_embedWithoutMedia).toList(),
      'message_snapshots': <Map<String, Object?>>[
        for (final Map<String, Object?> forward in _maps(
          message['message_snapshots'],
        ))
          <String, Object?>{
            ...forward,
            'attachments': <Map<String, Object?>>[
              for (final Map<String, Object?> attachment in _maps(
                forward['attachments'],
              ))
                <String, Object?>{
                  ...attachment,
                  'url': null,
                  'proxy_url': null,
                },
            ],
            'embeds': _maps(forward['embeds']).map(_embedWithoutMedia).toList(),
          },
      ],
    };
  }
  final Object? origin = json['origin'];
  if (origin is Map) {
    final Map<String, Object?> originJson = origin.cast<String, Object?>();
    final Object? guild = originJson['guild'];
    json['origin'] = <String, Object?>{
      ...originJson,
      'guild': guild is Map
          ? <String, Object?>{...guild.cast<String, Object?>(), 'icon': null}
          : null,
    };
  }
  return bookmarkFromJson(json);
}

BookmarkItem localBookmarkItemFromMessage(
  Message message, {
  String? guildId,
  String? channelName,
  int? channelType,
}) {
  final DateTime savedAt = DateTime.now().toUtc();
  final bool isGuild = guildId != null && guildId.isNotEmpty;
  return bookmarkFromJson(<String, Object?>{
    'id': message.id,
    'kind': 'message',
    'name': null,
    'tags': <String>[],
    'saved_at': savedAt.toIso8601String(),
    'snapshot_at': savedAt.toIso8601String(),
    'snapshot': 'full',
    'snapshot_source': 'save',
    'source': <String, Object?>{
      'type': 'message',
      'guild_id': isGuild ? guildId : null,
      'channel_id': message.channelId,
      'message_id': message.id,
    },
    'available': true,
    'edited_since_saved': false,
    'content_hidden': false,
    'message': <String, Object?>{
      'id': message.id,
      'channel_id': message.channelId,
      'author': <String, Object?>{
        'id': message.authorId,
        'username': message.authorName,
        'discriminator': '0',
        'global_name': null,
        'avatar': message.authorAvatar,
        'avatar_color': message.authorAvatarColor,
        'flags': message.authorPublicFlags,
        'bot': message.authorIsBot,
        'system': message.authorIsSystem,
      },
      'type': message.type,
      'flags': message.flags,
      'content': message.content,
      'timestamp': message.timestamp.toUtc().toIso8601String(),
      if (message.editedTimestamp != null)
        'edited_timestamp': message.editedTimestamp!.toUtc().toIso8601String(),
      'pinned': message.isPinned,
      'mention_everyone': message.mentionEveryone,
      'tts': message.tts,
      'mentions': const <Object?>[],
      'mention_roles': message.mentionRoles,
      'attachments': <Map<String, Object?>>[
        for (final Attachment attachment in message.attachments)
          <String, Object?>{
            'id': attachment.id,
            'filename': attachment.filename,
            'title': attachment.title,
            'description': attachment.description,
            'size': attachment.size ?? 0,
            'width': attachment.width,
            'height': attachment.height,
            'content_type': attachment.contentType,
            'url': attachment.url,
            'proxy_url': attachment.proxyUrl,
            'placeholder': attachment.placeholder,
            'flags': attachment.flags,
            'nsfw': attachment.nsfw,
            'expired': attachment.expired,
            'expires_at': attachment.expiresAt?.toUtc().toIso8601String(),
            'duration': attachment.duration,
            'waveform': attachment.waveform,
            'content_hash': attachment.contentHash,
          },
      ],
      'embeds': const <Object?>[],
      'poll_question': message.poll?.question,
    },
    'origin': <String, Object?>{
      'kind': isGuild ? 'guild' : 'dm',
      'guild': isGuild
          ? <String, Object?>{'id': guildId, 'name': '', 'icon': null}
          : null,
      'channel': <String, Object?>{
        'id': message.channelId,
        'name': channelName,
        'type': channelType ?? (isGuild ? 0 : 1),
      },
      'thread_parent': null,
      'recipients': null,
    },
  });
}
