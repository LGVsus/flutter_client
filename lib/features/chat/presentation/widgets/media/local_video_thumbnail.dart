import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:riverpod/misc.dart' show FutureProviderFamily;

typedef LocalVideoThumbnailRequest = ({String path, int size});

const MethodChannel _attachmentMediaChannel = MethodChannel(
  'fluxer_app/attachment_media',
);

final FutureProviderFamily<Uint8List?, LocalVideoThumbnailRequest>
localVideoThumbnailProvider = FutureProvider.autoDispose
    .family<Uint8List?, LocalVideoThumbnailRequest>((
      Ref ref,
      LocalVideoThumbnailRequest request,
    ) async {
      if (request.path.isEmpty) {
        return null;
      }
      try {
        return await _attachmentMediaChannel.invokeMethod<Uint8List>(
          'videoThumbnail',
          <String, Object>{
            'path': request.path,
            'size': request.size.clamp(64, 1024),
          },
        );
      } on MissingPluginException {
        return null;
      } on PlatformException {
        return null;
      }
    });

class LocalVideoThumbnail extends ConsumerWidget {
  const LocalVideoThumbnail({
    required this.path,
    required this.placeholder,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.cacheHeight,
    super.key,
  });

  final String path;
  final Widget placeholder;
  final BoxFit fit;
  final int? cacheWidth;
  final int? cacheHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? bytes = ref
        .watch(localVideoThumbnailProvider((path: path, size: 512)))
        .value;
    if (bytes == null || bytes.isEmpty) {
      return placeholder;
    }
    return Image.memory(
      bytes,
      fit: fit,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
