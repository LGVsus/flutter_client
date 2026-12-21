import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/accessibility/domain/motion_preferences.dart';
import 'package:fluxer_app/features/accessibility/providers/effective_motion_preferences_provider.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/embed_animated_image.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_dart/export.dart' show StickerAnimationOptions;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart';

const double _kStickerBox = 160;
const int _kStickerRequestSize = 320;
const String _kAspectRatiosKey = 'message_sticker_aspect_ratios';
const int _kMaxPersistedAspectRatios = 512;
const Duration _kPersistDelay = Duration(seconds: 2);

Size _stickerDisplaySize(double? aspectRatio) {
  if (aspectRatio == null || !aspectRatio.isFinite || aspectRatio <= 0) {
    return const Size.square(_kStickerBox);
  }
  return aspectRatio >= 1
      ? Size(_kStickerBox, _kStickerBox / aspectRatio)
      : Size(_kStickerBox * aspectRatio, _kStickerBox);
}

ImageProvider _stickerStillProvider(MessageSticker sticker) =>
    CachedNetworkImageProvider(
      FluxerMediaUrl.sticker(id: sticker.id),
      cacheKey: 'message_sticker_${sticker.id}_s_$_kStickerRequestSize',
    );

final Map<String, double> _stickerAspectRatios = <String, double>{};
final Map<String, Future<double?>> _pendingStickerAspectRatios =
    <String, Future<double?>>{};
Timer? _persistTimer;

Future<void> loadMessageStickerAspectRatios() async {
  try {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? raw = preferences.getString(_kAspectRatiosKey);
    if (raw == null) {
      return;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return;
    }
    for (final MapEntry<String, dynamic> entry in decoded.entries) {
      final Object? value = entry.value;
      if (value is num && value > 0) {
        _stickerAspectRatios.putIfAbsent(entry.key, value.toDouble);
      }
    }
  } on Object catch (_) {}
}

void _rememberStickerAspectRatio(String stickerId, double aspectRatio) {
  _stickerAspectRatios
    ..remove(stickerId)
    ..[stickerId] = aspectRatio;
  _persistTimer?.cancel();
  _persistTimer = Timer(_kPersistDelay, () async {
    final Iterable<MapEntry<String, double>> entries =
        _stickerAspectRatios.entries;
    final int skip = entries.length - _kMaxPersistedAspectRatios;
    final Map<String, double> kept = Map<String, double>.fromEntries(
      skip > 0 ? entries.skip(skip) : entries,
    );
    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      await preferences.setString(_kAspectRatiosKey, jsonEncode(kept));
    } on Object catch (_) {}
  });
}

Future<void> prefetchMessageStickerAspectRatios(
  Iterable<Message> messages, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  final List<Future<double?>> loads = <Future<double?>>[
    for (final Message message in messages)
      for (final MessageSticker sticker in <MessageSticker>[
        ...message.stickers,
        for (final MessageSnapshot snapshot in message.messageSnapshots)
          ...snapshot.stickers,
      ])
        if (!_stickerAspectRatios.containsKey(sticker.id))
          _resolveStickerAspectRatio(sticker),
  ];
  if (loads.isEmpty) {
    return;
  }
  await Future.wait(loads).timeout(timeout, onTimeout: () => const []);
}

Future<double?> _resolveStickerAspectRatio(MessageSticker sticker) {
  final double? known = _stickerAspectRatios[sticker.id];
  if (known != null) {
    return SynchronousFuture<double?>(known);
  }
  return _pendingStickerAspectRatios[sticker.id] ??=
      _loadStickerAspectRatio(sticker).whenComplete(() {
        unawaited(_pendingStickerAspectRatios.remove(sticker.id));
      });
}

Future<double?> _loadStickerAspectRatio(MessageSticker sticker) {
  final Completer<double?> completer = Completer<double?>();
  final ImageStream stream = _stickerStillProvider(
    sticker,
  ).resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (ImageInfo info, bool _) {
      final int width = info.image.width;
      final int height = info.image.height;
      info.dispose();
      stream.removeListener(listener);
      if (width > 0 && height > 0) {
        _rememberStickerAspectRatio(sticker.id, width / height);
      }
      if (!completer.isCompleted) {
        completer.complete(_stickerAspectRatios[sticker.id]);
      }
    },
    onError: (Object _, StackTrace? _) {
      stream.removeListener(listener);
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    },
  );
  stream.addListener(listener);
  return completer.future;
}

class MessageStickerImage extends ConsumerStatefulWidget {
  const MessageStickerImage({required this.sticker, super.key});

  final MessageSticker sticker;

  @override
  ConsumerState<MessageStickerImage> createState() => _MessageStickerImageState();
}

