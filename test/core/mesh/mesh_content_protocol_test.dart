import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_protocol.dart';

Uint8List _bytes(int length) {
  return Uint8List.fromList(
    List<int>.generate(length, (int index) => index % 251),
  );
}

void main() {
  group('data frames', () {
    test('a chunk split into frames reassembles to the same bytes', () {
      final Uint8List chunk = _bytes(kMeshContentMaxChunkBytes);
      final List<Uint8List> frames = encodeMeshContentFrames(7, chunk);
      expect(
        frames.length,
        kMeshContentMaxChunkBytes ~/ kMeshContentFrameBytes,
      );

      final MeshContentAssembly assembly = MeshContentAssembly();
      Uint8List? result;
      for (final Uint8List raw in frames) {
        final MeshContentFrame? frame = decodeMeshContentFrame(raw);
        expect(frame, isNotNull);
        expect(frame!.requestId, 7);
        expect(result, isNull);
        result = assembly.add(frame);
      }
      expect(result, chunk);
    });

    test('an empty chunk is one final frame', () {
      final List<Uint8List> frames = encodeMeshContentFrames(1, Uint8List(0));
      expect(frames.length, 1);
      final MeshContentFrame frame = decodeMeshContentFrame(frames.single)!;
      expect(frame.isFinal, isTrue);
      expect(frame.payload, isEmpty);
    });

    test('the last frame is the only one marked final', () {
      final List<Uint8List> frames = encodeMeshContentFrames(
        9,
        _bytes(kMeshContentFrameBytes * 2 + 5),
      );
      expect(frames.length, 3);
      final List<bool> finals = <bool>[
        for (final Uint8List raw in frames)
          decodeMeshContentFrame(raw)!.isFinal,
      ];
      expect(finals, <bool>[false, false, true]);
    });

    test('malformed frames are rejected', () {
      expect(decodeMeshContentFrame(Uint8List(3)), isNull);
      expect(
        decodeMeshContentFrame(Uint8List.fromList(<int>[2, 0, 0, 0, 1, 1, 9])),
        isNull,
      );
      expect(
        decodeMeshContentFrame(Uint8List.fromList(<int>[1, 0, 0, 0, 1, 5, 9])),
        isNull,
      );
      expect(
        decodeMeshContentFrame(Uint8List(kMeshContentFrameBytes + 7)),
        isNull,
      );
    });

    test('reassembly refuses chunks larger than the limit', () {
      final MeshContentAssembly assembly = MeshContentAssembly(maxBytes: 10);
      final MeshContentFrame frame = MeshContentFrame(
        requestId: 1,
        isFinal: true,
        payload: _bytes(11),
      );
      expect(() => assembly.add(frame), throwsFormatException);
    });
  });

  group('control messages', () {
    test('get and nak round trip', () {
      final MeshContentControl? get = parseMeshContentControl(
        const MeshContentGet(
          requestId: 4,
          messageEventId: 'evt',
          attachmentId: 'att',
          index: 2,
        ).encode(),
      );
      expect(get, isA<MeshContentGet>());
      expect((get! as MeshContentGet).index, 2);

      final MeshContentControl? nak = parseMeshContentControl(
        const MeshContentNak(requestId: 4).encode(),
      );
      expect((nak! as MeshContentNak).requestId, 4);
    });

    test('invalid control messages are rejected', () {
      expect(parseMeshContentControl('not json'), isNull);
      expect(parseMeshContentControl('[]'), isNull);
      expect(parseMeshContentControl('{"t":"get","r":1}'), isNull);
      expect(
        parseMeshContentControl(
          jsonEncode(<String, Object?>{
            't': 'get',
            'r': -1,
            'm': 'a',
            'a': 'b',
            'i': 0,
          }),
        ),
        isNull,
      );
      expect(
        parseMeshContentControl(
          jsonEncode(<String, Object?>{
            't': 'get',
            'r': 1,
            'm': 'a',
            'a': 'b',
            'i': -3,
          }),
        ),
        isNull,
      );
      expect(parseMeshContentControl('{"t":"zzz","r":1}'), isNull);
    });
  });

  group('signals', () {
    MeshContentSignal? roundTrip(MeshContentSignal signal) {
      final Object? decoded = jsonDecode(jsonEncode(signal.toJson()));
      return parseMeshContentSignal(decoded! as Map<String, Object?>);
    }

    test('seeder query and claim round trip', () {
      final MeshContentSignal? query = roundTrip(
        const MeshContentHaveQuery(
          queryId: 'q1',
          messageEventId: 'evt',
          attachmentId: 'att',
        ),
      );
      expect(query, isA<MeshContentHaveQuery>());
      expect((query! as MeshContentHaveQuery).attachmentId, 'att');

      final MeshContentSignal? answer = roundTrip(
        const MeshContentHaveAnswer(queryId: 'q1'),
      );
      expect((answer! as MeshContentHaveAnswer).queryId, 'q1');
    });

    test('offer, answer and ice round trip', () {
      final MeshContentSignal? offer = roundTrip(
        const MeshContentOffer(sessionId: 's1', sdp: 'v=0'),
      );
      expect((offer! as MeshContentOffer).sdp, 'v=0');

      final MeshContentSignal? answer = roundTrip(
        const MeshContentAnswer(sessionId: 's1', sdp: 'v=0'),
      );
      expect((answer! as MeshContentAnswer).sessionId, 's1');

      final MeshContentSignal? ice = roundTrip(
        const MeshContentIce(
          sessionId: 's1',
          candidate: MeshContentCandidate(
            candidate: 'candidate:1',
            sdpMid: '0',
            sdpMLineIndex: 0,
          ),
        ),
      );
      expect((ice! as MeshContentIce).candidate?.candidate, 'candidate:1');

      final MeshContentSignal? endOfCandidates = roundTrip(
        const MeshContentIce(sessionId: 's1', candidate: null),
      );
      expect((endOfCandidates! as MeshContentIce).candidate, isNull);
    });

    test('invalid signals are rejected', () {
      expect(parseMeshContentSignal(<String, Object?>{'t': 'offer'}), isNull);
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'offer',
          's': '',
          'sdp': 'v=0',
        }),
        isNull,
      );
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'have-q',
          'q': 'q',
          'm': 'm',
        }),
        isNull,
      );
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'ice',
          's': 's1',
          'c': <String, Object?>{'candidate': 3},
        }),
        isNull,
      );
      expect(parseMeshContentSignal(<String, Object?>{'t': 'bogus'}), isNull);
    });

    test('pex peer records round trip with canonical signing text', () {
      final String contentKey = 'a' * 64;
      final MeshContentPexPeer peer = MeshContentPexPeer(
        nodeId: 'node_${'b' * 32}',
        signingPublicKey: 'A' * 43,
        role: 'seed',
        bitfield: 'AQ',
        descriptor: '{"x":1}',
        signature: 'ed25519:${'C' * 86}',
      );
      final MeshContentSignal? signal = roundTrip(
        MeshContentPex(
          contentKey: contentKey,
          peers: <MeshContentPexPeer>[peer],
        ),
      );
      expect(signal, isA<MeshContentPex>());
      final MeshContentPex pex = signal! as MeshContentPex;
      expect(pex.contentKey, contentKey);
      expect(pex.peers.single.nodeId, peer.nodeId);
      expect(pex.peers.single.signature, peer.signature);
      expect(
        meshContentPexSigningText(
          contentKey: contentKey,
          nodeId: peer.nodeId,
          signingPublicKey: peer.signingPublicKey,
          role: peer.role,
          bitfield: peer.bitfield,
          descriptor: peer.descriptor,
        ),
        'fluxer-pex-v1\n$contentKey\n${peer.nodeId}\n'
        '${peer.signingPublicKey}\nseed\nAQ\n{"x":1}',
      );
    });

    test('invalid pex signals are rejected', () {
      final String contentKey = 'a' * 64;
      final Map<String, Object?> peer = <String, Object?>{
        'n': 'node_${'b' * 32}',
        'k': 'A' * 43,
        'r': 'seed',
        'b': 'AQ',
        'd': '{"x":1}',
        'g': 'ed25519:${'C' * 86}',
      };
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'pex',
          'c': 'not-a-hash',
          'p': <Object?>[peer],
        }),
        isNull,
      );
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'pex',
          'c': contentKey,
          'p': <Object?>[],
        }),
        isNull,
      );
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'pex',
          'c': contentKey,
          'p': <Object?>[peer, peer],
        }),
        isNull,
      );
      final Map<String, Object?> badRole = <String, Object?>{...peer, 'r': 'x'};
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'pex',
          'c': contentKey,
          'p': <Object?>[badRole],
        }),
        isNull,
      );
    });

    test('ids longer than the limit are rejected', () {
      expect(
        parseMeshContentSignal(<String, Object?>{
          't': 'have-a',
          'q': 'x' * (kMeshContentMaxIdLength + 1),
        }),
        isNull,
      );
    });
  });
}
