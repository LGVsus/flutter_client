import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/gateway/channel_last_message_index.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/data/message_write_batcher.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';

Future<void> publishMeshMessageTail(
  FluxerDatabase database, {
  required Message message,
  ChannelLastMessageIndex? channelLastMessageIndex,
}) async {
  if (message.deliveryState != MessageDeliveryState.mesh) {
    return;
  }
  final String channelId = message.channelId;
  final DmChannel? dm = await database.dmChannelDao.getDmChannelById(channelId);
  String? pointer;
  if (dm != null) {
    pointer = dm.lastMessageId;
    await database.dmChannelDao.updateLastMessage(
      channelId,
      message.id,
      message.content,
      message.authorId,
      message.timestamp,
    );
  } else {
    final Channel? channel = await database.channelDao.getChannelById(
      channelId,
    );
    pointer = channel?.lastMessageId;
    await database.channelDao.advanceLastMessageIdSilently(
      channelId,
      message.id,
    );
  }
  await extendMessageSegmentsWithLiveMessages(
    database,
    channelId: channelId,
    messages: <({String id, String? previousLastMessageId})>[
      (id: message.id, previousLastMessageId: pointer),
    ],
  );
  final String? indexed = channelLastMessageIndex?.lastMessageIdFor(channelId);
  String? latest = pointer;
  if (latest == null || compareSnowflakeIds(message.id, latest) > 0) {
    latest = message.id;
  }
  if (latest != null &&
      (indexed == null || compareSnowflakeIds(latest, indexed) > 0)) {
    channelLastMessageIndex?.applyBatch(<String, String>{channelId: latest});
  }
}
