import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_service.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_metadata.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const int kMeshExpressionChunkBytes = 256 * 1024;
const int kMeshExpressionMaxBytes = 8 * 1024 * 1024;
const int kMeshEmojiRequestSize = 160;
const int kMeshStickerRequestSize = 320;
const String _kExpressionMessageIdPrefix = 'expx_';
final RegExp _kExpressionMessageIdPattern = RegExp(
  r'^expx_[0-9a-f]{64}$',
);

enum MeshExpressionKind {
  emoji('emoji', kMeshEmojiRequestSize),
  sticker('sticker', kMeshStickerRequestSize);

  const MeshExpressionKind(this.wireName, this.requestSize);

  final String wireName;
  final int requestSize;

  static MeshExpressionKind? parse(Object? value) {
    return switch (value) {
      'emoji' => MeshExpressionKind.emoji,
      'sticker' => MeshExpressionKind.sticker,
      _ => null,
    };
  }
}

class MeshExpressionUnknownException implements Exception {
  const MeshExpressionUnknownException();
}

class MeshExpressionRef {
  const MeshExpressionRef({
    required this.kind,
    required this.expressionId,
    required this.animated,
    required this.contentKey,
  });

  final MeshExpressionKind kind;
  final String expressionId;
  final bool animated;
  final String contentKey;

  String get meshMessageEventId => '$_kExpressionMessageIdPrefix$contentKey';
  String get meshAttachmentId => 'expr_${contentKey.substring(0, 32)}';
  String get filename =>
      '${kind.wireName}_${expressionId}_${animated ? 'a' : 's'}_${kind.requestSize}.webp';
  String get contentType => 'image/webp';

  static Future<MeshExpressionRef> create({
    required MeshExpressionKind kind,
    required String expressionId,
    required bool animated,
  }) async {
    final List<int> input = utf8.encode(
      'fluxer-expression-v1\n${kind.wireName}\n$expressionId\n'
      '${animated ? 'animated' : 'static'}\n${kind.requestSize}',
    );
    final String key = await _sha256Hex(input);
    return MeshExpressionRef(
      kind: kind,
      expressionId: expressionId,
      animated: animated,
      contentKey: key,
    );
  }

  static bool isExpressionMeshMessageId(String messageEventId) =>
      _kExpressionMessageIdPattern.hasMatch(messageEventId);
}

class MeshExpressionDescriptor {
  const MeshExpressionDescriptor({
    required this.messageEventId,
    required this.attachmentId,
    required this.kind,
    required this.expressionId,
    required this.animated,
    required this.filename,
    required this.contentType,
    required this.size,
    required this.sha256,
    required this.chunkSize,
    required this.chunkCount,
  });

  final String messageEventId;
  final String attachmentId;
  final MeshExpressionKind kind;
  final String expressionId;
  final bool animated;
  final String filename;
  final String contentType;
  final int size;
  final String sha256;
  final int chunkSize;
  final int chunkCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'message_event_id': messageEventId,
    'attachment_id': attachmentId,
    'kind': kind.wireName,
    'expression_id': expressionId,
    'animated': animated,
    'filename': filename,
    'content_type': contentType,
    'size': size,
    'sha256': sha256,
    'chunk_size': chunkSize,
    'chunk_count': chunkCount,
  };

  String encode() => jsonEncode(toJson());

  factory MeshExpressionDescriptor.fromJson(Map<String, Object?> json) {
    final Object? messageEventId = json['message_event_id'];
    final Object? attachmentId = json['attachment_id'];
    final MeshExpressionKind? kind = MeshExpressionKind.parse(json['kind']);
    final Object? expressionId = json['expression_id'];
    final Object? animated = json['animated'];
    final Object? filename = json['filename'];
    final Object? contentType = json['content_type'];
    final Object? size = json['size'];
    final Object? sha256 = json['sha256'];
    final Object? chunkSize = json['chunk_size'];
    final Object? chunkCount = json['chunk_count'];
    if (messageEventId is! String ||
        attachmentId is! String ||
        kind == null ||
        expressionId is! String ||
        expressionId.isEmpty ||
        expressionId.length > 64 ||
        animated is! bool ||
        filename is! String ||
        filename.isEmpty ||
        contentType is! String ||
        contentType.isEmpty ||
        size is! int ||
        size < 0 ||
        size > kMeshExpressionMaxBytes ||
        sha256 is! String ||
        sha256.length != 64 ||
        chunkSize is! int ||
        chunkSize <= 0 ||
        chunkSize > kMeshExpressionChunkBytes ||
        chunkCount is! int ||
        chunkCount < 0 ||
        chunkCount > kMeshExpressionMaxBytes ~/ chunkSize + 1) {
      throw const FormatException('Invalid mesh expression descriptor');
    }
    return MeshExpressionDescriptor(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      kind: kind,
      expressionId: expressionId,
      animated: animated,
      filename: filename,
      contentType: contentType,
      size: size,
      sha256: sha256,
      chunkSize: chunkSize,
      chunkCount: chunkCount,
    );
  }

  static MeshExpressionDescriptor decode(String encoded) {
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
    return MeshExpressionDescriptor.fromJson(map);
  }
}

