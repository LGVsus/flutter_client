import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_storage_estimate.dart';

void main() {
  group('estimateGuildInviteStorage', () {
    test('combines expression and initial history estimates', () {
      final InviteStorageEstimate estimate = estimateGuildInviteStorage(
        emojiCount: 10,
        stickerCount: 2,
        textChannelCount: 3,
      );

      expect(estimate.emojiCount, 10);
      expect(estimate.stickerCount, 2);
      expect(estimate.channelCount, 3);
      expect(
        estimate.expressionBytes,
        10 * kInviteStorageAverageEmojiBytes +
            2 * kInviteStorageAverageStickerBytes,
      );
      expect(
        estimate.messageHistoryBytes,
        3 *
            kInviteStorageMessagesPerChannel *
            kInviteStorageAverageMessageBytes,
      );
      expect(estimate.totalBytes, estimate.expressionBytes + estimate.messageHistoryBytes);
      expect(estimate.hasExpressions, isTrue);
    });

    test('uses at least one channel and clamps negative counts', () {
      final InviteStorageEstimate estimate = estimateGuildInviteStorage(
        emojiCount: -1,
        stickerCount: -2,
        textChannelCount: 0,
      );

      expect(estimate.emojiCount, 0);
      expect(estimate.stickerCount, 0);
      expect(estimate.channelCount, 1);
      expect(estimate.expressionBytes, 0);
      expect(estimate.hasExpressions, isFalse);
      expect(
        estimate.messageHistoryBytes,
        kInviteStorageMessagesPerChannel * kInviteStorageAverageMessageBytes,
      );
    });
  });

  test('group DM estimate includes history only', () {
    final InviteStorageEstimate estimate = estimateGroupDmInviteStorage();

    expect(estimate.expressionBytes, 0);
    expect(estimate.hasExpressions, isFalse);
    expect(estimate.channelCount, 1);
    expect(
      estimate.messageHistoryBytes,
      kInviteStorageMessagesPerChannel * kInviteStorageAverageMessageBytes,
    );
  });
}
