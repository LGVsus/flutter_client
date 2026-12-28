import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:image/image.dart' as img;

Future<({int width, int height})?> probePendingImageDimensions({
  required XFile file,
  required String filename,
  required String contentType,
}) async {
  if (!isImageAttachment(filename: filename, contentType: contentType)) {
    return null;
  }
  try {
    final Uint8List bytes = await file.readAsBytes();
    return compute(decodeImageDimensionsFromBytes, bytes);
  } on Object {
    return null;
  }
}

({int width, int height})? decodeImageDimensionsFromBytes(Uint8List bytes) {
  final img.Decoder? decoder = img.findDecoderForData(bytes);
  if (decoder == null) {
    return null;
  }
  final img.DecodeInfo? info = decoder.startDecode(bytes);
  if (info == null || info.width <= 0 || info.height <= 0) {
    return null;
  }
  return (width: info.width, height: info.height);
}