class MeshExpressionStore implements MeshContentStore {
  MeshExpressionStore(this._userId);

  final String _userId;
  Future<Directory>? _rootFuture;

  Future<Directory> _root() {
    return _rootFuture ??= _createRoot();
  }

  Future<Directory> _createRoot() async {
    final Directory support = await getApplicationSupportDirectory();
    final String userHash = (await _sha256Hex(
      utf8.encode(_userId),
    )).substring(0, 32);
    final Directory dir = Directory(
      p.join(support.path, 'mesh_expressions', userHash),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String? _keyFromMessageEventId(String messageEventId) {
    if (!MeshExpressionRef.isExpressionMeshMessageId(messageEventId)) {
      return null;
    }
    return messageEventId.substring(_kExpressionMessageIdPrefix.length);
  }

  Future<Directory?> _dirFor(String messageEventId, String attachmentId) async {
    final String? key = _keyFromMessageEventId(messageEventId);
    if (key == null || attachmentId != 'expr_${key.substring(0, 32)}') {
      return null;
    }
    final Directory dir = Directory(p.join((await _root()).path, key));
    if (!await dir.exists()) {
      return null;
    }
    return dir;
  }

  Future<MeshExpressionDescriptor> _readDescriptor(
    String messageEventId,
    String attachmentId,
  ) async {
    final Directory? dir = await _dirFor(messageEventId, attachmentId);
    if (dir == null) {
      throw const MeshExpressionUnknownException();
    }
    final File file = File(p.join(dir.path, 'descriptor.json'));
    if (!await file.exists()) {
      throw const MeshExpressionUnknownException();
    }
    try {
      return MeshExpressionDescriptor.decode(await file.readAsString());
    } on Object {
      throw const MeshExpressionUnknownException();
    }
  }

  Future<void> _writeDescriptor(
    Directory dir,
    MeshExpressionDescriptor descriptor,
  ) async {
    final File temp = File(p.join(dir.path, 'descriptor.json.tmp'));
    await temp.writeAsString(descriptor.encode(), flush: true);
    await temp.rename(p.join(dir.path, 'descriptor.json'));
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

  Future<void> _setSeeding(Directory dir, {required bool seeding}) async {
    final File flag = File(p.join(dir.path, 'seeding'));
    if (seeding) {
      await flag.writeAsString('1', flush: true);
    } else if (await flag.exists()) {
      await flag.delete();
    }
  }

  Future<Directory> _ensureRefDir(MeshExpressionRef ref) async {
    final Directory dir = Directory(
      p.join((await _root()).path, ref.contentKey),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<MeshExpressionDescriptor> importBytes({
    required MeshExpressionRef ref,
    required Uint8List data,
    bool seed = true,
    String? guildId,
    String? name,
  }) async {
    if (data.length > kMeshExpressionMaxBytes) {
      throw const FormatException('Mesh expression exceeds maximum size');
    }
    final String sha256 = await _sha256Hex(data);
    final int chunkCount = data.isEmpty
        ? 0
        : (data.length + kMeshExpressionChunkBytes - 1) ~/
              kMeshExpressionChunkBytes;
    final MeshExpressionDescriptor descriptor = MeshExpressionDescriptor(
      messageEventId: ref.meshMessageEventId,
      attachmentId: ref.meshAttachmentId,
      kind: ref.kind,
      expressionId: ref.expressionId,
      animated: ref.animated,
      filename: ref.filename,
      contentType: ref.contentType,
      size: data.length,
      sha256: sha256,
      chunkSize: kMeshExpressionChunkBytes,
      chunkCount: chunkCount,
    );
    final Directory dir = await _ensureRefDir(ref);
    final File dataFile = File(p.join(dir.path, 'data.bin'));
    final File temp = File(p.join(dir.path, 'data.bin.tmp'));
    await temp.writeAsBytes(data, flush: true);
    await temp.rename(dataFile.path);
    await _writeDescriptor(dir, descriptor);
    await updateMeshSpaceMetadata(dir, guildId: guildId, label: name);
    await _deleteChunks(dir);
    await _setSeeding(dir, seeding: seed);
    return descriptor;
  }

  Future<void> rememberDescriptor(
    MeshExpressionDescriptor descriptor, {
    String? guildId,
    String? name,
  }) async {
    final String? key = _keyFromMessageEventId(descriptor.messageEventId);
    if (key == null ||
        descriptor.attachmentId != 'expr_${key.substring(0, 32)}') {
      throw const FormatException('Descriptor does not use expression ids');
    }
    final Directory dir = Directory(p.join((await _root()).path, key));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    await _writeDescriptor(dir, descriptor);
    await updateMeshSpaceMetadata(dir, guildId: guildId, label: name);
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
      final File dataFile = File(p.join(entity.path, 'data.bin'));
      final File seedingFile = File(p.join(entity.path, 'seeding'));
      MeshExpressionDescriptor? descriptor;
      if (await descriptorFile.exists()) {
        try {
          descriptor = MeshExpressionDescriptor.decode(
            await descriptorFile.readAsString(),
          );
        } on Object {
          descriptor = null;
        }
      }
      final MeshSpaceMetadata metadata = await readMeshSpaceMetadata(entity);
      final int sizeBytes = await meshDirectorySize(entity);
      final bool complete = await dataFile.exists();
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
          isExpression: true,
          label: metadata.label ?? descriptor?.expressionId ?? contentKey.substring(0, 8),
          sizeBytes: sizeBytes,
          complete: complete,
          seeding: seeding,
          modifiedAt: modifiedAt,
          guildId: metadata.guildId,
          expressionKind: descriptor?.kind.wireName,
          expressionId: descriptor?.expressionId,
          animated: descriptor?.animated ?? false,
        ),
      );
    }
    entries.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    return entries;
  }

  Future<bool> deleteByContentKey(String contentKey) async {
    if (!isMeshContentKey(contentKey)) {
      return false;
    }
    final Directory dir = Directory(p.join((await _root()).path, contentKey));
    if (!await dir.exists()) {
      return false;
    }
    await dir.delete(recursive: true);
    return true;
  }

  Future<List<MeshExpressionDescriptor>> listSeedingDescriptors() async {
    final List<({MeshExpressionDescriptor descriptor, DateTime modified})>
    entries = <({MeshExpressionDescriptor descriptor, DateTime modified})>[];
    final Directory root = await _root();
    await for (final FileSystemEntity entity in root.list()) {
      if (entity is! Directory) {
        continue;
      }
      final File descriptorFile = File(p.join(entity.path, 'descriptor.json'));
      final File dataFile = File(p.join(entity.path, 'data.bin'));
      final File seedingFile = File(p.join(entity.path, 'seeding'));
      if (!await descriptorFile.exists() ||
          !await dataFile.exists() ||
          !await seedingFile.exists()) {
        continue;
      }
      try {
        final MeshExpressionDescriptor descriptor =
            MeshExpressionDescriptor.decode(
              await descriptorFile.readAsString(),
            );
        final FileStat stat = await seedingFile.stat();
        entries.add((descriptor: descriptor, modified: stat.modified));
      } on Object {
        // Ignore corrupt local entries.
      }
    }
    entries.sort(
      (a, b) => b.modified.compareTo(a.modified),
    );
    return <MeshExpressionDescriptor>[
      for (final entry in entries) entry.descriptor,
    ];
  }

  Future<MeshExpressionDescriptor?> currentDescriptor(
    MeshExpressionRef ref,
  ) async {
    try {
      return await _readDescriptor(
        ref.meshMessageEventId,
        ref.meshAttachmentId,
      );
    } on MeshExpressionUnknownException {
      return null;
    }
  }

  Future<File?> completeDataFile(MeshExpressionRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return null;
    }
    final File file = File(p.join(dir.path, 'data.bin'));
    return await file.exists() ? file : null;
  }

  Future<Uint8List?> readCompleteData(MeshExpressionRef ref) async {
    final File? file = await completeDataFile(ref);
    return file?.readAsBytes();
  }

  Future<bool> isSeedingForRef(MeshExpressionRef ref) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    return _isSeeding(dir);
  }

