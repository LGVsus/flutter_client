import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';

MeshOfflineQueuedMessage _queuedMessage({
  String messageId = '1000',
  String channelId = 'channel-1',
  String bodyJson = '{"content":"hello"}',
  int attachmentBytes = 0,
}) {
  final DateTime now = DateTime.utc(2026, 1, 1);
  return MeshOfflineQueuedMessage(
    messageId: messageId,
    channelId: channelId,
    spaceId: 'sp_channel_1',
    recipientUserIds: const <String>['self'],
    kind: 'message',
    bodyJson: bodyJson,
    createdAt: now,
    expiresAt: now.add(kMeshOfflineMessageTtl),
    attachmentBytes: attachmentBytes,
  );
}

void main() {
  late Directory root;
  late MeshOfflineQueueStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mesh_offline_queue_test_');
    store = MeshOfflineQueueStore(
      'user-1',
      rootDirectory: root,
      clock: () => DateTime.utc(2026, 1, 1),
    );
  });

  tearDown(() async {
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  });

  test('large attachments are queued by reference, not by file size', () async {
    final MeshOfflineQueuedMessage message = _queuedMessage(
      attachmentBytes: 50 * 1024 * 1024,
    );
    final MeshOfflineQueueMutationResult result = await store.enqueue(message);
    expect(result.ok, isTrue);
    expect(result.snapshot.items, hasLength(1));
    expect(result.snapshot.totalBytes, message.sizeBytes);
  });

  test('global quota still limits queued message metadata', () async {
    final String oversizedBody = jsonEncode(<String, Object?>{
      'content': 'x' * (kMeshOfflineGlobalQuotaBytes + 1024),
    });
    final MeshOfflineQueueMutationResult result = await store.enqueue(
      _queuedMessage(bodyJson: oversizedBody),
    );
    expect(result.failure, MeshOfflineQueueFailure.quotaExceeded);
    expect(result.snapshot.items, isEmpty);
  });

  test(
    'capacity check reports per-channel limit and allows other channels',
    () {
      final MeshOfflineQueuedMessage message = _queuedMessage();
      final MeshOfflineQueueSnapshot snapshot = MeshOfflineQueueSnapshot(
        items: List<MeshOfflineQueuedMessage>.filled(
          kMeshOfflineMaxMessagesPerChannel,
          message,
        ),
        totalBytes: message.sizeBytes * kMeshOfflineMaxMessagesPerChannel,
        globalQuotaBytes: kMeshOfflineGlobalQuotaBytes,
        maxMessagesPerChannel: kMeshOfflineMaxMessagesPerChannel,
        channelMessageCounts: const <String, int>{
          'channel-1': kMeshOfflineMaxMessagesPerChannel,
        },
      );
      expect(
        snapshot.capacityFailureFor(
          messageId: 'new-message',
          channelId: 'channel-1',
          sizeBytes: message.sizeBytes,
        ),
        MeshOfflineQueueFailure.channelLimitExceeded,
      );
      expect(
        snapshot.capacityFailureFor(
          messageId: 'new-message',
          channelId: 'channel-2',
          sizeBytes: message.sizeBytes,
        ),
        isNull,
      );
    },
  );

  test('capacity check reports global quota limit', () {
    final MeshOfflineQueuedMessage message = _queuedMessage();
    final MeshOfflineQueueSnapshot snapshot = MeshOfflineQueueSnapshot(
      items: <MeshOfflineQueuedMessage>[message],
      totalBytes: kMeshOfflineGlobalQuotaBytes - 1,
      globalQuotaBytes: kMeshOfflineGlobalQuotaBytes,
      maxMessagesPerChannel: kMeshOfflineMaxMessagesPerChannel,
      channelMessageCounts: const <String, int>{'channel-1': 1},
    );
    expect(
      snapshot.capacityFailureFor(
        messageId: 'new-message',
        channelId: 'channel-2',
        sizeBytes: message.sizeBytes,
      ),
      MeshOfflineQueueFailure.quotaExceeded,
    );
  });

  test('capacity check accounts for replacing an existing queued message', () {
    final MeshOfflineQueuedMessage message = _queuedMessage();
    final MeshOfflineQueueSnapshot snapshot = MeshOfflineQueueSnapshot(
      items: <MeshOfflineQueuedMessage>[message],
      totalBytes: kMeshOfflineGlobalQuotaBytes,
      globalQuotaBytes: kMeshOfflineGlobalQuotaBytes,
      maxMessagesPerChannel: kMeshOfflineMaxMessagesPerChannel,
      channelMessageCounts: const <String, int>{'channel-1': 1},
    );
    expect(
      snapshot.capacityFailureFor(
        messageId: message.messageId,
        channelId: message.channelId,
        sizeBytes: message.sizeBytes,
      ),
      isNull,
    );
    expect(
      snapshot.capacityFailureFor(
        messageId: message.messageId,
        channelId: message.channelId,
        sizeBytes: message.sizeBytes + 1,
      ),
      MeshOfflineQueueFailure.quotaExceeded,
    );
  });

  test(
    'editing queued content ignores attachment file size in quota',
    () async {
      final MeshOfflineQueuedMessage message = _queuedMessage(
        attachmentBytes: 50 * 1024 * 1024,
      );
      expect((await store.enqueue(message)).ok, isTrue);
      final MeshOfflineQueueMutationResult result = await store.updateMessage(
        messageId: message.messageId,
        bodyJson: '{"content":"edited"}',
      );
      expect(result.ok, isTrue);
      expect(result.snapshot.items.single.bodyJson, '{"content":"edited"}');
    },
  );
}
