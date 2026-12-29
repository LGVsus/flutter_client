import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_manifest.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_service.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_metadata.dart';
import 'package:fluxer_app/core/storage/attachment_gallery.dart';
import 'package:fluxer_app/core/storage/attachment_storage.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const int kMeshChatAttachmentChunkBytes = 256 * 1024;
const String _kChatMessageIdPrefix = 'chatm_';
const String _kDataPathFilename = 'data_path.txt';
const String _kGalleryAssetIdFilename = 'gallery_asset_id.txt';
const String _kSourceUriFilename = 'source_uri.txt';

class MeshChatAttachmentUnknownException implements Exception {
  const MeshChatAttachmentUnknownException();
}

class MeshChatAttachmentRef {
  const MeshChatAttachmentRef({
    required this.channelId,
    required this.messageId,
    required this.attachmentId,
    required this.contentKey,
  });

  final String channelId;
  final String messageId;
  final String attachmentId;
  final String contentKey;

  String get meshMessageEventId => '$_kChatMessageIdPrefix$contentKey';
  String get meshAttachmentId => 'att_${contentKey.substring(0, 32)}';

  static Future<MeshChatAttachmentRef> create({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    final List<int> input = utf8.encode(
      'fluxer-chat-attachment-v1\n$channelId\n$messageId\n$attachmentId',
    );
    final String key = await _sha256Hex(input);
    return MeshChatAttachmentRef(
      channelId: channelId,
      messageId: messageId,
      attachmentId: attachmentId,
      contentKey: key,
    );
  }

  static bool isChatMeshMessageId(String messageEventId) =>
      messageEventId.startsWith(_kChatMessageIdPrefix) &&
      messageEventId.length == _kChatMessageIdPrefix.length + 64;
}

class MeshChatAttachmentDescriptor {
  const MeshChatAttachmentDescriptor({
    required this.messageEventId,
    required this.attachmentId,
    required this.filename,
    required this.contentType,
    required this.size,
    required this.sha256,
    required this.chunkSize,
    required this.chunkCount,
    this.chunkHashes = const <String>[],
    this.merkleRoot,
  });

  final String messageEventId;
  final String attachmentId;
  final String filename;
  final String contentType;
  final int size;
  final String sha256;
  final int chunkSize;
  final int chunkCount;
  final List<String> chunkHashes;
  final String? merkleRoot;

  Map<String, Object?> toJson() => <String, Object?>{
    'message_event_id': messageEventId,
    'attachment_id': attachmentId,
    'filename': filename,
    'content_type': contentType,
    'size': size,
    'sha256': sha256,
    'chunk_size': chunkSize,
    'chunk_count': chunkCount,
    if (chunkHashes.isNotEmpty) 'chunk_hashes': chunkHashes,
    if (merkleRoot != null) 'merkle_root': merkleRoot,
  };

  String encode() => jsonEncode(toJson());

  factory MeshChatAttachmentDescriptor.fromJson(Map<String, Object?> json) {
    final Object? messageEventId = json['message_event_id'];
    final Object? attachmentId = json['attachment_id'];
    final Object? filename = json['filename'];
    final Object? contentType = json['content_type'];
    final Object? size = json['size'];
    final Object? sha256 = json['sha256'];
    final Object? chunkSize = json['chunk_size'];
    final Object? chunkCount = json['chunk_count'];
    final Object? rawChunkHashes = json['chunk_hashes'];
    final Object? merkleRoot = json['merkle_root'];
    if (messageEventId is! String ||
        attachmentId is! String ||
        filename is! String ||
        contentType is! String ||
        size is! int ||
        sha256 is! String ||
        chunkSize is! int ||
        chunkCount is! int ||
        size < 0 ||
        chunkSize <= 0 ||
        chunkCount < 0) {
      throw const FormatException('Invalid chat mesh attachment descriptor');
    }
    final List<String> chunkHashes;
    if (rawChunkHashes == null) {
      chunkHashes = const <String>[];
    } else if (rawChunkHashes is List<Object?> &&
        rawChunkHashes.every(
          (Object? value) => isValidMeshContentHashHex(value),
        )) {
      chunkHashes = rawChunkHashes.cast<String>().toList(growable: false);
    } else {
      throw const FormatException('Invalid chat mesh attachment descriptor');
    }
    if (chunkHashes.isNotEmpty && chunkHashes.length != chunkCount) {
      throw const FormatException('Invalid chat mesh attachment descriptor');
    }
    if (merkleRoot != null && !isValidMeshContentHashHex(merkleRoot)) {
      throw const FormatException('Invalid chat mesh attachment descriptor');
    }
    return MeshChatAttachmentDescriptor(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      filename: filename,
      contentType: contentType,
      size: size,
      sha256: sha256,
      chunkSize: chunkSize,
      chunkCount: chunkCount,
      chunkHashes: chunkHashes,
      merkleRoot: merkleRoot as String?,
    );
  }

