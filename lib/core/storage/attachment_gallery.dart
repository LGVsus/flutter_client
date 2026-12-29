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
const Set<String> _kGalleryAudioExtensions = <String>{
  'mp3',
  'wav',
  'ogg',
  'oga',
  'opus',
  'flac',
  'm4a',
  'aac',
  'wma',
  'amr',
  'mid',
  'midi',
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

bool attachmentUsesVisualGallery({
  required String filename,
  String? contentType,
}) =>
    _isGalleryImage(filename: filename, contentType: contentType) ||
    _isGalleryVideo(filename: filename, contentType: contentType);

bool attachmentUsesAudioStorage({
  required String filename,
  String? contentType,
}) => _isGalleryAudio(filename: filename, contentType: contentType);

bool _isGalleryAudio({required String filename, String? contentType}) {
  final String ext = p.extension(filename).toLowerCase().replaceFirst('.', '');
  if (_kGalleryAudioExtensions.contains(ext)) {
    return true;
  }
  return contentType?.toLowerCase().startsWith('audio/') ?? false;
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

Future<SavedAttachmentMedia?> _saveVisualAttachmentToGallery({
  required String sourcePath,
  required String safeName,
  required bool video,
}) async {
  final File source = File(sourcePath);
  final AssetEntity saved;
  if (video) {
    saved = await PhotoManager.editor.saveVideo(
      source,
      title: safeName,
      relativePath: 'Movies/Fluxer/Attachments/',
    );
  } else {
    saved = await PhotoManager.editor.saveImageWithPath(
      sourcePath,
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

Future<SavedAttachmentMedia?> _saveViaAndroidBridge({
  required String sourcePath,
  required String filename,
  required String category,
  String? contentType,
}) async {
  try {
    final Map<Object?, Object?>? result = await _androidAttachmentMediaChannel
        .invokeMapMethod<Object?, Object?>(
          'saveToUserStorage',
          <String, Object>{
            'sourcePath': sourcePath,
            'filename': filename,
            'contentType': contentType ?? '',
            'category': category,
          },
        );
    final String savedPath = (result?['path'] as String?)?.trim() ?? '';
    if (savedPath.isEmpty) {
      return null;
    }
    final String assetId = (result?['assetId'] as String?)?.trim() ?? '';
    return SavedAttachmentMedia(path: savedPath, assetId: assetId);
  } on Object {
    return null;
  }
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
  if (image || video) {
    try {
      final SavedAttachmentMedia? saved = await _saveVisualAttachmentToGallery(
        sourcePath: normalizedSource,
        safeName: safeName,
        video: video,
      );
      if (saved != null) {
        return saved;
      }
    } on Object {
      // Fall back to MediaStore insertion when the gallery helper fails.
    }
  }
  final String category = video
      ? 'video'
      : image
      ? 'image'
      : _isGalleryAudio(filename: safeName, contentType: contentType)
      ? 'audio'
      : 'file';
  return _saveViaAndroidBridge(
    sourcePath: normalizedSource,
    filename: safeName,
    category: category,
    contentType: contentType,
  );
}

Future<bool> deleteAttachmentSourceUri(String? uriValue) async {
  final String uri = uriValue?.trim() ?? '';
  if (!Platform.isAndroid || !uri.startsWith('content://')) {
    return false;
  }
  try {
    return await _androidAttachmentMediaChannel.invokeMethod<bool>(
          'deleteSourceUri',
          <String, Object>{'uri': uri},
        ) ??
        false;
  } on Object {
    return false;
  }
}

Future<bool> deleteAttachmentGalleryAsset(
  String? assetId, {
  String? path,
}) async {
  final String id = assetId?.trim() ?? '';
  final String normalizedPath = path?.trim() ?? '';
  if (Platform.isAndroid) {
    if (id.startsWith('content://')) {
      try {
        final bool deleted =
            await _androidAttachmentMediaChannel.invokeMethod<bool>(
              'deleteUserStorageUri',
              <String, Object>{'uri': id},
            ) ??
            false;
        if (deleted) {
          return true;
        }
      } on Object {
        // Fall through to gallery and path deletion when applicable.
      }
    }
    if (id.isNotEmpty && !id.startsWith('content://')) {
      if (await _deleteGalleryAssetById(id)) {
        return true;
      }
    }
    if (normalizedPath.isNotEmpty) {
      try {
        final bool deleted =
            await _androidAttachmentMediaChannel.invokeMethod<bool>(
              'deleteUserStorageFile',
              <String, Object>{'path': normalizedPath},
            ) ??
            false;
        if (deleted) {
          return true;
        }
      } on Object {
        // Fall through to gallery deletion when applicable.
      }
    }
    return false;
  }
  if (id.isEmpty ||
      id.startsWith('content://') ||
      (!Platform.isAndroid && !Platform.isIOS)) {
    return false;
  }
  return _deleteGalleryAssetById(id);
}

Future<bool> _deleteGalleryAssetById(String id) async {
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
