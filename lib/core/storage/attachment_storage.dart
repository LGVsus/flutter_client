import 'dart:io';
import 'dart:math';

import 'package:fluxer_app/core/storage/attachment_gallery.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String _kAttachmentFolderName = 'Fluxer';
const String _kAttachmentsFolderName = 'Attachments';

Future<Directory> privateAttachmentStorageRoot() async {
  final Directory support = await getApplicationSupportDirectory();
  return Directory(p.join(support.path, 'attachment_storage'));
}

Future<Directory> userAttachmentStorageRoot() async {
  final Directory base;
  if (Platform.isAndroid) {
    base =
        await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
  } else {
    base = await getApplicationDocumentsDirectory();
  }
  return Directory(
    p.join(base.path, _kAttachmentFolderName, _kAttachmentsFolderName),
  );
}

Future<bool> isTemporaryAttachmentPath(String path) async {
  final String trimmed = path.trim();
  if (trimmed.isEmpty) {
    return false;
  }
  try {
    final Directory temp = await getTemporaryDirectory();
    final String normalized = p.normalize(trimmed);
    return p.equals(normalized, temp.path) || p.isWithin(temp.path, normalized);
  } on Object {
    return false;
  }
}

Future<bool> isPrivateAttachmentPath(String path) async {
  final String trimmed = path.trim();
  if (trimmed.isEmpty) {
    return false;
  }
  final Directory support = await getApplicationSupportDirectory();
  final String normalized = p.normalize(trimmed);
  return p.equals(normalized, support.path) ||
      p.isWithin(support.path, normalized);
}

Future<File> uniqueAttachmentTarget(Directory root, String filename) async {
  String safeName = p.basename(filename.trim());
  if (safeName.isEmpty || safeName == '.' || safeName == '..') {
    safeName = 'attachment.bin';
  }
  await root.create(recursive: true);
  final Random random = Random.secure();
  final String token =
      '${DateTime.now().microsecondsSinceEpoch}_'
      '${random.nextInt(0x7fffffff).toRadixString(16)}';
  final Directory dir = Directory(p.join(root.path, token));
  await dir.create(recursive: true);
  final String target = p.join(dir.path, safeName);
  if (!p.isWithin(root.path, target)) {
    throw FileSystemException('Unsafe attachment filename', safeName);
  }
  return File(target);
}

Future<void> moveAttachmentFile(File source, File target) async {
  await target.parent.create(recursive: true);
  if (source.absolute.path == target.absolute.path) {
    return;
  }
  try {
    await source.rename(target.path);
  } on FileSystemException {
    await source.copy(target.path);
    await _deleteSourceOrThrow(source);
  }
}

Future<void> _deleteSourceOrThrow(File source) async {
  try {
    if (await source.exists()) {
      await source.delete();
    }
  } on FileSystemException {
    // Fall through to the MediaStore/SAF deletion path.
  }
  if (await source.exists()) {
    await deleteAttachmentGalleryAsset(null, path: source.path);
  }
  if (await source.exists()) {
    throw FileSystemException(
      'Unable to delete original attachment',
      source.path,
    );
  }
}