  static MeshChatAttachmentDescriptor decode(String encoded) {
    final Object? parsed = jsonDecode(encoded);
    if (parsed is! Map<Object?, Object?>) {
      throw const FormatException('Descriptor is not an object');
    }
    final Map<String, Object?> map = <String, Object?>{};
    for (final MapEntry<Object?, Object?> entry in parsed.entries) {
      if (entry.key is String) {
        map[entry.key! as String] = entry.value;
      }
    }
    return MeshChatAttachmentDescriptor.fromJson(map);
  }
}

class MeshChatAttachmentStore implements MeshContentStore {
  MeshChatAttachmentStore(this._userId);

  final String _userId;
  Future<Directory>? _rootFuture;

  Future<Directory> _root() {
    return _rootFuture ??= _createRoot();
  }

  Future<Directory> _createRoot() async {
    final Directory support = await getApplicationSupportDirectory();
    final String userHash = (await _sha256Hex(utf8.encode(_userId)))
        .substring(0, 32);
    final Directory dir = Directory(
      p.join(support.path, 'mesh_chat_attachments', userHash),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String? _keyFromMessageEventId(String messageEventId) {
    if (!MeshChatAttachmentRef.isChatMeshMessageId(messageEventId)) {
      return null;
    }
    return messageEventId.substring(_kChatMessageIdPrefix.length);
  }

  Future<Directory?> _dirFor(String messageEventId, String attachmentId) async {
    final String? key = _keyFromMessageEventId(messageEventId);
    if (key == null || !attachmentId.startsWith('att_')) {
      return null;
    }
    if (attachmentId != 'att_${key.substring(0, 32)}') {
      return null;
    }
    final Directory dir = Directory(p.join((await _root()).path, key));
    if (!await dir.exists()) {
      return null;
    }
    return dir;
  }

  Future<MeshChatAttachmentDescriptor> _readDescriptor(
    String messageEventId,
    String attachmentId,
  ) async {
    final Directory? dir = await _dirFor(messageEventId, attachmentId);
    if (dir == null) {
      throw const MeshChatAttachmentUnknownException();
    }
    final File file = File(p.join(dir.path, 'descriptor.json'));
    if (!await file.exists()) {
      throw const MeshChatAttachmentUnknownException();
    }
    try {
      return MeshChatAttachmentDescriptor.decode(await file.readAsString());
    } on Object {
      throw const MeshChatAttachmentUnknownException();
    }
  }

  Future<void> _writeDescriptor(
    Directory dir,
    MeshChatAttachmentDescriptor descriptor,
  ) async {
    final File temp = File(p.join(dir.path, 'descriptor.json.tmp'));
    await temp.writeAsString(descriptor.encode(), flush: true);
    await temp.rename(p.join(dir.path, 'descriptor.json'));
  }

  Future<String?> _readDataPath(Directory dir) async {
    final File pathFile = File(p.join(dir.path, _kDataPathFilename));
    if (!await pathFile.exists()) {
      return null;
    }
    try {
      final String path = (await pathFile.readAsString()).trim();
      return path.isEmpty ? null : path;
    } on Object {
      return null;
    }
  }

  Future<void> _writeDataPath(Directory dir, String path) async {
    await File(p.join(dir.path, _kDataPathFilename))
        .writeAsString(p.normalize(path), flush: true);
  }

  Future<void> _clearDataPath(Directory dir) async {
    final File pathFile = File(p.join(dir.path, _kDataPathFilename));
    if (await pathFile.exists()) {
      await pathFile.delete();
    }
  }

  Future<String?> _readGalleryAssetId(Directory dir) async {
    final File idFile = File(p.join(dir.path, _kGalleryAssetIdFilename));
    if (!await idFile.exists()) {
      return null;
    }
    try {
      final String id = (await idFile.readAsString()).trim();
      return id.isEmpty ? null : id;
    } on Object {
      return null;
    }
  }

  Future<void> _writeGalleryAssetId(Directory dir, String assetId) async {
    final String normalized = assetId.trim();
    if (normalized.isEmpty) {
      return;
    }
    await File(p.join(dir.path, _kGalleryAssetIdFilename))
        .writeAsString(normalized, flush: true);
  }

  Future<void> _clearGalleryAssetId(Directory dir) async {
    final File idFile = File(p.join(dir.path, _kGalleryAssetIdFilename));
    if (await idFile.exists()) {
      await idFile.delete();
    }
  }

  Future<void> _writeSourceUri(Directory dir, String uri) async {
    final String normalized = uri.trim();
    if (normalized.isEmpty) {
      return;
    }
    await File(p.join(dir.path, _kSourceUriFilename))
        .writeAsString(normalized, flush: true);
  }

  Future<void> _clearSourceUri(Directory dir) async {
    final File uriFile = File(p.join(dir.path, _kSourceUriFilename));
    if (await uriFile.exists()) {
      await uriFile.delete();
    }
  }

  Future<void> _deleteFileBestEffort(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      return;
    }
  }

  Future<void> _deleteTargetBestEffort(File target) async {
    await _deleteFileBestEffort(target);
    try {
      final Directory parent = target.parent;
      if (await parent.exists() && await parent.list().isEmpty) {
        await parent.delete();
      }
    } on FileSystemException {
      return;
    }
  }

  Future<File> _dataFileFor(Directory dir) async {
    final File internalData = File(p.join(dir.path, 'data.bin'));
    final String? externalPath = await _readDataPath(dir);
    if (externalPath != null) {
      final File external = File(externalPath);
      if (await external.exists() || !await internalData.exists()) {
        return external;
      }
    }
    return internalData;
  }

  Future<bool> _hasData(Directory dir) async {
    return (await _dataFileFor(dir)).exists();
  }

  Future<int> _receivedChunks(Directory dir) async {
    final Directory chunks = Directory(p.join(dir.path, 'chunks'));
    if (!await chunks.exists()) {
      return 0;
    }
    int count = 0;
    await for (final FileSystemEntity entity in chunks.list()) {
      if (entity is File && p.basename(entity.path).startsWith('chunk_')) {
        count++;
      }
    }
    return count;
  }

  Future<bool> _isSeeding(Directory dir) async =>
      File(p.join(dir.path, 'seeding')).exists();

  Future<void> _setSeeding(Directory dir, bool seeding) async {
    final File flag = File(p.join(dir.path, 'seeding'));
    if (seeding) {
      await flag.writeAsString('1', flush: true);
    } else if (await flag.exists()) {
      await flag.delete();
    }
  }

  Future<Directory> _ensureRefDir(MeshChatAttachmentRef ref) async {
    final Directory dir = Directory(
      p.join((await _root()).path, ref.contentKey),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<MeshChatAttachmentDescriptor> importFile({
    required MeshChatAttachmentRef ref,
    required String filename,
    required String contentType,
    Uint8List? data,
    String? sourcePath,
    String? galleryAssetId,
    String? sourceUri,
    bool moveSource = false,
    int chunkSize = kMeshChatAttachmentChunkBytes,
    bool seed = true,
    String? guildId,
  }) async {
    final String? source = sourcePath?.trim();
    final MeshContentFileManifest manifest;
    if (data != null) {
      final List<String> chunkHashes = await meshContentChunkHashes(
        data,
        chunkSize,
      );
      manifest = MeshContentFileManifest(
        size: data.length,
        sha256: await meshContentSha256Hex(data),
        chunkHashes: chunkHashes,
      );
    } else if (source != null && source.isNotEmpty) {
      manifest = await meshContentFileManifest(
        File(source),
        chunkSize: chunkSize,
      );
    } else {
      throw const FormatException('Missing attachment data');
    }
    final int chunkCount = manifest.size == 0
        ? 0
        : (manifest.size + chunkSize - 1) ~/ chunkSize;
    final String merkleRoot = await meshContentMerkleRoot(manifest.chunkHashes);
    final MeshChatAttachmentDescriptor descriptor =
        MeshChatAttachmentDescriptor(
          messageEventId: ref.meshMessageEventId,
          attachmentId: ref.meshAttachmentId,
          filename: filename,
          contentType: contentType,
          size: manifest.size,
          sha256: manifest.sha256,
          chunkSize: chunkSize,
          chunkCount: chunkCount,
          chunkHashes: manifest.chunkHashes,
          merkleRoot: merkleRoot,
        );
    final Directory dir = await _ensureRefDir(ref);
    await _writeDescriptor(dir, descriptor);
    final String normalizedSourceUri = sourceUri?.trim() ?? '';
    if (normalizedSourceUri.isNotEmpty) {
      await _writeSourceUri(dir, normalizedSourceUri);
    } else {
      await _clearSourceUri(dir);
    }
    if (source != null && source.isNotEmpty) {
      final File sourceFile = File(p.normalize(source));
      final File internalData = File(p.join(dir.path, 'data.bin'));
      final bool transientSource =
          sourceFile.absolute.path != internalData.absolute.path &&
          !attachmentUsesVisualGallery(
            filename: filename,
            contentType: contentType,
          ) &&
          await isTemporaryAttachmentPath(sourceFile.path);
      if (moveSource || transientSource) {
        if (sourceFile.absolute.path != internalData.absolute.path) {
          if (await internalData.exists()) {
            await internalData.delete();
          }
          if (transientSource) {
            await sourceFile.copy(internalData.path);
          } else {
            await sourceFile.rename(internalData.path);
          }
        }
        await _clearDataPath(dir);
        await _clearGalleryAssetId(dir);
        await _clearSourceUri(dir);
      } else if (sourceFile.absolute.path != internalData.absolute.path) {
        if (await internalData.exists()) {
          await internalData.delete();
        }
        await _writeDataPath(dir, sourceFile.path);
        final String providedId = galleryAssetId?.trim() ?? '';
        final String? resolvedId = providedId.isNotEmpty
            ? providedId
            : await resolveAttachmentGalleryAssetId(sourceFile.path);
        if (resolvedId != null) {
          await _writeGalleryAssetId(dir, resolvedId);
        } else {
          await _clearGalleryAssetId(dir);
        }
      } else {
        await _clearDataPath(dir);
        await _clearGalleryAssetId(dir);
      }
    } else {
      await _writeComplete(dir, data!);
      await _clearDataPath(dir);
      await _clearGalleryAssetId(dir);
    }
    await updateMeshSpaceMetadata(
      dir,
      guildId: guildId,
      channelId: ref.channelId,
      label: filename,
    );
    await _deleteChunks(dir);
    await _setSeeding(dir, seed);
    return descriptor;
  }

  Future<void> rememberDescriptor(
    MeshChatAttachmentDescriptor descriptor, {
    String? channelId,
    String? guildId,
  }) async {
    final String? key = _keyFromMessageEventId(descriptor.messageEventId);
    if (key == null) {
      throw const FormatException('Descriptor does not use chat mesh ids');
    }
    final Directory dir = Directory(p.join((await _root()).path, key));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    await _writeDescriptor(dir, descriptor);
    await updateMeshSpaceMetadata(dir, channelId: channelId, guildId: guildId);
  }

  Future<void> rememberSpace(
    MeshChatAttachmentRef ref, {
    String? guildId,
  }) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return;
    }
    await updateMeshSpaceMetadata(
      dir,
      channelId: ref.channelId,
      guildId: guildId,
    );
  }

  Future<String?> guildIdForContentKey(String contentKey) async {
    if (!isMeshContentKey(contentKey)) {
      return null;
    }
    final Directory dir = Directory(p.join((await _root()).path, contentKey));
    if (!await dir.exists()) {
      return null;
    }
    try {
      final MeshSpaceMetadata metadata = await readMeshSpaceMetadata(dir);
      final String? guildId = metadata.guildId?.trim();
      return guildId == null || guildId.isEmpty ? null : guildId;
    } on Object {
      return null;
    }
  }

  Future<List<MeshStoredContent>> scanStoredEntries() async {
    final List<MeshStoredContent> entries = <MeshStoredContent>[];
    final Directory root = await _root();
    await for (final FileSystemEntity entity in root.list()) {
      if (entity is! Directory || !isMeshContentKey(p.basename(entity.path))) {
        continue;
      }
      final String contentKey = p.basename(entity.path);
      final File descriptorFile = File(p.join(entity.path, 'descriptor.json'));
      final File seedingFile = File(p.join(entity.path, 'seeding'));
      MeshChatAttachmentDescriptor? descriptor;
      if (await descriptorFile.exists()) {
        try {
          descriptor = MeshChatAttachmentDescriptor.decode(
            await descriptorFile.readAsString(),
          );
        } on Object {
          descriptor = null;
        }
      }
      final MeshSpaceMetadata metadata = await readMeshSpaceMetadata(entity);
      final int sizeBytes = await meshDirectorySize(entity);
      final bool complete = await _hasData(entity);
      final bool seeding = complete && await seedingFile.exists();
      if (sizeBytes == 0 && descriptor == null) {
        continue;
      }
      DateTime modifiedAt;
      try {
        modifiedAt = descriptor != null
            ? (await descriptorFile.stat()).modified
            : (await entity.stat()).modified;
      } on Object {
        modifiedAt = DateTime.fromMillisecondsSinceEpoch(0);
      }
      entries.add(
        MeshStoredContent(
          contentKey: contentKey,
          isExpression: false,
          label:
              metadata.label ??
              descriptor?.filename ??
              contentKey.substring(0, 8),
          sizeBytes: sizeBytes,
          complete: complete,
          seeding: seeding,
          modifiedAt: modifiedAt,
          guildId: metadata.guildId,
          channelId: metadata.channelId,
        ),
      );
    }
    entries.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    return entries;
  }

  Future<bool> deleteByContentKey(
    String contentKey, {
    bool deleteExternalData = false,
  }) async {
    if (!isMeshContentKey(contentKey)) {
      return false;
    }
    final Directory dir = Directory(p.join((await _root()).path, contentKey));
    if (!await dir.exists()) {
      return false;
    }
    final String? externalPath = await _readDataPath(dir);
    final String? storedGalleryId = await _readGalleryAssetId(dir);
    final String? galleryAssetId =
        storedGalleryId ??
        (externalPath == null
            ? null
            : await resolveAttachmentGalleryAssetId(externalPath));
    await dir.delete(recursive: true);
    if (deleteExternalData) {
      if (galleryAssetId != null || externalPath != null) {
        await deleteAttachmentGalleryAsset(galleryAssetId, path: externalPath);
      }
      if (externalPath != null) {
        await _deleteFileBestEffort(File(externalPath));
      }
    }
    return true;
  }

  Future<List<MeshChatAttachmentDescriptor>> listSeedingDescriptors() async {
    final List<MeshChatAttachmentDescriptor> result =
        <MeshChatAttachmentDescriptor>[];
    final Directory root = await _root();
    await for (final FileSystemEntity entity in root.list()) {
      if (entity is! Directory) {
        continue;
      }
      final File descriptorFile = File(p.join(entity.path, 'descriptor.json'));
      final File seedingFile = File(p.join(entity.path, 'seeding'));
      if (!await descriptorFile.exists() ||
          !await _hasData(entity) ||
          !await seedingFile.exists()) {
        continue;
      }
      try {
        result.add(
          MeshChatAttachmentDescriptor.decode(
            await descriptorFile.readAsString(),
          ),
        );
      } on Object {
        // Ignore corrupt local entries.
      }
    }
    return result;
  }

  Future<MeshChatAttachmentDescriptor?> currentDescriptor(
    MeshChatAttachmentRef ref,
  ) async {
    try {
      return await _readDescriptor(
        ref.meshMessageEventId,
        ref.meshAttachmentId,
      );
    } on MeshChatAttachmentUnknownException {
      return null;
    }
  }

  Future<Set<int>> storedChunkIndices(MeshChatAttachmentRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return <int>{};
    }
    final Directory chunks = Directory(p.join(dir.path, 'chunks'));
    if (!await chunks.exists()) {
      return <int>{};
    }
    final Set<int> indices = <int>{};
    await for (final FileSystemEntity entity in chunks.list()) {
      if (entity is! File) {
        continue;
      }
      final String name = p.basename(entity.path);
      if (!name.startsWith('chunk_')) {
        continue;
      }
      final int? index = int.tryParse(name.substring('chunk_'.length));
      if (index != null && index >= 0) {
        indices.add(index);
      }
    }
    return indices;
  }

