import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

const String kMeshSpaceMetadataFilename = 'mesh_space.json';
final RegExp _kContentKeyPattern = RegExp(r'^[0-9a-f]{64}$');

bool isMeshContentKey(String value) => _kContentKeyPattern.hasMatch(value);

enum MeshStorageScopeKind { guild, dm, unknown }

class MeshStorageScope {
  const MeshStorageScope({required this.kind, required this.id});

  const MeshStorageScope.guild(String guildId)
    : this(kind: MeshStorageScopeKind.guild, id: guildId);

  const MeshStorageScope.dm(String channelId)
    : this(kind: MeshStorageScopeKind.dm, id: channelId);

  final MeshStorageScopeKind kind;
  final String id;

  String get key => '${kind.name}:$id';

  @override
  bool operator ==(Object other) =>
      other is MeshStorageScope && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

class MeshSpaceMetadata {
  const MeshSpaceMetadata({this.guildId, this.channelId, this.label});

  final String? guildId;
  final String? channelId;
  final String? label;
}

class MeshStoredContent {
  const MeshStoredContent({
    required this.contentKey,
    required this.isExpression,
    required this.label,
    required this.sizeBytes,
    required this.complete,
    required this.seeding,
    required this.modifiedAt,
    this.guildId,
    this.channelId,
    this.expressionKind,
    this.expressionId,
    this.animated = false,
  });

  final String contentKey;
  final bool isExpression;
  final String label;
  final int sizeBytes;
  final bool complete;
  final bool seeding;
  final DateTime modifiedAt;
  final String? guildId;
  final String? channelId;
  final String? expressionKind;
  final String? expressionId;
  final bool animated;
}

String? _normalizedValue(Object? value, {int maxLength = 512}) {
  if (value is! String) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed.length <= maxLength ? trimmed : trimmed.substring(0, maxLength);
}

Future<MeshSpaceMetadata> readMeshSpaceMetadata(Directory dir) async {
  final File file = File(p.join(dir.path, kMeshSpaceMetadataFilename));
  if (!await file.exists()) {
    return const MeshSpaceMetadata();
  }
  try {
    final Object? parsed = jsonDecode(await file.readAsString());
    if (parsed is! Map<Object?, Object?>) {
      return const MeshSpaceMetadata();
    }
    return MeshSpaceMetadata(
      guildId: _normalizedValue(parsed['guild_id'], maxLength: 64),
      channelId: _normalizedValue(parsed['channel_id'], maxLength: 64),
      label: _normalizedValue(parsed['label']),
    );
  } on Object {
    return const MeshSpaceMetadata();
  }
}

Future<void> updateMeshSpaceMetadata(
  Directory dir, {
  String? guildId,
  String? channelId,
  String? label,
}) async {
  if (!await dir.exists()) {
    return;
  }
  final MeshSpaceMetadata existing = await readMeshSpaceMetadata(dir);
  final String? nextGuildId = _normalizedValue(guildId, maxLength: 64) ?? existing.guildId;
  final String? nextChannelId = _normalizedValue(channelId, maxLength: 64) ?? existing.channelId;
  final String? nextLabel = _normalizedValue(label) ?? existing.label;
  if (nextGuildId == existing.guildId &&
      nextChannelId == existing.channelId &&
      nextLabel == existing.label) {
    return;
  }
  final Map<String, Object?> json = <String, Object?>{
    if (nextGuildId != null) 'guild_id': nextGuildId,
    if (nextChannelId != null) 'channel_id': nextChannelId,
    if (nextLabel != null) 'label': nextLabel,
  };
  final File temp = File(p.join(dir.path, '$kMeshSpaceMetadataFilename.tmp'));
  final File target = File(p.join(dir.path, kMeshSpaceMetadataFilename));
  try {
    await temp.writeAsString(jsonEncode(json), flush: true);
    await temp.rename(target.path);
  } on Object {
    if (await temp.exists()) {
      try {
        await temp.delete();
      } on Object {
        // Metadata is best-effort; content remains usable without it.
      }
    }
  }
}

Future<int> meshDirectorySize(Directory dir) async {
  int total = 0;
  try {
    await for (final FileSystemEntity entity in dir.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is File) {
        try {
          total += await entity.length();
        } on Object {
          // Ignore files that disappear during the scan.
        }
      }
    }
  } on Object {
    return total;
  }
  return total;
}