class _MessageStickerImageState extends ConsumerState<MessageStickerImage> {
  double? _aspectRatio;
  File? _meshAnimatedFile;
  File? _meshStaticFile;
  bool _meshResolved = false;
  bool _fallbackVisible = false;
  bool _aspectRequested = false;
  bool _visible = false;
  bool _interacting = false;
  int _meshGeneration = 0;
  Timer? _fallbackTimer;

  MessageSticker get _sticker => widget.sticker;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(MessageStickerImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sticker.id != widget.sticker.id ||
        oldWidget.sticker.animated != widget.sticker.animated) {
      _resetMeshState();
      _start();
    }
  }

  @override
  void dispose() {
    _meshGeneration++;
    _fallbackTimer?.cancel();
    super.dispose();
  }

  void _resetMeshState() {
    _meshGeneration++;
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    _meshAnimatedFile = null;
    _meshStaticFile = null;
    _meshResolved = false;
    _fallbackVisible = false;
    _aspectRequested = false;
    _visible = false;
    _interacting = false;
  }

  void _start() {
    final MessageSticker sticker = _sticker;
    _aspectRatio = _stickerAspectRatios[sticker.id];
    final int generation = _meshGeneration;
    if (!ref.read(meshRuntimeProvider).expressionMeshConfigured) {
      _meshResolved = true;
      _fallbackVisible = true;
      _startNetworkAspect(generation);
      return;
    }
    _fallbackTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || generation != _meshGeneration || _meshResolved) {
        return;
      }
      setState(() {
        _fallbackVisible = true;
      });
      _startNetworkAspect(generation);
    });
    unawaited(_resolveMesh(generation, sticker));
  }

  Future<void> _resolveMesh(int generation, MessageSticker sticker) async {
    final MeshRuntime runtime = ref.read(meshRuntimeProvider);
    List<File?> local;
    try {
      local = await Future.wait<File?>(<Future<File?>>[
        runtime.resolveExpressionFile(
          kind: MeshExpressionKind.sticker,
          expressionId: sticker.id,
          animated: true,
          queryRemote: false,
        ),
        runtime.resolveExpressionFile(
          kind: MeshExpressionKind.sticker,
          expressionId: sticker.id,
          animated: false,
          queryRemote: false,
        ),
      ]);
    } on Object {
      local = const <File?>[null, null];
    }
    if (!mounted || generation != _meshGeneration) {
      return;
    }
    if (local[0] != null || local[1] != null) {
      _applyMeshFiles(generation, sticker, local[0], local[1]);
      if (local[0] == null && runtime.expressionMeshAvailable) {
        unawaited(_fetchRemoteAnimated(generation, sticker, runtime));
      }
      return;
    }
    if (!runtime.expressionMeshAvailable) {
      _finishWithoutMesh(generation);
      return;
    }
    List<File?> remote;
    try {
      remote = await Future.wait<File?>(<Future<File?>>[
        runtime.resolveExpressionFile(
          kind: MeshExpressionKind.sticker,
          expressionId: sticker.id,
          animated: true,
        ),
        runtime.resolveExpressionFile(
          kind: MeshExpressionKind.sticker,
          expressionId: sticker.id,
          animated: false,
        ),
      ]);
    } on Object {
      remote = const <File?>[null, null];
    }
    if (!mounted || generation != _meshGeneration) {
      return;
    }
    if (remote[0] == null && remote[1] == null) {
      _finishWithoutMesh(generation);
      return;
    }
    _applyMeshFiles(generation, sticker, remote[0], remote[1]);
  }

  Future<void> _fetchRemoteAnimated(
    int generation,
    MessageSticker sticker,
    MeshRuntime runtime,
  ) async {
    File? animatedFile;
    try {
      animatedFile = await runtime.resolveExpressionFile(
        kind: MeshExpressionKind.sticker,
        expressionId: sticker.id,
        animated: true,
      );
    } on Object {
      animatedFile = null;
    }
    if (!mounted ||
        generation != _meshGeneration ||
        animatedFile == null) {
      return;
    }
    setState(() => _meshAnimatedFile = animatedFile);
  }

  void _finishWithoutMesh(int generation) {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    if (mounted && generation == _meshGeneration) {
      setState(() {
        _meshResolved = true;
        _fallbackVisible = true;
      });
    }
    _startNetworkAspect(generation);
  }

  void _applyMeshFiles(
    int generation,
    MessageSticker sticker,
    File? animatedFile,
    File? staticFile,
  ) {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    if (!mounted || generation != _meshGeneration) {
      return;
    }
    setState(() {
      _meshAnimatedFile = animatedFile;
      _meshStaticFile = staticFile;
      _meshResolved = true;
    });
    if (_aspectRatio == null) {
      _resolveAspectFromFile(
        generation,
        sticker,
        staticFile ?? animatedFile,
      );
    }
  }

  void _resolveAspectFromFile(
    int generation,
    MessageSticker sticker,
    File? file,
  ) {
    if (file == null) {
      return;
    }
    final ImageStream stream = FileImage(
      file,
    ).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        final int width = info.image.width;
        final int height = info.image.height;
        info.dispose();
        stream.removeListener(listener);
        if (width > 0 && height > 0) {
          _rememberStickerAspectRatio(sticker.id, width / height);
        }
        if (mounted &&
            generation == _meshGeneration &&
            sticker.id == _sticker.id &&
            width > 0 &&
            height > 0) {
          final double ratio = width / height;
          if (ratio != _aspectRatio) {
            setState(() => _aspectRatio = ratio);
          }
        }
      },
      onError: (Object _, StackTrace? _) {
        stream.removeListener(listener);
        _startNetworkAspect(generation);
      },
    );
    stream.addListener(listener);
  }

  void _startNetworkAspect(int generation) {
    if (_aspectRequested || _aspectRatio != null) {
      return;
    }
    _aspectRequested = true;
    final MessageSticker sticker = _sticker;
    unawaited(
      _resolveStickerAspectRatio(sticker).then((double? aspectRatio) {
        if (mounted &&
            generation == _meshGeneration &&
            sticker.id == _sticker.id &&
            aspectRatio != null &&
            aspectRatio != _aspectRatio) {
          setState(() => _aspectRatio = aspectRatio);
        }
      }),
    );
  }

  Widget _buildMeshFile(BuildContext context, File file) {
    return Image.file(
      file,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (BuildContext context, Object _, StackTrace? _) =>
          _buildNetworkImage(context),
    );
  }

  Widget _buildNetworkImage(BuildContext context) {
    final MessageSticker sticker = _sticker;
    if (sticker.animated) {
      return EmbedAnimatedImage(
        animatedUrl: sticker.urlForSize(_kStickerRequestSize),
        staticUrl: FluxerMediaUrl.sticker(id: sticker.id),
        useStickerAnimationPreference: true,
        fit: BoxFit.contain,
      );
    }
    return Image(
      image: _stickerStillProvider(sticker),
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (BuildContext context, Object _, StackTrace? _) => Center(
        child: PhosphorIcon(
          PhosphorIconsDuotone.sticker,
          size: 48,
          color: context.colors.textTertiaryMuted,
        ),
      ),
    );
  }

  Widget _buildMeshImage(BuildContext context) {
    if (!_sticker.animated) {
      final File? file = _meshStaticFile ?? _meshAnimatedFile;
      if (file == null) {
        return _buildNetworkImage(context);
      }
      return _buildMeshFile(context, file);
    }
    final StickerAnimationOptions mode = effectiveMotionOf(
      ref,
      context,
    ).effectiveAnimateStickers;
    Widget buildFor(bool visible) {
      final bool play = visible &&
          resolveStickerPlaybackActive(
            mode: mode,
            interacting: _interacting,
          );
      final File? file = play
          ? (_meshAnimatedFile ?? _meshStaticFile)
          : (_meshStaticFile ?? _meshAnimatedFile);
      if (file == null) {
        return _buildNetworkImage(context);
      }
      return _buildMeshFile(context, file);
    }

    Widget content = VisibilityDetector(
      key: ObjectKey(this),
      onVisibilityChanged: (VisibilityInfo info) {
        final bool visible = info.visibleFraction > 0;
        if (visible == _visible || !mounted) {
          return;
        }
        setState(() => _visible = visible);
      },
      child: buildFor(_visible),
    );
    if (mode == StickerAnimationOptions.animateOnInteraction) {
      content = MouseRegion(
        onEnter: (_) {
          if (!_interacting) {
            setState(() => _interacting = true);
          }
        },
        onExit: (_) {
          if (_interacting) {
            setState(() => _interacting = false);
          }
        },
        child: Listener(
          onPointerDown: (_) {
            if (!_interacting) {
              setState(() => _interacting = true);
            }
          },
          onPointerUp: (_) {
            if (_interacting) {
              setState(() => _interacting = false);
            }
          },
          onPointerCancel: (_) {
            if (_interacting) {
              setState(() => _interacting = false);
            }
          },
          child: content,
        ),
      );
    }
    return content;
  }

  @override
  Widget build(BuildContext context) {
    final MessageSticker sticker = widget.sticker;
    final Widget image;
    if (!_meshResolved && !_fallbackVisible) {
      image = const SizedBox.shrink();
    } else if (_meshResolved &&
        (_meshAnimatedFile != null || _meshStaticFile != null)) {
      image = _buildMeshImage(context);
    } else {
      image = _buildNetworkImage(context);
    }
    return Semantics(
      label: sticker.name,
      image: true,
      child: SizedBox.fromSize(
        size: _stickerDisplaySize(_aspectRatio),
        child: image,
      ),
    );
  }
}