  Future<bool> hasCompleteData(MeshChatAttachmentRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    return _hasData(dir);
  }

  Future<Uint8List?> readCompleteData(MeshChatAttachmentRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return null;
    }
    final File file = await _dataFileFor(dir);
    if (!await file.exists()) {
      return null;
    }
    return file.readAsBytes();
  }

  Future<String?> localDataPathForRef(MeshChatAttachmentRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return null;
    }
    final File file = await _dataFileFor(dir);
    return await file.exists() ? file.path : null;
  }

  Future<String?> localDataPathForContentKey(String contentKey) async {
    if (!isMeshContentKey(contentKey)) {
      return null;
    }
    final Directory dir = Directory(p.join((await _root()).path, contentKey));
    if (!await dir.exists()) {
      return null;
    }
    final File file = await _dataFileFor(dir);
    return await file.exists() ? file.path : null;
  }

  Future<bool> _setDataPathForRef(
    MeshChatAttachmentRef ref,
    String targetPath,
  ) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    final String normalized = p.normalize(targetPath.trim());
    if (normalized.isEmpty || !p.isAbsolute(normalized)) {
      return false;
    }
    final File target = File(normalized);
    if (!await target.exists()) {
      return false;
    }
    await _writeDataPath(dir, target.path);
    final File internalData = File(p.join(dir.path, 'data.bin'));
    if (internalData.absolute.path != target.absolute.path &&
        await internalData.exists()) {
      await internalData.delete();
    }
    return true;
  }

  Future<bool> adoptDataPathForRef(
    MeshChatAttachmentRef ref, {
    required String targetPath,
    String? galleryAssetId,
  }) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    final bool adopted = await _setDataPathForRef(ref, targetPath);
    if (!adopted) {
      return false;
    }
    final String providedId = galleryAssetId?.trim() ?? '';
    final String? resolvedId = providedId.isNotEmpty
        ? providedId
        : await resolveAttachmentGalleryAssetId(targetPath);
    if (resolvedId != null) {
      await _writeGalleryAssetId(dir, resolvedId);
    } else {
      await _clearGalleryAssetId(dir);
    }
    await _clearSourceUri(dir);
    return true;
  }

  Future<bool> moveDataForRef(
    MeshChatAttachmentRef ref, {
    required String targetPath,
  }) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    final File source = await _dataFileFor(dir);
    if (!await source.exists()) {
      return false;
    }
    final String normalized = p.normalize(targetPath.trim());
    if (normalized.isEmpty || !p.isAbsolute(normalized)) {
      return false;
    }
    if (source.absolute.path == normalized) {
      return true;
    }
    final bool sourceIsPrivate = await isPrivateAttachmentPath(source.path);
    final String? galleryAssetId = sourceIsPrivate
        ? null
        : await resolveAttachmentGalleryAssetId(source.path) ??
              await _readGalleryAssetId(dir);
    final File target = File(normalized);
    await target.parent.create(recursive: true);
    await source.copy(target.path);
    if (!await target.exists()) {
      return false;
    }
    if (!sourceIsPrivate) {
      final bool deleted = await deleteAttachmentGalleryAsset(
        galleryAssetId,
        path: source.path,
      );
      if (!deleted) {
        await _deleteTargetBestEffort(target);
        return false;
      }
    }
    await _deleteFileBestEffort(source);
    if (await source.exists()) {
      await _deleteTargetBestEffort(target);
      return false;
    }
    await _clearGalleryAssetId(dir);
    await _clearSourceUri(dir);
    final bool adopted = await _setDataPathForRef(ref, target.path);
    if (!adopted) {
      await _deleteTargetBestEffort(target);
      return false;
    }
    return true;
  }

  Future<void> migrateTransientDataPaths() async {
    final Directory root;
    try {
      root = await _root();
    } on Object {
      return;
    }
    if (!await root.exists()) {
      return;
    }
    await for (final FileSystemEntity entity in root.list()) {
      if (entity is! Directory || !isMeshContentKey(p.basename(entity.path))) {
        continue;
      }
      final File descriptorFile = File(p.join(entity.path, 'descriptor.json'));
      final MeshChatAttachmentDescriptor descriptor;
      try {
        descriptor = MeshChatAttachmentDescriptor.decode(
          await descriptorFile.readAsString(),
        );
      } on Object {
        continue;
      }
      if (attachmentUsesVisualGallery(
        filename: descriptor.filename,
        contentType: descriptor.contentType,
      )) {
        continue;
      }
      final String? externalPath = await _readDataPath(entity);
      if (externalPath == null ||
          !await isTemporaryAttachmentPath(externalPath)) {
        continue;
      }
      final File source = File(externalPath);
      if (!await source.exists()) {
        continue;
      }
      final File internalData = File(p.join(entity.path, 'data.bin'));
      try {
        if (!await internalData.exists()) {
          final File temp = File(p.join(entity.path, 'data.bin.tmp'));
          if (await temp.exists()) {
            await temp.delete();
          }
          await source.copy(temp.path);
          await temp.rename(internalData.path);
        }
        await _clearDataPath(entity);
        await _clearGalleryAssetId(entity);
        await _clearSourceUri(entity);
      } on FileSystemException {
        final File temp = File(p.join(entity.path, 'data.bin.tmp'));
        if (await temp.exists()) {
          try {
            await temp.delete();
          } on FileSystemException {
            // Ignore corrupt migration artifacts; next refresh retries.
          }
        }
      }
    }
  }

  Future<bool> isSeedingForRef(MeshChatAttachmentRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    return _isSeeding(dir);
  }

  Future<bool> setSeedingForRef(MeshChatAttachmentRef ref, bool seeding) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    if (seeding && !await _hasData(dir)) {
      return false;
    }
    await _setSeeding(dir, seeding);
    return seeding;
  }

  Future<void> _deleteChunks(Directory dir) async {
    final Directory chunks = Directory(p.join(dir.path, 'chunks'));
    if (await chunks.exists()) {
      await chunks.delete(recursive: true);
    }
  }

  @override
  Future<MeshAttachmentStatus> status(
    String messageEventId,
    String attachmentId,
  ) async {
    final Directory? dir = await _dirFor(messageEventId, attachmentId);
    if (dir == null) {
      throw const MeshChatAttachmentUnknownException();
    }
    final MeshChatAttachmentDescriptor descriptor = await _readDescriptor(
      messageEventId,
      attachmentId,
    );
    final bool complete = await _hasData(dir);
    final int received = complete
        ? descriptor.chunkCount
        : await _receivedChunks(dir);
    final MeshAttachmentAvailability availability = complete
        ? MeshAttachmentAvailability.complete
        : received > 0
        ? MeshAttachmentAvailability.partial
        : MeshAttachmentAvailability.notDownloaded;
    return MeshAttachmentStatus(
      receivedChunks: received,
      chunkCount: descriptor.chunkCount,
      availability: availability,
      seeding: await _isSeeding(dir),
    );
  }

  @override
  Future<Uint8List?> serveChunk(
    String messageEventId,
    String attachmentId,
    int index,
  ) async {
    final Directory? dir = await _dirFor(messageEventId, attachmentId);
    if (dir == null) {
      return null;
    }
    if (!await _isSeeding(dir)) {
      return null;
    }
    final File data = await _dataFileFor(dir);
    if (!await data.exists()) {
      return null;
    }
    final MeshChatAttachmentDescriptor descriptor = await _readDescriptor(
      messageEventId,
      attachmentId,
    );
    if (index < 0 || index >= descriptor.chunkCount) {
      return null;
    }
    final int offset = index * descriptor.chunkSize;
    final int length = descriptor.size - offset;
    if (offset < 0 || length <= 0) {
      return null;
    }
    final int take = length < descriptor.chunkSize
        ? length
        : descriptor.chunkSize;
    final RandomAccessFile raf = await data.open();
    try {
      await raf.setPosition(offset);
      return await raf.read(take);
    } finally {
      await raf.close();
    }
  }

  @override
  Future<bool> storeChunk(
    String messageEventId,
    String attachmentId,
    int index,
    Uint8List data,
  ) async {
    final Directory? dir = await _dirFor(messageEventId, attachmentId);
    if (dir == null) {
      return false;
    }
    final MeshChatAttachmentDescriptor descriptor = await _readDescriptor(
      messageEventId,
      attachmentId,
    );
    if (index < 0 || index >= descriptor.chunkCount) {
      return false;
    }
    final int offset = index * descriptor.chunkSize;
    final int remaining = descriptor.size - offset;
    final int expected = remaining < descriptor.chunkSize
        ? remaining
        : descriptor.chunkSize;
    if (data.length != expected) {
      return false;
    }
    if (index < descriptor.chunkHashes.length) {
      final String actual = await meshContentSha256Hex(data);
      if (actual != descriptor.chunkHashes[index]) {
        return false;
      }
    }
    final Directory chunks = Directory(p.join(dir.path, 'chunks'));
    if (!await chunks.exists()) {
      await chunks.create(recursive: true);
    }
    final File chunk = File(p.join(chunks.path, 'chunk_$index'));
    if (await chunk.exists()) {
      final Uint8List existing = await chunk.readAsBytes();
      return _bytesEqual(existing, data);
    }
    await chunk.writeAsBytes(data, flush: true);
    return true;
  }

  @override
  Future<MeshAttachmentDownloadResult> finishDownload(
    String messageEventId,
    String attachmentId,
  ) async {
    final Directory? dir = await _dirFor(messageEventId, attachmentId);
    if (dir == null) {
      return MeshAttachmentDownloadResult.unknownAttachment;
    }
    final MeshChatAttachmentDescriptor descriptor = await _readDescriptor(
      messageEventId,
      attachmentId,
    );
    if (await _hasData(dir)) {
      await _setSeeding(dir, true);
      return MeshAttachmentDownloadResult.complete;
    }
    final Directory chunks = Directory(p.join(dir.path, 'chunks'));
    if (descriptor.chunkCount == 0) {
      final Uint8List empty = Uint8List(0);
      final String hash = await _sha256Hex(empty);
      if (hash != descriptor.sha256) {
        return MeshAttachmentDownloadResult.corrupt;
      }
      await _writeComplete(dir, empty);
      await _setSeeding(dir, true);
      return MeshAttachmentDownloadResult.complete;
    }
    final List<Uint8List> parts = <Uint8List>[];
    for (int i = 0; i < descriptor.chunkCount; i++) {
      final File chunk = File(p.join(chunks.path, 'chunk_$i'));
      if (!await chunk.exists()) {
        return MeshAttachmentDownloadResult.incomplete;
      }
      parts.add(await chunk.readAsBytes());
    }
    final BytesBuilder builder = BytesBuilder(copy: false);
    for (final Uint8List part in parts) {
      builder.add(part);
    }
    final Uint8List assembled = builder.takeBytes();
    final String hash = await _sha256Hex(assembled);
    if (hash != descriptor.sha256 || assembled.length != descriptor.size) {
      await _deleteChunks(dir);
      return MeshAttachmentDownloadResult.corrupt;
    }
    await _writeComplete(dir, assembled);
    await _deleteChunks(dir);
    await _setSeeding(dir, true);
    return MeshAttachmentDownloadResult.complete;
  }

  Future<void> _writeComplete(Directory dir, Uint8List data) async {
    final File temp = File(p.join(dir.path, 'data.bin.tmp'));
    await temp.writeAsBytes(data, flush: true);
    await temp.rename(p.join(dir.path, 'data.bin'));
    await _clearDataPath(dir);
  }

  static bool _bytesEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) {
      return false;
    }
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}

