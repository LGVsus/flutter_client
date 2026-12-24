import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:photo_manager/photo_manager.dart';

const MethodChannel _androidAttachmentMediaChannel = MethodChannel(
  'fluxer_app/attachment_media',
);
const PermissionRequestOption _galleryPermissionOption =
    PermissionRequestOption();
const Set<String> _kGalleryImageExtensions = <String>{
  'png',
  'jpg',
  'jpeg',
  'gif',
  'webp',
  'bmp',
  'heic',
  'heif',
};
const Set<String> _kGalleryVideoExtensions = <String>{
  'mp4',
  'webm',
  'mov',
  'avi',
  'mkv',
  'flv',
  'wmv',
  'm4v',
  '3gp',
};

class SavedAttachmentMedia {
  const SavedAttachmentMedia({required this.path, required this.assetId});

  final String path;
  final String assetId;
}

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

Future<String?> resolveAttachmentGalleryAssetPath(String? assetId) async {
  final String id = assetId?.trim() ?? '';
  if (id.isEmpty || !Platform.isAndroid) {
    return null;
  }
  try {
    final String? path = await _androidAttachmentMediaChannel
        .invokeMethod<String>('mediaStorePathForId', <String, Object>{
          'id': id,
        });
    final String trimmed = path?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  } on Object {
    return null;
  }
}

bool _isGalleryVideo({required String filename, String? contentType}) {
  final String ext = p.extension(filename).toLowerCase().replaceFirst('.', '');
  if (_kGalleryVideoExtensions.contains(ext)) {
    return true;
  }
  return contentType?.toLowerCase().startsWith('video/') ?? false;
}

bool _isGalleryImage({required String filename, String? contentType}) {
  final String ext = p.extension(filename).toLowerCase().replaceFirst('.', '');
  if (_kGalleryImageExtensions.contains(ext)) {
    return true;
  }
  return contentType?.toLowerCase().startsWith('image/') ?? false;
}

String _galleryFilename(String filename, String sourcePath) {
  String safe = p.basename(filename.trim().replaceAll('\\', '/'));
  if (safe.isEmpty || safe == '.' || safe == '..') {
    safe = p.basename(sourcePath);
  }
  if (p.extension(safe).isEmpty) {
    final String sourceExt = p.extension(sourcePath);
    if (sourceExt.isNotEmpty) {
      safe = '$safe$sourceExt';
    }
  }
  return safe.isEmpty || safe == '.' || safe == '..' ? 'attachment.bin' : safe;
}

Future<SavedAttachmentMedia?> saveAttachmentToUserStorage({
  required String sourcePath,
  required String filename,
  String? contentType,
}) async {
  if (!Platform.isAndroid) {
    return null;
  }
  final String normalizedSource = sourcePath.trim();
  final File source = File(normalizedSource);
  if (normalizedSource.isEmpty || !await source.exists()) {
    return null;
  }
  final String safeName = _galleryFilename(filename, normalizedSource);
  final bool video = _isGalleryVideo(
    filename: safeName,
    contentType: contentType,
  );
  final bool image = _isGalleryImage(
    filename: safeName,
    contentType: contentType,
  );
  if (!video && !image) {
    return null;
  }
  final AssetEntity saved;
  if (video) {
    saved = await PhotoManager.editor.saveVideo(
      source,
      title: safeName,
      relativePath: 'Movies/Fluxer/Attachments/',
    );
  } else {
    saved = await PhotoManager.editor.saveImageWithPath(
      normalizedSource,
      title: safeName,
      relativePath: 'Pictures/Fluxer/Attachments/',
    );
  }
  String? savedPath = await resolveAttachmentGalleryAssetPath(saved.id);
  if (savedPath == null) {
    final File? origin = await saved.originFile;
    final String originPath = origin?.path.trim() ?? '';
    if (originPath.isNotEmpty) {
      savedPath = originPath;
    }
  }
  if (savedPath == null || savedPath.isEmpty) {
    await deleteAttachmentGalleryAsset(saved.id);
    return null;
  }
  return SavedAttachmentMedia(path: savedPath, assetId: saved.id);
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
