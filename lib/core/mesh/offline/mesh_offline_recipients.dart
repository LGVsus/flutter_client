import 'dart:convert';

import 'package:fluxer_app/core/database/fluxer_database.dart' as db;

Future<List<String>> resolveMeshRecipientUserIds(
  db.FluxerDatabase database, {
  required String channelId,
  required String currentUserId,
}) async {
  final db.DmChannel? dm = await database.dmChannelDao.getDmChannelById(
    channelId,
  );
  if (dm != null) {
    final Set<String> recipients = <String>{dm.recipientId};
    try {
      final Object? decoded = jsonDecode(dm.recipientIds);
      if (decoded is List<Object?>) {
        for (final Object? item in decoded) {
          if (item is String) {
            recipients.add(item);
          }
        }
      }
    } on Object {
    }
    return recipients
        .where((String id) => id.isNotEmpty && id != currentUserId)
        .toList(growable: false);
  }
  final db.Channel? channel = await database.channelDao.getChannelById(
    channelId,
  );
  final String guildId = channel?.guildId ?? '';
  if (guildId.isEmpty) {
    return const <String>[];
  }
  final List<db.Member> members = await database.memberDao.getMembers(guildId);
  final Set<String> recipients = <String>{
    for (final db.Member member in members)
      if (member.userId.isNotEmpty && member.userId != currentUserId)
        member.userId,
  };
  return recipients.toList(growable: false);
}
