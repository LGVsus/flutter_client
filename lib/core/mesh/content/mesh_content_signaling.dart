import 'package:fluxer_app/core/mesh/content/mesh_content_protocol.dart';

class MeshContentSignalEnvelope {
  const MeshContentSignalEnvelope({required this.from, required this.signal});

  /// Node id of the sender, as authenticated by the signaling channel.
  final String from;
  final MeshContentSignal signal;
}

/// Signaling channel of the content plane.
///
/// Implementations deliver small [MeshContentSignal]s to a node id (for example
/// as short-lived events of the blind relay). They must never carry file bytes.
abstract interface class MeshContentSignaling {
  Stream<MeshContentSignalEnvelope> get incoming;

  /// Hands [signal] to the channel. Returns false when it could not be queued.
  Future<bool> send(String toNodeId, MeshContentSignal signal);
}
