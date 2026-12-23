import 'dart:convert';
import 'dart:typed_data';

import 'package:fluxer_app/core/mesh/content/mesh_content_manifest.dart';

/// Wire protocol of the mesh content plane.
///
/// Attachment bytes never travel through the relay. Peers find each other with
/// small JSON signals ([MeshContentSignal]) sent over a signaling channel, then
/// exchange chunks over a WebRTC data channel using the control messages and
/// binary frames defined here.

/// Largest payload of one data channel frame. Chunks are split into frames of
/// this size because browsers and native stacks disagree on the maximum SCTP
/// message size; 16 KiB is accepted everywhere.
const int kMeshContentFrameBytes = 16 * 1024;

/// Upper bound of one attachment chunk (matches the Kotlin core's default).
const int kMeshContentMaxChunkBytes = 256 * 1024;

/// Upper bound of one serialized signal, to stay below relay event limits.
const int kMeshContentMaxSignalBytes = 16000;

const int kMeshContentMaxIdLength = 128;

/// Maximum number of peer records carried by one PEX signal.
const int kMeshContentPexMaxPeers = 8;

const int kMeshContentPexMaxDescriptorLength = 8192;

final RegExp _kPexNodeIdPattern = RegExp(r'^node_[0-9a-f]{32}$');
final RegExp _kPexBase64UrlPattern = RegExp(r'^[A-Za-z0-9_-]+$');

const int _kFrameTypeData = 1;
const int _kFrameHeaderBytes = 6;
const int _kMaxRequestId = 0xFFFFFFFF;

bool isValidMeshContentId(Object? value) {
  return value is String &&
      value.isNotEmpty &&
      value.length <= kMeshContentMaxIdLength;
}

class MeshContentCandidate {
  const MeshContentCandidate({
    required this.candidate,
    this.sdpMid,
    this.sdpMLineIndex,
  });

  final String candidate;
  final String? sdpMid;
  final int? sdpMLineIndex;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'candidate': candidate,
      'sdpMid': sdpMid,
      'sdpMLineIndex': sdpMLineIndex,
    };
  }
}

/// Signals exchanged through the signaling channel (never carry file bytes).
sealed class MeshContentSignal {
  const MeshContentSignal();

  Map<String, Object?> toJson();
}

/// "Does anyone claim to hold the complete file?" — answered only by seeders.
final class MeshContentHaveQuery extends MeshContentSignal {
  const MeshContentHaveQuery({
    required this.queryId,
    required this.messageEventId,
    required this.attachmentId,
  });

  final String queryId;
  final String messageEventId;
  final String attachmentId;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      't': 'have-q',
      'q': queryId,
      'm': messageEventId,
      'a': attachmentId,
    };
  }
}

/// Claim of possession. No proof is required; peers are pseudonymous.
final class MeshContentHaveAnswer extends MeshContentSignal {
  const MeshContentHaveAnswer({required this.queryId});

  final String queryId;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{'t': 'have-a', 'q': queryId};
  }
}

final class MeshContentOffer extends MeshContentSignal {
  const MeshContentOffer({required this.sessionId, required this.sdp});

  final String sessionId;
  final String sdp;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{'t': 'offer', 's': sessionId, 'sdp': sdp};
  }
}

final class MeshContentAnswer extends MeshContentSignal {
  const MeshContentAnswer({required this.sessionId, required this.sdp});

  final String sessionId;
  final String sdp;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{'t': 'answer', 's': sessionId, 'sdp': sdp};
  }
}

final class MeshContentIce extends MeshContentSignal {
  const MeshContentIce({required this.sessionId, required this.candidate});

  final String sessionId;
  final MeshContentCandidate? candidate;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      't': 'ice',
      's': sessionId,
      'c': candidate?.toJson(),
    };
  }
}

/// Peer record exchanged through PEX. It is signed by [signingPublicKey] over
/// [meshContentPexSigningText] and only valid for [contentKey].
final class MeshContentPexPeer {
  const MeshContentPexPeer({
    required this.nodeId,
    required this.signingPublicKey,
    required this.role,
    required this.bitfield,
    required this.descriptor,
    required this.signature,
  });

  final String nodeId;
  final String signingPublicKey;
  final String role;
  final String? bitfield;
  final String descriptor;
  final String signature;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'n': nodeId,
      'k': signingPublicKey,
      'r': role,
      'b': bitfield,
      'd': descriptor,
      'g': signature,
    };
  }

  static MeshContentPexPeer? fromJson(Map<Object?, Object?> value) {
    final Object? nodeId = value['n'];
    final Object? signingPublicKey = value['k'];
    final Object? role = value['r'];
    final Object? bitfield = value['b'];
    final Object? descriptor = value['d'];
    final Object? signature = value['g'];
    if (nodeId is! String ||
        !_kPexNodeIdPattern.hasMatch(nodeId) ||
        signingPublicKey is! String ||
        signingPublicKey.length != 43 ||
        !_kPexBase64UrlPattern.hasMatch(signingPublicKey) ||
        (role != 'seed' && role != 'leech') ||
        (bitfield != null && !_isValidPexBitfield(bitfield)) ||
        descriptor is! String ||
        descriptor.isEmpty ||
        descriptor.length > kMeshContentPexMaxDescriptorLength ||
        signature is! String ||
        !_isValidPexSignature(signature)) {
      return null;
    }
    return MeshContentPexPeer(
      nodeId: nodeId,
      signingPublicKey: signingPublicKey,
      role: role as String,
      bitfield: bitfield as String?,
      descriptor: descriptor,
      signature: signature,
    );
  }
}

