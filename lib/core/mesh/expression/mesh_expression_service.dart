import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:http/http.dart' as http;

final Provider<MeshExpressionService> meshExpressionServiceProvider =
    Provider<MeshExpressionService>((Ref ref) {
      final MeshExpressionService service = MeshExpressionService(ref);
      ref.onDispose(service.dispose);
      return service;
    });

class MeshExpressionService {
  MeshExpressionService(this._ref) : _client = http.Client();

  final Ref _ref;
  final http.Client _client;
  final Map<String, Future<void>> _inFlight = <String, Future<void>>{};

  static const Duration _fetchTimeout = Duration(seconds: 15);

  void dispose() {
    _client.close();
  }

  void seedEmoji({
    required String id,
    required bool animated,
    String? guildId,
    String? name,
  }) {
    seedExpression(
      kind: MeshExpressionKind.emoji,
      id: id,
      animated: animated,
      guildId: guildId,
      name: name,
    );
  }

  void seedSticker({
    required String id,
    required bool animated,
    String? guildId,
    String? name,
  }) {
    seedExpression(
      kind: MeshExpressionKind.sticker,
      id: id,
      animated: animated,
      guildId: guildId,
      name: name,
    );
  }

  void seedExpression({
    required MeshExpressionKind kind,
    required String id,
    required bool animated,
    String? guildId,
    String? name,
  }) {
    final String trimmed = id.trim();
    if (trimmed.isEmpty) {
      return;
    }
    unawaited(
      _seed(
        kind: kind,
        id: trimmed,
        animated: animated,
        guildId: guildId,
        name: name,
      ),
    );
  }

  Future<void> _seed({
    required MeshExpressionKind kind,
    required String id,
    required bool animated,
    String? guildId,
    String? name,
  }) async {
    final MeshRuntime runtime = _ref.read(meshRuntimeProvider);
    if (!runtime.expressionMeshConfigured) {
      return;
    }
    final String variantKey =
        '${kind.wireName}:$id:${animated ? 'animated' : 'static'}';
    final Future<void>? existing = _inFlight[variantKey];
    if (existing != null) {
      return existing;
    }
    final Future<void> work = () async {
      try {
        final List<Future<void>> tasks = <Future<void>>[
          _fetchAndSeed(
            runtime: runtime,
            kind: kind,
            id: id,
            animated: animated,
            guildId: guildId,
            name: name,
          ),
        ];
        if (animated) {
          tasks.add(
            _fetchAndSeed(
              runtime: runtime,
              kind: kind,
              id: id,
              animated: false,
              guildId: guildId,
              name: name,
            ),
          );
        }
        await Future.wait(tasks);
      } finally {
        _inFlight.remove(variantKey);
      }
    }();
    _inFlight[variantKey] = work;
    await work;
  }

  Future<void> _fetchAndSeed({
    required MeshRuntime runtime,
    required MeshExpressionKind kind,
    required String id,
    required bool animated,
    String? guildId,
    String? name,
  }) async {
    if (!runtime.expressionMeshConfigured) {
      return;
    }
    final String url = switch (kind) {
      MeshExpressionKind.emoji => FluxerMediaUrl.customEmoji(
        id: id,
        animated: animated,
        size: kind.requestSize,
      ),
      MeshExpressionKind.sticker => FluxerMediaUrl.sticker(
        id: id,
        animated: animated,
        size: kind.requestSize,
      ),
    };
    try {
      final http.Response response = await _client
          .get(Uri.parse(url))
          .timeout(_fetchTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return;
      }
      final Uint8List bytes = response.bodyBytes;
      if (bytes.isEmpty || bytes.length > kMeshExpressionMaxBytes) {
        return;
      }
      await runtime.seedExpressionBytes(
        kind: kind,
        expressionId: id,
        animated: animated,
        bytes: bytes,
        guildId: guildId,
        name: name,
      );
    } on Object catch (error) {
      debugPrint(
        '[FluxerMesh] Expression seed fetch failed '
        'kind=${kind.wireName} id=$id animated=$animated: $error',
      );
    }
  }
}
