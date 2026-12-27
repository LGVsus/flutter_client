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
      'content': List<String>.filled(400, 'xxxxxxxxxx').join(),
    });
    final MeshOfflineQueueMutationResult result = await store.enqueue(
      _queuedMessage(bodyJson: oversizedBody),
    );
    expect(result.failure, MeshOfflineQueueFailure.quotaExceeded);
    expect(result.snapshot.items, isEmpty);
  });

  test('editing queued content ignores attachment file size in quota', () async {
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
  });
}