/// Routes content-plane calls for chat attachments to [chat] and everything
/// else to the native mesh store [native].
class MeshChatCompositeContentStore implements MeshContentStore {
  const MeshChatCompositeContentStore({
    required this.chat,
    required this.expressions,
    required this.native,
  });

  final MeshChatAttachmentStore chat;
  final MeshExpressionStore expressions;
  final MeshContentStore native;

  bool _isChat(String messageEventId) =>
      MeshChatAttachmentRef.isChatMeshMessageId(messageEventId);

  bool _isExpression(String messageEventId) =>
      MeshExpressionRef.isExpressionMeshMessageId(messageEventId);

  @override
  Future<MeshAttachmentStatus> status(
    String messageEventId,
    String attachmentId,
  ) {
    if (_isChat(messageEventId)) {
      return chat.status(messageEventId, attachmentId);
    }
    if (_isExpression(messageEventId)) {
      return expressions.status(messageEventId, attachmentId);
    }
    return native.status(messageEventId, attachmentId);
  }

  @override
  Future<Uint8List?> serveChunk(
    String messageEventId,
    String attachmentId,
    int index,
  ) {
    if (_isChat(messageEventId)) {
      return chat.serveChunk(messageEventId, attachmentId, index);
    }
    if (_isExpression(messageEventId)) {
      return expressions.serveChunk(messageEventId, attachmentId, index);
    }
    return native.serveChunk(messageEventId, attachmentId, index);
  }

  @override
  Future<bool> storeChunk(
    String messageEventId,
    String attachmentId,
    int index,
    Uint8List data,
  ) {
    if (_isChat(messageEventId)) {
      return chat.storeChunk(messageEventId, attachmentId, index, data);
    }
    if (_isExpression(messageEventId)) {
      return expressions.storeChunk(messageEventId, attachmentId, index, data);
    }
    return native.storeChunk(messageEventId, attachmentId, index, data);
  }

  @override
  Future<MeshAttachmentDownloadResult> finishDownload(
    String messageEventId,
    String attachmentId,
  ) {
    if (_isChat(messageEventId)) {
      return chat.finishDownload(messageEventId, attachmentId);
    }
    if (_isExpression(messageEventId)) {
      return expressions.finishDownload(messageEventId, attachmentId);
    }
    return native.finishDownload(messageEventId, attachmentId);
  }
}

Future<String> _sha256Hex(List<int> bytes) async {
  final Hash hash = await Sha256().hash(bytes);
  final StringBuffer out = StringBuffer();
  for (final int byte in hash.bytes) {
    out.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return out.toString();
}