bool _isValidPexBitfield(Object? value) {
  return value is String &&
      (value.isEmpty ||
          (value.length <= 5500 && _kPexBase64UrlPattern.hasMatch(value)));
}

bool _isValidPexSignature(String value) {
  const String prefix = 'ed25519:';
  if (!value.startsWith(prefix)) {
    return false;
  }
  final String raw = value.substring(prefix.length);
  return raw.length == 86 && _kPexBase64UrlPattern.hasMatch(raw);
}

/// Canonical bytes signed by a peer when exchanging PEX records.
String meshContentPexSigningText({
  required String contentKey,
  required String nodeId,
  required String signingPublicKey,
  required String role,
  required String? bitfield,
  required String descriptor,
}) {
  return 'fluxer-pex-v1\n'
      '$contentKey\n'
      '$nodeId\n'
      '$signingPublicKey\n'
      '$role\n'
      '${bitfield ?? ''}\n'
      '$descriptor';
}

/// Signed list of peers known to hold chunks of [contentKey].
final class MeshContentPex extends MeshContentSignal {
  const MeshContentPex({required this.contentKey, required this.peers});

  final String contentKey;
  final List<MeshContentPexPeer> peers;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      't': 'pex',
      'c': contentKey,
      'p': <Map<String, Object?>>[
        for (final MeshContentPexPeer peer in peers) peer.toJson(),
      ],
    };
  }
}

Map<String, Object?>? _stringKeyedMap(Object? value) {
  if (value is! Map) {
    return null;
  }
  final Map<String, Object?> out = <String, Object?>{};
  for (final MapEntry<Object?, Object?> entry in value.entries) {
    final Object? key = entry.key;
    if (key is String) {
      out[key] = entry.value;
    }
  }
  return out;
}

bool _isOptionalString(Object? value) => value == null || value is String;

MeshContentSignal? parseMeshContentSignal(Map<String, Object?> value) {
  final Object? sdp = value['sdp'];
  switch (value['t']) {
    case 'have-q':
      final Object? q = value['q'];
      final Object? m = value['m'];
      final Object? a = value['a'];
      if (!isValidMeshContentId(q) ||
          !isValidMeshContentId(m) ||
          !isValidMeshContentId(a)) {
        return null;
      }
      return MeshContentHaveQuery(
        queryId: q! as String,
        messageEventId: m! as String,
        attachmentId: a! as String,
      );
    case 'have-a':
      final Object? q = value['q'];
      if (!isValidMeshContentId(q)) {
        return null;
      }
      return MeshContentHaveAnswer(queryId: q! as String);
    case 'offer':
    case 'answer':
      final Object? s = value['s'];
      if (!isValidMeshContentId(s) || sdp is! String || sdp.isEmpty) {
        return null;
      }
      return value['t'] == 'offer'
          ? MeshContentOffer(sessionId: s! as String, sdp: sdp)
          : MeshContentAnswer(sessionId: s! as String, sdp: sdp);
    case 'pex':
      final Object? contentKey = value['c'];
      final Object? rawPeers = value['p'];
      if (!isValidMeshContentHashHex(contentKey) ||
          rawPeers is! List ||
          rawPeers.isEmpty ||
          rawPeers.length > kMeshContentPexMaxPeers) {
        return null;
      }
      final List<MeshContentPexPeer> peers = <MeshContentPexPeer>[];
      final Set<String> seen = <String>{};
      for (final Object? rawPeer in rawPeers) {
        final Map<String, Object?>? map = _stringKeyedMap(rawPeer);
        final MeshContentPexPeer? peer = map == null
            ? null
            : MeshContentPexPeer.fromJson(map);
        if (peer == null || !seen.add(peer.nodeId)) {
          return null;
        }
        peers.add(peer);
      }
      return MeshContentPex(
        contentKey: contentKey as String,
        peers: peers,
      );
    case 'ice':
      final Object? s = value['s'];
      if (!isValidMeshContentId(s)) {
        return null;
      }
      final Object? c = value['c'];
      if (c == null) {
        return MeshContentIce(sessionId: s! as String, candidate: null);
      }
      if (c is! Map<String, Object?>) {
        return null;
      }
      final Object? candidate = c['candidate'];
      final Object? sdpMid = c['sdpMid'];
      final Object? sdpMLineIndex = c['sdpMLineIndex'];
      if (candidate is! String ||
          !_isOptionalString(sdpMid) ||
          (sdpMLineIndex != null &&
              (sdpMLineIndex is! int || sdpMLineIndex < 0))) {
        return null;
      }
      return MeshContentIce(
        sessionId: s! as String,
        candidate: MeshContentCandidate(
          candidate: candidate,
          sdpMid: sdpMid as String?,
          sdpMLineIndex: sdpMLineIndex as int?,
        ),
      );
    default:
      return null;
  }
}

