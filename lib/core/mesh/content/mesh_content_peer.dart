import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_protocol.dart';
import 'package:fluxer_app/core/talker.dart';

typedef MeshContentChunkProvider =
    Future<Uint8List?> Function(
      String messageEventId,
      String attachmentId,
      int index,
    );

typedef MeshContentSignalSender =
    Future<bool> Function(MeshContentSignal signal);

const Duration kMeshContentSetupTimeout = Duration(seconds: 20);
const Duration kMeshContentRequestTimeout = Duration(seconds: 20);
const int kMeshContentMaxConcurrentServes = 8;
const int kMeshContentMaxPendingRequests = 16;
const int _kMaxPendingCandidates = 64;
const int _kMaxRequestId = 0xFFFFFFFF;
const String _kChannelLabel = 'mesh-content';

class _PendingRequest {
  _PendingRequest();

  final Completer<Uint8List?> completer = Completer<Uint8List?>();
  final MeshContentAssembly assembly = MeshContentAssembly();
}

/// One WebRTC session with a remote node, used to move attachment chunks.
///
/// The side that wants a file is the initiator: it creates the data channel and
/// the offer. The seeder answers. Every session has its own random id, so two
/// nodes that dial each other at the same time never collide.
class MeshContentPeer {
  MeshContentPeer({
    required this.remoteNodeId,
    required this.sessionId,
    required this.isInitiator,
    required List<Map<String, Object?>> iceServers,
    required MeshContentSignalSender sendSignal,
    required MeshContentChunkProvider provideChunk,
    this.onClosed,
  }) : _iceServers = iceServers,
       _sendSignal = sendSignal,
       _provideChunk = provideChunk;

  final String remoteNodeId;
  final String sessionId;
  final bool isInitiator;
  final void Function(MeshContentPeer peer)? onClosed;

  final List<Map<String, Object?>> _iceServers;
  final MeshContentSignalSender _sendSignal;
  final MeshContentChunkProvider _provideChunk;

  RTCPeerConnection? _pc;
  RTCDataChannel? _channel;
  bool _closed = false;
  bool _open = false;
  bool _remoteDescriptionSet = false;
  bool _localDescriptionSent = false;
  final List<RTCIceCandidate> _pendingRemoteCandidates = <RTCIceCandidate>[];
  final List<MeshContentCandidate> _pendingLocalCandidates =
      <MeshContentCandidate>[];
  final Map<int, _PendingRequest> _pending = <int, _PendingRequest>{};
  final Completer<bool> _opened = Completer<bool>();
  Timer? _setupTimer;
  int _nextRequestId = 1;
  int _serving = 0;
  DateTime _lastActivity = DateTime.now();

  bool get isClosed => _closed;

  bool get isOpen => _open && !_closed;

  DateTime get lastActivity => _lastActivity;

  bool get isBusy => _pending.isNotEmpty || _serving > 0;

  /// Completes with true once the data channel is open, false if the session
  /// failed or timed out first.
  Future<bool> get whenOpen => _opened.future;

