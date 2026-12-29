import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/local_video_thumbnail.dart';
import 'package:fluxer_app/material_ui.dart';

const MethodChannel _attachmentMediaChannel = MethodChannel(
  'fluxer_app/attachment_media',
);

final Uint8List _transparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

Widget _app(Widget child) {
  return ProviderScope(
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('requests a local video thumbnail and renders the frame', (
    tester,
  ) async {
    final List<MethodCall> calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_attachmentMediaChannel, (
          MethodCall call,
        ) async {
          calls.add(call);
          return _transparentPng;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_attachmentMediaChannel, null),
    );

    await tester.pumpWidget(
      _app(
        const LocalVideoThumbnail(
          path: '/picked/clip.mov',
          placeholder: Text('Video preview'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'videoThumbnail');
    expect(
      (calls.single.arguments as Map<Object?, Object?>)['path'],
      '/picked/clip.mov',
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Video preview'), findsNothing);
  });

  testWidgets('keeps the placeholder when thumbnail extraction fails', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_attachmentMediaChannel, (
          MethodCall call,
        ) async {
          throw PlatformException(code: 'thumbnail_failed');
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_attachmentMediaChannel, null),
    );

    await tester.pumpWidget(
      _app(
        const LocalVideoThumbnail(
          path: '/picked/clip.mov',
          placeholder: Text('Video preview'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(Image), findsNothing);
    expect(find.text('Video preview'), findsOneWidget);
  });
}
