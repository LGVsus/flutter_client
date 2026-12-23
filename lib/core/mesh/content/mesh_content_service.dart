import 'dart:async';
import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:fluxer_app/core/mesh/content/mesh_content_peer.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_protocol.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_signaling.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

const Duration kMeshContentSeederQueryTimeout = Duration(seconds: 5);
const int _kSeederQueryAttempts = 3;
const Duration _kIdleSessionTimeout = Duration(seconds: 60);
const Duration _kSweepInterval = Duration(seconds: 30);
const int kMeshContentMaxSessions = 16;
const int kMeshContentMaxDownloadPeers = 3;
const int _kRequestsPerPeer = 4;
const int _kMaxChunkAttempts = 3;
const int _kEndgameThreshold = 3;

enum MeshContentDownloadOutcome {
  /// Every chunk was fetched, the SHA-256 matched and this node now seeds it.
  complete,

  /// Nobody online claims to hold the complete file.
  noSeeders,

  /// Seeders were found but the transfer did not finish (connection lost,
  /// refused or timed out). Chunks already stored are kept for a retry.
  interrupted,

  /// The file failed verification and was discarded.
  corrupt,
  unknownAttachment,

  /// The content plane is not running for the active mesh node.
  unavailable,
}

/// Local chunk store of the content plane (backed by the native mesh node).
abstract interface class MeshContentStore {
  Future<MeshAttachmentStatus> status(
    String messageEventId,
    String attachmentId,
  );

  /// Serves a chunk to a peer; null unless this node is seeding the file.
  Future<Uint8List?> serveChunk(
    String messageEventId,
    String attachmentId,
    int index,
  );

  Future<bool> storeChunk(
    String messageEventId,
    String attachmentId,
    int index,
    Uint8List data,
  );

  Future<MeshAttachmentDownloadResult> finishDownload(
    String messageEventId,
    String attachmentId,
  );
}

class NativeMeshContentStore implements MeshContentStore {
  const NativeMeshContentStore();

  @override
  Future<MeshAttachmentStatus> status(
    String messageEventId,
    String attachmentId,
  ) {
    return getMeshAttachmentStatus(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
    );
  }

  @override
  Future<Uint8List?> serveChunk(
    String messageEventId,
    String attachmentId,
    int index,
  ) {
    return serveMeshAttachmentChunk(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      index: index,
    );
  }

  @override
  Future<bool> storeChunk(
    String messageEventId,
    String attachmentId,
    int index,
    Uint8List data,
  ) {
    return storeMeshAttachmentChunk(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      index: index,
      data: data,
    );
  }

  @override
  Future<MeshAttachmentDownloadResult> finishDownload(
    String messageEventId,
    String attachmentId,
  ) {
    return finishMeshAttachmentDownload(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
    );
  }
}

class _HaveQuery {
  _HaveQuery(this.expected, {this.stopOnFirstAnswer = false});

  final Set<String> expected;
  final bool stopOnFirstAnswer;
  final Set<String> seeders = <String>{};
  final Completer<void> _done = Completer<void>();

  Future<void> get done => _done.future;

  void add(String from) {
    if (!expected.contains(from)) {
      return;
    }
    seeders.add(from);
    final bool done = stopOnFirstAnswer
        ? seeders.isNotEmpty
        : seeders.length == expected.length;
    if (done && !_done.isCompleted) {
      _done.complete();
    }
  }
}

/// Peer-to-peer content plane: answers seeder queries, serves chunks while this
/// node seeds a file and downloads files on demand from other seeders.
///
/// File bytes never touch the relay. The signaling channel only carries small
/// [MeshContentSignal]s.
class MeshContentService {
  MeshContentService({
    required this.signaling,
    required this.iceServers,
    MeshContentStore store = const NativeMeshContentStore(),
    this.onChunkServed,
    Random? random,
  }) : _store = store,
       _random = random ?? Random.secure();