  Future<RTCPeerConnection?> _openPeerConnection() async {
    final RTCPeerConnection pc = await createPeerConnection(<String, dynamic>{
      'iceServers': _iceServers,
      'bundlePolicy': 'max-bundle',
      'sdpSemantics': 'unified-plan',
    });
    if (_closed) {
      await pc.close();
      await pc.dispose();
      return null;
    }
    _pc = pc;
    _setupTimer = Timer(kMeshContentSetupTimeout, () {
      if (!_open) {
        unawaited(close());
      }
    });
    pc
      ..onIceCandidate = (RTCIceCandidate candidate) {
        if (_closed || !identical(pc, _pc)) {
          return;
        }
        final String? value = candidate.candidate;
        if (value == null) {
          return;
        }
        final MeshContentCandidate local = MeshContentCandidate(
          candidate: value,
          sdpMid: candidate.sdpMid,
          sdpMLineIndex: candidate.sdpMLineIndex,
        );
        if (!_localDescriptionSent) {
          if (_pendingLocalCandidates.length < _kMaxPendingCandidates) {
            _pendingLocalCandidates.add(local);
          }
          return;
        }
        unawaited(
          _sendSignal(MeshContentIce(sessionId: sessionId, candidate: local)),
        );
      }
      ..onConnectionState = (RTCPeerConnectionState state) {
        if (_closed || !identical(pc, _pc)) {
          return;
        }
        if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
            state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
          unawaited(close());
        }
      }
      ..onDataChannel = (RTCDataChannel channel) {
        if (_closed || isInitiator || _channel != null) {
          return;
        }
        _attachChannel(channel);
      };
    return pc;
  }

  void _attachChannel(RTCDataChannel channel) {
    _channel = channel;
    channel
      ..onDataChannelState = (RTCDataChannelState state) {
        if (_closed || !identical(channel, _channel)) {
          return;
        }
        if (state == RTCDataChannelState.RTCDataChannelOpen) {
          _markOpen();
        } else if (state == RTCDataChannelState.RTCDataChannelClosing ||
            state == RTCDataChannelState.RTCDataChannelClosed) {
          unawaited(close());
        }
      }
      ..onMessage = (RTCDataChannelMessage message) {
        if (_closed || !identical(channel, _channel)) {
          return;
        }
        _lastActivity = DateTime.now();
        if (message.isBinary) {
          _onBinary(message.binary);
        } else {
          _onText(message.text);
        }
      };
    if (channel.state == RTCDataChannelState.RTCDataChannelOpen) {
      _markOpen();
    }
  }

  void _markOpen() {
    if (_open) {
      return;
    }
    _open = true;
    _setupTimer?.cancel();
    if (!_opened.isCompleted) {
      _opened.complete(true);
    }
  }

  /// Initiator side: opens the data channel and sends the offer.
  Future<void> startAsInitiator() async {
    final RTCPeerConnection? pc = await _openPeerConnection();
    if (pc == null) {
      return;
    }
    final RTCDataChannelInit init = RTCDataChannelInit()..ordered = true;
    final RTCDataChannel channel = await pc.createDataChannel(
      _kChannelLabel,
      init,
    );
    if (_closed) {
      return;
    }
    _attachChannel(channel);
    final RTCSessionDescription offer = await pc.createOffer();
    if (_closed) {
      return;
    }
    await pc.setLocalDescription(offer);
    if (_closed) {
      return;
    }
    final bool sent = await _sendSignal(
      MeshContentOffer(sessionId: sessionId, sdp: offer.sdp ?? ''),
    );
    if (!sent) {
      await close();
      return;
    }
    await _flushLocalCandidates();
  }

  /// Answerer side: applies a remote offer and replies with an answer.
  Future<void> acceptOffer(String sdp) async {
    final RTCPeerConnection? pc = await _openPeerConnection();
    if (pc == null) {
      return;
    }
    await pc.setRemoteDescription(RTCSessionDescription(sdp, 'offer'));
    if (_closed) {
      return;
    }
    _remoteDescriptionSet = true;
    await _applyPendingRemoteCandidates(pc);
    final RTCSessionDescription answer = await pc.createAnswer();
    if (_closed) {
      return;
    }
    await pc.setLocalDescription(answer);
    if (_closed) {
      return;
    }
    final bool sent = await _sendSignal(
      MeshContentAnswer(sessionId: sessionId, sdp: answer.sdp ?? ''),
    );
    if (!sent) {
      await close();
      return;
    }
    await _flushLocalCandidates();
  }

  Future<void> _flushLocalCandidates() async {
    _localDescriptionSent = true;
    final List<MeshContentCandidate> queued = List<MeshContentCandidate>.of(
      _pendingLocalCandidates,
    );
    _pendingLocalCandidates.clear();
    for (final MeshContentCandidate candidate in queued) {
      if (_closed) {
        return;
      }
      await _sendSignal(
        MeshContentIce(sessionId: sessionId, candidate: candidate),
      );
    }
  }

  Future<void> handleSignal(MeshContentSignal signal) async {
    if (_closed) {
      return;
    }
    final RTCPeerConnection? pc = _pc;
    switch (signal) {
      case MeshContentAnswer(:final String sdp):
        if (!isInitiator || pc == null || _remoteDescriptionSet) {
          return;
        }
        await pc.setRemoteDescription(RTCSessionDescription(sdp, 'answer'));
        if (_closed) {
          return;
        }
        _remoteDescriptionSet = true;
        await _applyPendingRemoteCandidates(pc);
      case MeshContentIce(:final MeshContentCandidate? candidate):
        if (candidate == null) {
          return;
        }
        final RTCIceCandidate ice = RTCIceCandidate(
          candidate.candidate,
          candidate.sdpMid,
          candidate.sdpMLineIndex,
        );
        if (pc == null || !_remoteDescriptionSet) {
          if (_pendingRemoteCandidates.length < _kMaxPendingCandidates) {
            _pendingRemoteCandidates.add(ice);
          }
          return;
        }
        await pc.addCandidate(ice);
      case MeshContentOffer() ||
          MeshContentHaveQuery() ||
          MeshContentHaveAnswer() ||
          MeshContentPex():
        return;
    }
  }

  Future<void> _applyPendingRemoteCandidates(RTCPeerConnection pc) async {
    final List<RTCIceCandidate> queued = List<RTCIceCandidate>.of(
      _pendingRemoteCandidates,
    );
    _pendingRemoteCandidates.clear();
    for (final RTCIceCandidate candidate in queued) {
      if (_closed) {
        return;
      }
      await pc.addCandidate(candidate);
    }
  }

  void _onText(String text) {
    final MeshContentControl? control = parseMeshContentControl(text);
    switch (control) {
      case MeshContentGet():
        unawaited(_serve(control));
      case MeshContentNak(:final int requestId):
        final _PendingRequest? pending = _pending.remove(requestId);
        if (pending != null && !pending.completer.isCompleted) {
          pending.completer.complete(null);
        }
      case null:
        talker.warning('Mesh content: ignoring malformed control message');
    }
  }

  void _onBinary(Uint8List bytes) {
    final MeshContentFrame? frame = decodeMeshContentFrame(bytes);
    if (frame == null) {
      return;
    }
    final _PendingRequest? pending = _pending[frame.requestId];
    if (pending == null) {
      return;
    }
    try {
      final Uint8List? chunk = pending.assembly.add(frame);
      if (chunk != null) {
        _pending.remove(frame.requestId);
        if (!pending.completer.isCompleted) {
          pending.completer.complete(chunk);
        }
      }
    } on FormatException {
      _pending.remove(frame.requestId);
      if (!pending.completer.isCompleted) {
        pending.completer.complete(null);
      }
    }
  }

  Future<void> _sendControl(MeshContentControl control) async {
    final RTCDataChannel? channel = _channel;
    if (_closed || channel == null) {
      return;
    }
    await channel.send(RTCDataChannelMessage(control.encode()));
  }

  Future<void> _serve(MeshContentGet request) async {
    if (_serving >= kMeshContentMaxConcurrentServes) {
      await _sendControl(MeshContentNak(requestId: request.requestId));
      return;
    }
    _serving++;
    try {
      final Uint8List? data = await _provideChunk(
        request.messageEventId,
        request.attachmentId,
        request.index,
      );
      if (data == null || data.length > kMeshContentMaxChunkBytes) {
        await _sendControl(MeshContentNak(requestId: request.requestId));
        return;
      }
      final RTCDataChannel? channel = _channel;
      for (final Uint8List frame in encodeMeshContentFrames(
        request.requestId,
        data,
      )) {
        if (_closed || channel == null) {
          return;
        }
        await channel.send(RTCDataChannelMessage.fromBinary(frame));
      }
    } on Exception catch (error, stackTrace) {
      talker.warning('Mesh content: failed to serve chunk', error, stackTrace);
      if (!_closed) {
        await _sendControl(MeshContentNak(requestId: request.requestId));
      }
    } finally {
      _serving--;
      _lastActivity = DateTime.now();
    }
  }

  /// Requests one chunk from the remote seeder. Returns null when the peer
  /// refuses, times out or the session closes. The caller validates the bytes
  /// (the native store checks size and the final SHA-256).
  Future<Uint8List?> requestChunk({
    required String messageEventId,
    required String attachmentId,
    required int index,
    Duration timeout = kMeshContentRequestTimeout,
  }) async {
    if (!isOpen || _pending.length >= kMeshContentMaxPendingRequests) {
      return null;
    }
    final int requestId = _nextRequestId;
    _nextRequestId = _nextRequestId >= _kMaxRequestId ? 1 : _nextRequestId + 1;
    final _PendingRequest pending = _PendingRequest();
    _pending[requestId] = pending;
    _lastActivity = DateTime.now();
    try {
      await _sendControl(
        MeshContentGet(
          requestId: requestId,
          messageEventId: messageEventId,
          attachmentId: attachmentId,
          index: index,
        ),
      );
      return await pending.completer.future.timeout(
        timeout,
        onTimeout: () => null,
      );
    } on Exception catch (error, stackTrace) {
      talker.warning('Mesh content: chunk request failed', error, stackTrace);
      return null;
    } finally {
      _pending.remove(requestId);
      _lastActivity = DateTime.now();
    }
  }

  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _setupTimer?.cancel();
    if (!_opened.isCompleted) {
      _opened.complete(false);
    }
    for (final _PendingRequest pending in _pending.values) {
      if (!pending.completer.isCompleted) {
        pending.completer.complete(null);
      }
    }
    _pending.clear();
    final RTCDataChannel? channel = _channel;
    final RTCPeerConnection? pc = _pc;
    _channel = null;
    _pc = null;
    try {
      await channel?.close();
      await pc?.close();
      await pc?.dispose();
    } on Exception catch (error, stackTrace) {
      talker.warning('Mesh content: error closing session', error, stackTrace);
    }
    onClosed?.call(this);
  }
}
