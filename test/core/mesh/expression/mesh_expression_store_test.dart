import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';

void main() {
  group('MeshExpressionRef', () {
    test('content keys are deterministic and variant-specific', () async {
      final MeshExpressionRef a = await MeshExpressionRef.create(
        kind: MeshExpressionKind.emoji,
        expressionId: '123456789',
        animated: true,
      );
      final MeshExpressionRef b = await MeshExpressionRef.create(
        kind: MeshExpressionKind.emoji,
        expressionId: '123456789',
        animated: true,
      );
      final MeshExpressionRef staticRef = await MeshExpressionRef.create(
        kind: MeshExpressionKind.emoji,
        expressionId: '123456789',
        animated: false,
      );
      final MeshExpressionRef sticker = await MeshExpressionRef.create(
        kind: MeshExpressionKind.sticker,
        expressionId: '123456789',
        animated: true,
      );
      expect(a.contentKey, b.contentKey);
      expect(a.contentKey, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(a.contentKey, isNot(staticRef.contentKey));
      expect(a.contentKey, isNot(sticker.contentKey));
      expect(a.meshMessageEventId, 'expx_${a.contentKey}');
      expect(a.meshMessageEventId.length, 'expx_'.length + 64);
      expect(a.meshAttachmentId, 'expr_${a.contentKey.substring(0, 32)}');
    });

    test('expression mesh ids are recognized', () async {
      final MeshExpressionRef ref = await MeshExpressionRef.create(
        kind: MeshExpressionKind.sticker,
        expressionId: 'sticker-1',
        animated: false,
      );
      expect(
        MeshExpressionRef.isExpressionMeshMessageId(ref.meshMessageEventId),
        isTrue,
      );
      expect(
        MeshExpressionRef.isExpressionMeshMessageId('chatm_${ref.contentKey}'),
        isFalse,
      );
      expect(
        MeshExpressionRef.isExpressionMeshMessageId('expx_short'),
        isFalse,
      );
    });

    test('canonical metadata differs by kind and request size', () async {
      final MeshExpressionRef emoji = await MeshExpressionRef.create(
        kind: MeshExpressionKind.emoji,
        expressionId: 'same',
        animated: false,
      );
      final MeshExpressionRef sticker = await MeshExpressionRef.create(
        kind: MeshExpressionKind.sticker,
        expressionId: 'same',
        animated: false,
      );
      expect(emoji.filename, 'emoji_same_s_160.webp');
      expect(sticker.filename, 'sticker_same_s_320.webp');
      expect(emoji.contentType, 'image/webp');
    });
  });

  group('MeshExpressionDescriptor', () {
    MeshExpressionDescriptor descriptor() => MeshExpressionDescriptor(
      messageEventId: 'expx_${'a' * 64}',
      attachmentId: 'expr_${'a' * 32}',
      kind: MeshExpressionKind.sticker,
      expressionId: '98765',
      animated: true,
      filename: 'sticker_98765_a_320.webp',
      contentType: 'image/webp',
      size: 4096,
      sha256: '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
      chunkSize: 2048,
      chunkCount: 2,
    );

    test('round trips through JSON', () {
      final MeshExpressionDescriptor original = descriptor();
      final MeshExpressionDescriptor decoded =
          MeshExpressionDescriptor.decode(original.encode());
      expect(decoded.messageEventId, original.messageEventId);
      expect(decoded.attachmentId, original.attachmentId);
      expect(decoded.kind, original.kind);
      expect(decoded.expressionId, original.expressionId);
      expect(decoded.animated, original.animated);
      expect(decoded.filename, original.filename);
      expect(decoded.size, original.size);
      expect(decoded.sha256, original.sha256);
      expect(decoded.chunkCount, original.chunkCount);
    });

    test('rejects malformed descriptors', () {
      expect(
        () => MeshExpressionDescriptor.decode('not json'),
        throwsFormatException,
      );
      final Map<String, Object?> json =
          jsonDecode(descriptor().encode()) as Map<String, Object?>;
      json['kind'] = 'gif';
      expect(
        () => MeshExpressionDescriptor.fromJson(json),
        throwsFormatException,
      );
      final Map<String, Object?> badHash = Map<String, Object?>.from(
        jsonDecode(descriptor().encode()) as Map<String, Object?>,
      )..['sha256'] = 'short';
      expect(
        () => MeshExpressionDescriptor.fromJson(badHash),
        throwsFormatException,
      );
    });
  });
}
