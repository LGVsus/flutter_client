import 'dart:io';

import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

const MethodChannel _androidAttachmentMediaChannel = MethodChannel(
  'fluxer_app/attachment_media',
);
const PermissionRequestOption _galleryPermissionOption =
    PermissionRequestOption();

Future<String?> resolveAttachmentGalleryAssetId(String path) async {
  final String normalized = path.trim();
  if (normalized.isEmpty || !Platform.isAndroid) {
    return null;
  }
  try {
    final String? id = await _androidAttachmentMediaChannel
        .invokeMethod<String>('mediaStoreIdForPath', <String, Object>{
          'path': normalized,
        });
    final String trimmed = id?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  } on Object {
    return null;
  }
}

Future<bool> deleteAttachmentGalleryAsset(String? assetId) async {
  final String id = assetId?.trim() ?? '';
  if (id.isEmpty || (!Platform.isAndroid && !Platform.isIOS)) {
    return false;
  }
  try {
    PermissionState state = await PhotoManager.getPermissionState(
      requestOption: _galleryPermissionOption,
    );
    if (!state.hasAccess && !state.isLimited) {
      state = await PhotoManager.requestPermissionExtend(
        requestOption: _galleryPermissionOption,
      );
    }
    if (!state.hasAccess && !state.isLimited) {
      return false;
    }
    final List<String> deleted = await PhotoManager.editor.deleteWithIds(
      <String>[id],
    );
    return deleted.contains(id);
  } on Object {
    return false;
  }
}
