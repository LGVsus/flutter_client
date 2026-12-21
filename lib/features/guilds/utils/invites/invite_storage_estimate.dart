import 'dart:math' as math;

const int kInviteStorageAverageEmojiBytes = 64 * 1024;
const int kInviteStorageAverageStickerBytes = 256 * 1024;
const int kInviteStorageMessagesPerChannel = 50;
const int kInviteStorageAverageMessageBytes = 1536;

class InviteStorageEstimate {
  const InviteStorageEstimate({
    required this.emojiCount,
    required this.stickerCount,
    required this.channelCount,
    required this.expressionBytes,
    required this.messageHistoryBytes,
  });

  final int emojiCount;
  final int stickerCount;
  final int channelCount;
  final int expressionBytes;
  final int messageHistoryBytes;

  bool get hasExpressions => emojiCount > 0 || stickerCount > 0;

  int get totalBytes => expressionBytes + messageHistoryBytes;
}

InviteStorageEstimate estimateGuildInviteStorage({
  required int emojiCount,
  required int stickerCount,
  required int textChannelCount,
}) {
  final int safeEmojiCount = math.max(0, emojiCount);
  final int safeStickerCount = math.max(0, stickerCount);
  final int channels = math.max(1, textChannelCount);
  final int expressionBytes =
      safeEmojiCount * kInviteStorageAverageEmojiBytes +
      safeStickerCount * kInviteStorageAverageStickerBytes;
  final int messageHistoryBytes =
      channels *
      kInviteStorageMessagesPerChannel *
      kInviteStorageAverageMessageBytes;
  return InviteStorageEstimate(
    emojiCount: safeEmojiCount,
    stickerCount: safeStickerCount,
    channelCount: channels,
    expressionBytes: expressionBytes,
    messageHistoryBytes: messageHistoryBytes,
  );
}

InviteStorageEstimate estimateGroupDmInviteStorage() {
  return const InviteStorageEstimate(
    emojiCount: 0,
    stickerCount: 0,
    channelCount: 1,
    expressionBytes: 0,
    messageHistoryBytes:
        kInviteStorageMessagesPerChannel * kInviteStorageAverageMessageBytes,
  );
}