  final MeshContentSignaling signaling;
  final List<Map<String, Object?>> iceServers;
  final void Function(String messageEventId, String attachmentId, int bytes)?
  onChunkServed;
  final MeshContentStore _store;
  final Random _random;

  final Map<String, MeshContentPeer> _peers = <String, MeshContentPeer>{};
  final Map<String, _HaveQuery> _queries = <String, _HaveQuery>{};
  StreamSubscription<MeshContentSignalEnvelope>? _subscription;
  Timer? _sweepTimer;
  bool _disposed = false;

  void start() {
    if (_disposed) {
      return;
    }
    _subscription ??= signaling.incoming.listen(_onSignal);
    _sweepTimer ??= Timer.periodic(_kSweepInterval, (_) => _sweepIdle());
  }

  Future<void> dispose() async {
    _disposed = true;
    _sweepTimer?.cancel();
    _sweepTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    final List<MeshContentPeer> peers = _peers.values.toList();
    _peers.clear();
    for (final MeshContentPeer peer in peers) {
      await peer.close();
    }
  }

  String _randomId() {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 12; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  String _sessionKey(String nodeId, String sessionId) => '$nodeId|$sessionId';

  void _onSignal(MeshContentSignalEnvelope envelope) {
    final MeshContentSignal signal = envelope.signal;
    switch (signal) {
      case MeshContentHaveQuery():
        unawaited(_answerHave(envelope.from, signal));
      case MeshContentHaveAnswer(:final String queryId):
        _queries[queryId]?.add(envelope.from);
      case MeshContentOffer():
        unawaited(_acceptOffer(envelope.from, signal));
      case MeshContentAnswer(:final String sessionId) ||
          MeshContentIce(:final String sessionId):
        final MeshContentPeer? peer =
            _peers[_sessionKey(envelope.from, sessionId)];
        if (peer != null) {
          unawaited(_handlePeerSignal(peer, signal));
        }
      case MeshContentPex():
        return;
    }
  }

  Future<void> _handlePeerSignal(
    MeshContentPeer peer,
    MeshContentSignal signal,
  ) async {
    try {
      await peer.handleSignal(signal);
    } on Exception catch (error, stackTrace) {
      talker.warning('Mesh content: signal failed', error, stackTrace);
      await peer.close();
    }
  }

  Future<void> _answerHave(String from, MeshContentHaveQuery query) async {
    try {
      final MeshAttachmentStatus status = await _store.status(
        query.messageEventId,
        query.attachmentId,
      );
      // Only seeders answer: silence means "not available from me".
      if (status.seeding) {
        await signaling.send(
          from,
          MeshContentHaveAnswer(queryId: query.queryId),
        );
      }
    } on Exception {
      // Unknown message or attachment: nothing to claim.
    }
  }

  Future<void> _acceptOffer(String from, MeshContentOffer offer) async {
    final String key = _sessionKey(from, offer.sessionId);
    if (_disposed ||
        _peers.containsKey(key) ||
        _peers.length >= kMeshContentMaxSessions) {
      return;
    }
    final MeshContentPeer peer = _newPeer(
      nodeId: from,
      sessionId: offer.sessionId,
      isInitiator: false,
    );
    try {
      await peer.acceptOffer(offer.sdp);
    } on Exception catch (error, stackTrace) {
      talker.warning('Mesh content: offer failed', error, stackTrace);
      await peer.close();
    }
  }

  MeshContentPeer _newPeer({
    required String nodeId,
    required String sessionId,
    required bool isInitiator,
  }) {
    final MeshContentPeer peer = MeshContentPeer(
      remoteNodeId: nodeId,
      sessionId: sessionId,
      isInitiator: isInitiator,
      iceServers: iceServers,
      sendSignal: (MeshContentSignal signal) => signaling.send(nodeId, signal),
      provideChunk:
          (String messageEventId, String attachmentId, int index) async {
            final Uint8List? data = await _store.serveChunk(
              messageEventId,
              attachmentId,
              index,
            );
            if (data != null) {
              onChunkServed?.call(messageEventId, attachmentId, data.length);
            }
            return data;
          },
      onClosed: (MeshContentPeer closed) {
        _peers.remove(_sessionKey(closed.remoteNodeId, closed.sessionId));
      },
    );
    _peers[_sessionKey(nodeId, sessionId)] = peer;
    return peer;
  }

  void _sweepIdle() {
    final DateTime now = DateTime.now();
    final List<MeshContentPeer> idle = <MeshContentPeer>[
      for (final MeshContentPeer peer in _peers.values)
        if (!peer.isBusy &&
            now.difference(peer.lastActivity) > _kIdleSessionTimeout)
          peer,
    ];
    for (final MeshContentPeer peer in idle) {
      unawaited(peer.close());
    }
  }

  /// Asks [candidates] which of them claim to hold the complete file. Any peer
  /// that answers counts, without proof; the UI only needs the number.
  Future<Set<String>> findSeeders({
    required String messageEventId,
    required String attachmentId,
    required Iterable<String> candidates,
    Duration timeout = kMeshContentSeederQueryTimeout,
    bool stopOnFirstAnswer = false,
  }) async {
    final Set<String> nodes = candidates.toSet();
    if (nodes.isEmpty) {
      return <String>{};
    }
    final String queryId = _randomId();
    final _HaveQuery query = _HaveQuery(
      nodes,
      stopOnFirstAnswer: stopOnFirstAnswer,
    );
    _queries[queryId] = query;
    try {
      final MeshContentHaveQuery signal = MeshContentHaveQuery(
        queryId: queryId,
        messageEventId: messageEventId,
        attachmentId: attachmentId,
      );
      final List<bool> sent = await Future.wait(<Future<bool>>[
        for (final String node in nodes) signaling.send(node, signal),
      ]);
      if (!sent.any((bool ok) => ok)) {
        talker.warning(
          'Mesh content: seeder query was not delivered '
          'attachment=$attachmentId candidates=${nodes.length}',
        );
      }
      await query.done.timeout(timeout, onTimeout: () {});
      return Set<String>.of(query.seeders);
    } finally {
      _queries.remove(queryId);
    }
  }

  Future<int> countSeeders({
    required String messageEventId,
    required String attachmentId,
    required Iterable<String> candidates,
    Duration timeout = kMeshContentSeederQueryTimeout,
  }) async {
    final Set<String> seeders = await findSeeders(
      messageEventId: messageEventId,
      attachmentId: attachmentId,
      candidates: candidates,
      timeout: timeout,
    );
    return seeders.length;
  }

  Future<MeshContentPeer?> _dial(String nodeId) async {
    if (_disposed) {
      return null;
    }
    final MeshContentPeer peer = _newPeer(
      nodeId: nodeId,
      sessionId: _randomId(),
      isInitiator: true,
    );
    try {
      await peer.startAsInitiator();
      if (await peer.whenOpen) {
        return peer;
      }
    } on Exception catch (error, stackTrace) {
      talker.warning('Mesh content: dial failed', error, stackTrace);
    }
    await peer.close();
    return null;
  }

  MeshContentDownloadOutcome _outcome(MeshAttachmentDownloadResult result) {
    return switch (result) {
      MeshAttachmentDownloadResult.complete =>
        MeshContentDownloadOutcome.complete,
      MeshAttachmentDownloadResult.corrupt =>
        MeshContentDownloadOutcome.corrupt,
      MeshAttachmentDownloadResult.unknownAttachment =>
        MeshContentDownloadOutcome.unknownAttachment,
      MeshAttachmentDownloadResult.incomplete ||
      MeshAttachmentDownloadResult.noTransport =>
        MeshContentDownloadOutcome.interrupted,
    };
  }

  /// Downloads an attachment on demand from the seeders among [candidates].
  ///
  /// Chunks are validated by the native store; the whole file is verified with
  /// SHA-256 at the end. A successful download makes this node a seeder (the
  /// user can stop seeding later with [setMeshAttachmentSeeding]).
  Future<MeshContentDownloadOutcome> download({
    required String messageEventId,
    required String attachmentId,
    required Iterable<String> candidates,
    Map<String, Set<int>>? availableChunks,
    void Function(int received, int total)? onProgress,
    void Function(int bytes)? onBytesReceived,
    int maxPeers = kMeshContentMaxDownloadPeers,
  }) async {
    final MeshAttachmentStatus status;
    try {
      status = await _store.status(messageEventId, attachmentId);
    } on Exception {
      return MeshContentDownloadOutcome.unknownAttachment;
    }
    if (status.availability == MeshAttachmentAvailability.complete) {
      return _outcome(
        await _store.finishDownload(messageEventId, attachmentId),
      );
    }
    final Map<String, Set<int>>? knownChunks = availableChunks == null
        ? null
        : <String, Set<int>>{
            for (final MapEntry<String, Set<int>> entry
                in availableChunks.entries)
              if (entry.key.isNotEmpty) entry.key: entry.value,
          };
    Set<String> seeders;
    if (knownChunks != null) {
      seeders = knownChunks.keys.toSet();
    } else {
      seeders = <String>{};
      for (int attempt = 0; attempt < _kSeederQueryAttempts; attempt++) {
        seeders = await findSeeders(
          messageEventId: messageEventId,
          attachmentId: attachmentId,
          candidates: candidates,
          stopOnFirstAnswer: true,
        );
        if (seeders.isNotEmpty) {
          break;
        }
      }
    }
    if (seeders.isEmpty) {
      return MeshContentDownloadOutcome.noSeeders;
    }
    final List<MeshContentPeer> peers = <MeshContentPeer>[
      for (final MeshContentPeer? peer in await Future.wait(
        <Future<MeshContentPeer?>>[
          for (final String node in seeders.take(maxPeers)) _dial(node),
        ],
      ))
        ?peer,
    ];
    if (peers.isEmpty) {
      return MeshContentDownloadOutcome.interrupted;
    }
    try {
      final int total = status.chunkCount;
      final Queue<int> todo = Queue<int>.of(
        List<int>.generate(total, (int index) => index),
      );
      final Map<int, int> attempts = <int, int>{};
      final Set<int> completed = <int>{};
      final Map<int, Set<String>> activeByChunk = <int, Set<String>>{};
      final Map<int, Set<String>> failedByChunk = <int, Set<String>>{};
      int done = 0;
      bool failed = false;
      int cursor = 0;

      bool peerHasChunk(MeshContentPeer peer, int index) {
        final Set<int>? chunks = knownChunks?[peer.remoteNodeId];
        return chunks == null || chunks.contains(index);
      }

      int availablePeers(int index) {
        final Set<String>? active = activeByChunk[index];
        final Set<String>? failed = failedByChunk[index];
        int available = 0;
        for (final MeshContentPeer peer in peers) {
          if (peer.isOpen &&
              peerHasChunk(peer, index) &&
              !(active?.contains(peer.sessionId) ?? false) &&
              !(failed?.contains(peer.sessionId) ?? false)) {
            available++;
          }
        }
        return available;
      }

      ({MeshContentPeer peer, int index})? claim(
        int index, {
        required bool removeFromTodo,
      }) {
        final Set<String> active = activeByChunk.putIfAbsent(
          index,
          () => <String>{},
        );
        final Set<String>? failed = failedByChunk[index];
        for (int i = 0; i < peers.length; i++) {
          final MeshContentPeer peer = peers[(cursor + i) % peers.length];
          if (peer.isOpen &&
              peerHasChunk(peer, index) &&
              !active.contains(peer.sessionId) &&
              !(failed?.contains(peer.sessionId) ?? false)) {
            if (removeFromTodo) {
              todo.remove(index);
            }
            active.add(peer.sessionId);
            cursor = (cursor + i + 1) % peers.length;
            return (peer: peer, index: index);
          }
        }
        if (active.isEmpty) {
          activeByChunk.remove(index);
        }
        return null;
      }

      bool endgameActive() =>
          total > _kEndgameThreshold &&
          total - done <= _kEndgameThreshold;

      ({MeshContentPeer peer, int index})? nextRequest() {
        int? rarestIndex;
        int rarestAvailable = peers.length + 1;
        for (final int index in todo) {
          if (completed.contains(index)) {
            continue;
          }
          final int available = availablePeers(index);
          if (available == 0) {
            continue;
          }
          if (available < rarestAvailable) {
            rarestAvailable = available;
            rarestIndex = index;
            if (available == 1) {
              break;
            }
          }
        }
        if (rarestIndex != null) {
          final ({MeshContentPeer peer, int index})? request = claim(
            rarestIndex,
            removeFromTodo: true,
          );
          if (request != null) {
            return request;
          }
        }
        if (!endgameActive()) {
          return null;
        }
        int? duplicateIndex;
        int fewestActive = peers.length + 1;
        for (final MapEntry<int, Set<String>> entry
            in activeByChunk.entries) {
          final int index = entry.key;
          if (completed.contains(index) ||
              entry.value.length >= peers.length) {
            continue;
          }
          final int available = availablePeers(index);
          if (available == 0) {
            continue;
          }
          if (entry.value.length < fewestActive) {
            fewestActive = entry.value.length;
            duplicateIndex = index;
          }
        }
        if (duplicateIndex == null) {
          return null;
        }
        return claim(duplicateIndex, removeFromTodo: false);
      }

      Future<void> worker() async {
        while (!failed) {
          final ({MeshContentPeer peer, int index})? request = nextRequest();
          if (request == null) {
            return;
          }
          final MeshContentPeer peer = request.peer;
          final int index = request.index;
          Uint8List? data;
          bool stored = false;
          try {
            data = await peer.requestChunk(
              messageEventId: messageEventId,
              attachmentId: attachmentId,
              index: index,
            );
            stored =
                data != null &&
                await _store.storeChunk(
                  messageEventId,
                  attachmentId,
                  index,
                  data,
                );
          } on Object catch (error, stackTrace) {
            talker.warning(
              'Mesh content: chunk request failed',
              error,
              stackTrace,
            );
          }
          final bool firstCompletion = stored && completed.add(index);
          final Set<String>? active = activeByChunk[index];
          if (active != null) {
            active.remove(peer.sessionId);
            if (active.isEmpty) {
              activeByChunk.remove(index);
            }
          }
          if (stored) {
            todo.remove(index);
            if (firstCompletion) {
              failedByChunk.remove(index);
              done++;
              onBytesReceived?.call(data?.length ?? 0);
              onProgress?.call(done, total);
            }
            continue;
          }
          if (data != null) {
            // The peer sent a chunk that fails validation: stop using it.
            await peer.close();
          }
          if (completed.contains(index)) {
            failedByChunk.remove(index);
            continue;
          }
          failedByChunk.putIfAbsent(index, () => <String>{}).add(
            peer.sessionId,
          );
          if (activeByChunk.containsKey(index)) {
            continue;
          }
          failedByChunk.remove(index);
          final int tries = (attempts[index] ?? 0) + 1;
          attempts[index] = tries;
          if (tries >= _kMaxChunkAttempts) {
            failed = true;
            return;
          }
          if (!todo.contains(index)) {
            todo.add(index);
          }
        }
      }

      final int workers = min(peers.length * _kRequestsPerPeer, max(total, 1));
      await Future.wait(<Future<void>>[
        for (int i = 0; i < workers; i++) worker(),
      ]);
      if (done < total) {
        return MeshContentDownloadOutcome.interrupted;
      }
      return _outcome(
        await _store.finishDownload(messageEventId, attachmentId),
      );
    } finally {
      for (final MeshContentPeer peer in peers) {
        unawaited(peer.close());
      }
    }
  }
}
