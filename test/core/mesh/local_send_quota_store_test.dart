import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/mesh/offline/local_send_quota_store.dart';
import 'package:fluxer_app/core/mesh/offline/mesh_offline_queue.dart';

void main() {
  late Directory root;
  late DateTime now;
  late LocalSendQuotaStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('local_send_quota_test_');
    now = DateTime.utc(2026, 1, 1);
    store = LocalSendQuotaStore(
      'user-1',
      rootDirectory: root,
      clock: () => now,
    );
  });

  tearDown(() async {
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  });

  test('limits central sends to 50 per channel', () async {
    for (int i = 0; i < kMeshOfflineMaxMessagesPerChannel; i++) {
      final MeshOfflineQueueMutationResult result = await store.reserve(
        messageId: 'm$i',
        channelId: 'channel-1',
        bodyJson: jsonEncode(<String, Object?>{'content': 'hello $i'}),
      );
      expect(result.ok, isTrue);
    }
    final MeshOfflineQueueMutationResult blocked = await store.reserve(
      messageId: 'm50',
      channelId: 'channel-1',
      bodyJson: jsonEncode(<String, Object?>{'content': 'hello 50'}),
    );
    expect(blocked.failure, MeshOfflineQueueFailure.channelLimitExceeded);
    final MeshOfflineQueueMutationResult otherChannel = await store.reserve(
      messageId: 'm51',
      channelId: 'channel-2',
      bodyJson: jsonEncode(<String, Object?>{'content': 'hello'}),
    );
    expect(otherChannel.ok, isTrue);
  });

  test('limits central sends by global metadata quota', () async {
    final MeshOfflineQueueMutationResult first = await store.reserve(
      messageId: 'm1',
      channelId: 'channel-1',
      bodyJson: jsonEncode(<String, Object?>{'content': 'x' * 255000}),
    );
    expect(first.ok, isTrue);
    final MeshOfflineQueueMutationResult blocked = await store.reserve(
      messageId: 'm2',
      channelId: 'channel-1',
      bodyJson: jsonEncode(<String, Object?>{'content': 'y' * 10000}),
    );
    expect(blocked.failure, MeshOfflineQueueFailure.quotaExceeded);
  });

  test('renames sent entries and releases channels', () async {
    expect(
      (await store.reserve(
        messageId: 'nonce-1',
        channelId: 'channel-1',
        bodyJson: '{"content":"hello"}',
      )).ok,
      isTrue,
    );
    await store.rename(fromMessageId: 'nonce-1', toMessageId: 'server-1');
    final MeshOfflineQueueSnapshot renamed = await store.load();
    expect(renamed.items.single.messageId, 'server-1');
    await store.release('server-1');
    expect((await store.load()).items, isEmpty);

    expect(
      (await store.reserve(
        messageId: 'm1',
        channelId: 'channel-1',
        bodyJson: '{"content":"a"}',
      )).ok,
      isTrue,
    );
    expect(
      (await store.reserve(
        messageId: 'm2',
        channelId: 'channel-1',
        bodyJson: '{"content":"b"}',
      )).ok,
      isTrue,
    );
    expect(
      (await store.reserve(
        messageId: 'm3',
        channelId: 'channel-2',
        bodyJson: '{"content":"c"}',
      )).ok,
      isTrue,
    );
    await store.releaseChannel('channel-1');
    final MeshOfflineQueueSnapshot remaining = await store.load();
    expect(
      remaining.items.map((MeshOfflineQueuedMessage e) => e.messageId),
      <String>['m3'],
    );
  });

  test('releases failed sends and expires entries after 30 days', () async {
    expect(
      (await store.reserve(
        messageId: 'm1',
        channelId: 'channel-1',
        bodyJson: '{"content":"hello"}',
      )).ok,
      isTrue,
    );
    await store.release('m1');
    expect((await store.load()).items, isEmpty);

    expect(
      (await store.reserve(
        messageId: 'm2',
        channelId: 'channel-1',
        bodyJson: '{"content":"hello"}',
      )).ok,
      isTrue,
    );
    now = now.add(kMeshOfflineMessageTtl).add(const Duration(seconds: 1));
    expect((await store.load()).items, isEmpty);
  });
  test('releases many entries and updates content with revision', () async {
    for (final String id in <String>['m1', 'm2', 'm3']) {
      expect(
        (await store.reserve(
          messageId: id,
          channelId: 'channel-1',
          bodyJson: jsonEncode(<String, Object?>{'content': 'hello $id'}),
        )).ok,
        isTrue,
      );
    }
    final int beforeRevision = store.revision.value;
    await store.releaseMany(<String>['m1', 'm3']);
    final MeshOfflineQueueSnapshot remaining = await store.load();
    expect(
      remaining.items.map((MeshOfflineQueuedMessage e) => e.messageId),
      <String>['m2'],
    );
    expect(store.revision.value, greaterThan(beforeRevision));

    final MeshOfflineQueueMutationResult updated = await store.updateContent(
      messageId: 'm2',
      content: 'edited content',
    );
    expect(updated.ok, isTrue);
    final MeshOfflineQueuedMessage item = updated.snapshot.items.single;
    expect(
      (jsonDecode(item.bodyJson) as Map<String, Object?>)['content'],
      'edited content',
    );
    final MeshOfflineQueueMutationResult missing = await store.updateContent(
      messageId: 'missing',
      content: 'x',
    );
    expect(missing.failure, MeshOfflineQueueFailure.notFound);
  });
}