/// Control messages sent as text frames on the data channel.
sealed class MeshContentControl {
  const MeshContentControl();

  Map<String, Object?> toJson();

  String encode() => jsonEncode(toJson());
}

/// Request for one chunk. The response is binary frames with the same
/// [requestId] or a [MeshContentNak].
final class MeshContentGet extends MeshContentControl {
  const MeshContentGet({
    required this.requestId,
    required this.messageEventId,
    required this.attachmentId,
    required this.index,
  });

  final int requestId;
  final String messageEventId;
  final String attachmentId;
  final int index;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      't': 'get',
      'r': requestId,
      'm': messageEventId,
      'a': attachmentId,
      'i': index,
    };
  }
}

/// Negative answer: not seeding, unknown chunk or server busy.
final class MeshContentNak extends MeshContentControl {
  const MeshContentNak({required this.requestId});

  final int requestId;

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{'t': 'nak', 'r': requestId};
  }
}

bool _isRequestId(Object? value) {
  return value is int && value >= 0 && value <= _kMaxRequestId;
}

MeshContentControl? parseMeshContentControl(String text) {
  if (text.length > kMeshContentMaxSignalBytes) {
    return null;
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, Object?>) {
    return null;
  }
  final Object? r = decoded['r'];
  if (!_isRequestId(r)) {
    return null;
  }
  switch (decoded['t']) {
    case 'get':
      final Object? m = decoded['m'];
      final Object? a = decoded['a'];
      final Object? i = decoded['i'];
      if (!isValidMeshContentId(m) ||
          !isValidMeshContentId(a) ||
          i is! int ||
          i < 0) {
        return null;
      }
      return MeshContentGet(
        requestId: r! as int,
        messageEventId: m! as String,
        attachmentId: a! as String,
        index: i,
      );
    case 'nak':
      return MeshContentNak(requestId: r! as int);
    default:
      return null;
  }
}

/// One binary data frame: `[type=1][requestId u32 BE][final u8][payload]`.
class MeshContentFrame {
  const MeshContentFrame({
    required this.requestId,
    required this.isFinal,
    required this.payload,
  });

  final int requestId;
  final bool isFinal;
  final Uint8List payload;
}

/// Splits [data] into frames for [requestId]. Always returns at least one
/// frame, the last one marked final.
List<Uint8List> encodeMeshContentFrames(int requestId, Uint8List data) {
  if (!_isRequestId(requestId)) {
    throw RangeError.range(requestId, 0, _kMaxRequestId, 'requestId');
  }
  final List<Uint8List> frames = <Uint8List>[];
  int offset = 0;
  do {
    final int end = offset + kMeshContentFrameBytes < data.length
        ? offset + kMeshContentFrameBytes
        : data.length;
    final bool isFinal = end >= data.length;
    final Uint8List frame = Uint8List(_kFrameHeaderBytes + end - offset);
    final ByteData header = ByteData.sublistView(frame);
    header
      ..setUint8(0, _kFrameTypeData)
      ..setUint32(1, requestId)
      ..setUint8(5, isFinal ? 1 : 0);
    frame.setRange(_kFrameHeaderBytes, frame.length, data, offset);
    frames.add(frame);
    offset = end;
  } while (offset < data.length);
  return frames;
}

MeshContentFrame? decodeMeshContentFrame(Uint8List bytes) {
  if (bytes.length < _kFrameHeaderBytes ||
      bytes.length > _kFrameHeaderBytes + kMeshContentFrameBytes) {
    return null;
  }
  final ByteData header = ByteData.sublistView(bytes);
  if (header.getUint8(0) != _kFrameTypeData) {
    return null;
  }
  final int flag = header.getUint8(5);
  if (flag > 1) {
    return null;
  }
  return MeshContentFrame(
    requestId: header.getUint32(1),
    isFinal: flag == 1,
    payload: Uint8List.sublistView(bytes, _kFrameHeaderBytes),
  );
}

/// Reassembles the frames of one response. The data channel is ordered and
/// reliable, so frames of a request arrive in sequence.
class MeshContentAssembly {
  MeshContentAssembly({this.maxBytes = kMeshContentMaxChunkBytes});

  final int maxBytes;
  final BytesBuilder _buffer = BytesBuilder(copy: false);

  /// Adds [frame]. Returns the full chunk when the final frame arrives, null
  /// while more frames are expected. Throws [FormatException] past [maxBytes].
  Uint8List? add(MeshContentFrame frame) {
    if (_buffer.length + frame.payload.length > maxBytes) {
      throw const FormatException('Chunk exceeds the maximum size');
    }
    _buffer.add(frame.payload);
    return frame.isFinal ? _buffer.takeBytes() : null;
  }
}