  Future<bool> setSeedingForRef(
    MeshExpressionRef ref, {
    required bool seeding,
  }) async {
    final Directory? dir = await _dirFor(
      ref.meshMessageEventId,
      ref.meshAttachmentId,
    );
    if (dir == null) {
      return false;
    }
    if (seeding) {
      final File data = File(p.join(dir.path, 'data.bin'));
      if (!await data.exists()) {
        return false;
      }
    }
    await _setSeeding(dir, seeding: seeding);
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
      throw const MeshExpressionUnknownException();
    }
    final MeshExpressionDescriptor descriptor = await _readDescriptor(
      messageEventId,
      attachmentId,
    );
    final bool complete = await File(p.join(dir.path, 'data.bin')).exists();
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
    final File data = File(p.join(dir.path, 'data.bin'));
    if (!await data.exists()) {
      return null;
    }
    final MeshExpressionDescriptor descriptor = await _readDescriptor(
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
    final MeshExpressionDescriptor descriptor = await _readDescriptor(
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
    final MeshExpressionDescriptor descriptor = await _readDescriptor(
      messageEventId,
      attachmentId,
    );
    if (await File(p.join(dir.path, 'data.bin')).exists()) {
      await _setSeeding(dir, seeding: true);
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
      await _setSeeding(dir, seeding: true);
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
    await _setSeeding(dir, seeding: true);
    return MeshAttachmentDownloadResult.complete;
  }

  Future<void> _writeComplete(Directory dir, Uint8List data) async {
    final File temp = File(p.join(dir.path, 'data.bin.tmp'));
    await temp.writeAsBytes(data, flush: true);
    await temp.rename(p.join(dir.path, 'data.bin'));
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

Future<String> _sha256Hex(List<int> bytes) async {
  final Hash hash = await Sha256().hash(bytes);
  final StringBuffer out = StringBuffer();
  for (final int byte in hash.bytes) {
    out.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return out.toString();
}
