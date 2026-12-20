import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:fluxer_app/core/mesh/content/mesh_content_protocol.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_signaling.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

const int _kPollLimit = 32;
const int _kPollWaitMs = 10000;
const Duration _kInitialBackoff = Duration(milliseconds: 500);
const Duration _kMaxBackoff = Duration(seconds: 30);

/// Signaling channel of the content plane backed by the blind relay's ephemeral
/// mailbox. Payloads are short-lived opaque strings; the relay never stores
/// them in the signed event log and never carries file bytes.
class RelayMeshContentSignaling implements MeshContentSignaling {
  RelayMeshContentSignaling() {
    _controller = StreamController<MeshContentSignalEnvelope>.broadcast(
      onListen: _ensurePolling,
      onCancel: _stopPolling,
    );
  }

  late final StreamController<MeshContentSignalEnvelope> _controller;
  bool _disposed = false;
  bool _polling = false;
  int _pollGeneration = 0;

  @override
  Stream<MeshContentSignalEnvelope> get incoming => _controller.stream;

  @override
  Future<bool> send(String toNodeId, MeshContentSignal signal) async {
    if (_disposed || toNodeId.isEmpty) {
      return false;
    }
    final String payload = jsonEncode(signal.toJson());
    if (utf8.encode(payload).length > kMeshContentMaxSignalBytes) {
      return false;
    }
    try {
      await sendMeshSignal(to: toNodeId, payload: payload);
      return true;
    } on Exception {
      return false;
    }
  }

  void _ensurePolling() {
    if (_disposed || _polling) {
      return;
    }
    _polling = true;
    unawaited(_pollLoop(++_pollGeneration));
  }

  void _stopPolling() {
    _polling = false;
    _pollGeneration++;
  }

  Future<void> _pollLoop(int generation) async {
    Duration backoff = _kInitialBackoff;
    while (!_disposed && _polling && generation == _pollGeneration) {
      try {
        final List<MeshRelaySignal> signals = await pollMeshSignals(
          limit: _kPollLimit,
          waitMs: _kPollWaitMs,
        );
        backoff = _kInitialBackoff;
        for (final MeshRelaySignal signal in signals) {
          _handlePayload(signal.from, signal.payload);
        }
      } on Exception {
        if (_disposed || !_polling || generation != _pollGeneration) {
          return;
        }
        await Future<void>.delayed(backoff);
        final int nextMs = backoff.inMilliseconds * 2;
        backoff = Duration(
          milliseconds: min(nextMs, _kMaxBackoff.inMilliseconds),
        );
      }
    }
  }

  void _handlePayload(String from, String payload) {
    if (_controller.isClosed ||
        utf8.encode(payload).length > kMeshContentMaxSignalBytes) {
      return;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(payload);
    } on FormatException {
      return;
    }
    if (decoded is! Map<Object?, Object?>) {
      return;
    }
    final Map<String, Object?> value = <String, Object?>{};
    for (final MapEntry<Object?, Object?> entry in decoded.entries) {
      final Object? key = entry.key;
      if (key is String) {
        value[key] = entry.value;
      }
    }
    final MeshContentSignal? signal = parseMeshContentSignal(value);
    if (signal == null) {
      return;
    }
    _controller.add(
      MeshContentSignalEnvelope(from: from, signal: signal),
    );
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _stopPolling();
    await _controller.close();
  }
}
