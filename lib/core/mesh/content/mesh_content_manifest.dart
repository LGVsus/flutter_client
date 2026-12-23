import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const int kMeshContentChunkHashHexLength = 64;
const int kMeshContentMaxBitfieldBytes = 4096;

final RegExp _kSha256HexPattern = RegExp(r'^[0-9a-f]{64}$');
final RegExp _kBitfieldPattern = RegExp(r'^[A-Za-z0-9_-]+$');

bool isValidMeshContentHashHex(Object? value) =>
    value is String && _kSha256HexPattern.hasMatch(value);

Future<String> meshContentSha256Hex(List<int> bytes) async {
  final Hash hash = await Sha256().hash(bytes);
  final StringBuffer out = StringBuffer();
  for (final int byte in hash.bytes) {
    out.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return out.toString();
}

Future<List<String>> meshContentChunkHashes(
  Uint8List bytes,
  int chunkSize,
) async {
  if (chunkSize <= 0) {
    throw ArgumentError.value(chunkSize, 'chunkSize');
  }
  if (bytes.isEmpty) {
    return <String>[];
  }
  final List<String> hashes = <String>[];
  for (int offset = 0; offset < bytes.length; offset += chunkSize) {
    final int end = offset + chunkSize < bytes.length
        ? offset + chunkSize
        : bytes.length;
    hashes.add(
      await meshContentSha256Hex(Uint8List.sublistView(bytes, offset, end)),
    );
  }
  return hashes;
}

Future<String> meshContentMerkleRoot(List<String> chunkHashesHex) async {
  if (chunkHashesHex.isEmpty) {
    return meshContentSha256Hex(const <int>[]);
  }
  List<Uint8List> level = <Uint8List>[
    for (final String hash in chunkHashesHex) _hexToBytes(hash),
  ];
  while (level.length > 1) {
    final List<Uint8List> next = <Uint8List>[];
    for (int i = 0; i < level.length; i += 2) {
      final Uint8List left = level[i];
      final Uint8List right = i + 1 < level.length ? level[i + 1] : left;
      final Uint8List combined = Uint8List(left.length + right.length)
        ..setRange(0, left.length, left)
        ..setRange(left.length, left.length + right.length, right);
      final Hash hash = await Sha256().hash(combined);
      next.add(Uint8List.fromList(hash.bytes));
    }
    level = next;
  }
  final StringBuffer out = StringBuffer();
  for (final int byte in level.single) {
    out.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return out.toString();
}

Uint8List _hexToBytes(String hex) {
  if (!isValidMeshContentHashHex(hex)) {
    throw FormatException('Invalid SHA-256 hex', hex);
  }
  final Uint8List bytes = Uint8List(32);
  for (int i = 0; i < 32; i++) {
    bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return bytes;
}


String encodeMeshContentBitfield(Set<int> indices, int chunkCount) {
  if (chunkCount <= 0) {
    return '';
  }
  final int byteCount = (chunkCount + 7) ~/ 8;
  if (byteCount > kMeshContentMaxBitfieldBytes) {
    throw ArgumentError.value(chunkCount, 'chunkCount');
  }
  final Uint8List bits = Uint8List(byteCount);
  for (final int index in indices) {
    if (index < 0 || index >= chunkCount) {
      throw RangeError.range(index, 0, chunkCount - 1, 'index');
    }
    bits[index ~/ 8] |= 1 << (index % 8);
  }
  return base64Url.encode(bits).replaceAll('=', '');
}

Set<int> decodeMeshContentBitfield(String encoded, int chunkCount) {
  if (chunkCount <= 0 || encoded.isEmpty) {
    return <int>{};
  }
  if (!_kBitfieldPattern.hasMatch(encoded)) {
    throw const FormatException('Invalid mesh content bitfield');
  }
  final int charCount = (encoded.length + 3) ~/ 4 * 4;
  final List<int> bytes;
  try {
    bytes = base64Url.decode(encoded.padRight(charCount, '='));
  } on FormatException {
    throw const FormatException('Invalid mesh content bitfield');
  }
  if (bytes.length > kMeshContentMaxBitfieldBytes ||
      bytes.length != (chunkCount + 7) ~/ 8) {
    throw const FormatException('Invalid mesh content bitfield');
  }
  final Set<int> indices = <int>{};
  for (int index = 0; index < chunkCount; index++) {
    if ((bytes[index ~/ 8] & (1 << (index % 8))) != 0) {
      indices.add(index);
    }
  }
  return indices;
}
