import 'dart:async';
import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/features/accessibility/presentation/allow_image_frame_animation.dart';
import 'package:fluxer_app/features/accessibility/providers/effective_motion_preferences_provider.dart';
import 'package:fluxer_app/features/chat/utils/media/dimension_utils.dart';
import 'package:fluxer_markdown/fluxer_markdown.dart';
import 'package:visibility_detector/visibility_detector.dart';

class CachedEmojiImage extends ConsumerStatefulWidget {
  const CachedEmojiImage({
    required this.emojiId,
    required this.animated,
    required this.requestSize,
    required this.size,
    this.errorBuilder,
    this.pauseWhenOffscreen = true,
    this.isInView,
    this.semanticLabel,
    this.preferMesh = true,
    super.key,
  });

  final String emojiId;
  final bool animated;
  final int requestSize;
  final double size;
  final WidgetBuilder? errorBuilder;
  final bool pauseWhenOffscreen;
  final bool? isInView;
  final String? semanticLabel;
  final bool preferMesh;

  @override
  ConsumerState<CachedEmojiImage> createState() => _CachedEmojiImageState();
}

class _CachedEmojiImageState extends ConsumerState<CachedEmojiImage> {
  late final ValueNotifier<bool> _visibleNotifier;
  bool _hideScheduled = false;
  File? _meshAnimatedFile;
  File? _meshStaticFile;
  bool _meshResolved = false;
  bool _fallbackVisible = false;
  int _meshGeneration = 0;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _visibleNotifier = ValueNotifier<bool>(!widget.pauseWhenOffscreen);
    unawaited(_resolveMesh());
  }

  @override
  void didUpdateWidget(CachedEmojiImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emojiId != widget.emojiId ||
        oldWidget.animated != widget.animated ||
        oldWidget.requestSize != widget.requestSize ||
        oldWidget.preferMesh != widget.preferMesh) {
      _meshAnimatedFile = null;
      _meshStaticFile = null;
      _meshResolved = false;
      _fallbackVisible = false;
      _fallbackTimer?.cancel();
      _fallbackTimer = null;
      unawaited(_resolveMesh());
    }
  }

  @override
  void dispose() {
    _hideScheduled = false;
    _meshGeneration++;
    _fallbackTimer?.cancel();
    _visibleNotifier.dispose();
    super.dispose();
  }

  Future<void> _resolveMesh() async {
    final int generation = ++_meshGeneration;
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    if (!widget.preferMesh) {
      return;
    }
    if (_meshResolved || _fallbackVisible) {
      return;
    }
    final MeshRuntime runtime = ref.read(meshRuntimeProvider);
    if (!runtime.expressionMeshConfigured) {
      _meshResolved = true;
      return;
    }
    _fallbackTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || generation != _meshGeneration || _meshResolved) {
        return;
      }
      setState(() {
        _fallbackVisible = true;
      });
    });
    File? animatedFile;
    File? staticFile;
    try {
      if (widget.animated) {
        final List<File?> files = await Future.wait(<Future<File?>>[
          runtime.resolveExpressionFile(
            kind: MeshExpressionKind.emoji,
            expressionId: widget.emojiId,
            animated: true,
          ),
          runtime.resolveExpressionFile(
            kind: MeshExpressionKind.emoji,
            expressionId: widget.emojiId,
            animated: false,
          ),
        ]);
        animatedFile = files[0];
        staticFile = files[1];
      } else {
        staticFile = await runtime.resolveExpressionFile(
          kind: MeshExpressionKind.emoji,
          expressionId: widget.emojiId,
          animated: false,
        );
      }
    } on Object {
      animatedFile = null;
      staticFile = null;
    }
    if (!mounted || generation != _meshGeneration) {
      return;
    }
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    setState(() {
      _meshAnimatedFile = animatedFile;
      _meshStaticFile = staticFile;
      _meshResolved = true;
    });
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!mounted) {
      return;
    }
    final bool visible = info.visibleFraction > 0;
    if (visible) {
      _hideScheduled = false;
      if (!_visibleNotifier.value) {
        _visibleNotifier.value = true;
      }
      return;
    }
    if (!_visibleNotifier.value || _hideScheduled) {
      return;
    }
    _hideScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_hideScheduled) {
        return;
      }
      _hideScheduled = false;
      if (_visibleNotifier.value) {
        _visibleNotifier.value = false;
      }
    });
  }

  bool get _usesPickerVisibility => widget.animated && widget.isInView != null;

  Widget _buildMeshFileImage(BuildContext context, File file) {
    final ({int? width, int? height}) cache = containDecodeCacheSize(
      cellWidth: widget.size,
      cellHeight: widget.size,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    return Image.file(
      file,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      cacheWidth: cache.width,
      cacheHeight: cache.height,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (BuildContext ctx, Object _, StackTrace? _) =>
          widget.errorBuilder?.call(ctx) ??
          _buildImage(ctx, animated: false),
    );
  }

  Widget _buildMeshImage(BuildContext context, {required bool animate}) {
    final bool directFile =
        !widget.animated ||
        (!_usesPickerVisibility && !widget.pauseWhenOffscreen);
    if (directFile) {
      final File? file = animate
          ? (_meshAnimatedFile ?? _meshStaticFile)
          : (_meshStaticFile ?? _meshAnimatedFile);
      if (file == null) {
        return SizedBox(width: widget.size, height: widget.size);
      }
      return _buildMeshFileImage(context, file);
    }
    return VisibilityDetector(
      key: ObjectKey(this),
      onVisibilityChanged: _onVisibilityChanged,
      child: ValueListenableBuilder<bool>(
        valueListenable: _visibleNotifier,
        builder: (BuildContext context, bool visible, Widget? _) {
          final bool play = animate && visible && _visibleNotifier.value;
          final File? file = play
              ? (_meshAnimatedFile ?? _meshStaticFile)
              : (_meshStaticFile ?? _meshAnimatedFile);
          if (file == null) {
            return SizedBox(width: widget.size, height: widget.size);
          }
          return _buildMeshFileImage(context, file);
        },
      ),
    );
  }

  Widget _buildImage(
    BuildContext context, {
    required bool animated,
    Widget Function(BuildContext context, String url)? loadingPlaceholder,
  }) {
    final String url = FluxerMediaUrl.customEmoji(
      id: widget.emojiId,
      animated: animated,
      size: widget.requestSize,
    );
    if (animated) {
      return FluxerEmojiFrameBoundary(
        size: widget.size,
        child: AllowImageFrameAnimation(
          child: FluxerAnimatedEmojiImage(
            url: url,
            // The a2 key skips lossy animated emoji left in the disk cache: https://feedback.fluxer.com/p/2156
            cacheKey: 'emoji_${widget.emojiId}_a2_${widget.requestSize}',
            size: widget.size,
            fallback: _buildImage(context, animated: false),
            placeholder:
                loadingPlaceholder?.call(context, url) ??
                SizedBox(width: widget.size, height: widget.size),
          ),
        ),
      );
    }
    final ({int? width, int? height}) cache = containDecodeCacheSize(
      cellWidth: widget.size,
      cellHeight: widget.size,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    return CachedNetworkImage(
      imageUrl: url,
      cacheKey: 'emoji_${widget.emojiId}_s_${widget.requestSize}',
      width: widget.size,
      height: widget.size,
      memCacheWidth: cache.width,
      memCacheHeight: cache.height,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      fit: BoxFit.contain,
      placeholder:
          loadingPlaceholder ??
          (_, _) => SizedBox(width: widget.size, height: widget.size),
      errorBuilder: widget.errorBuilder != null
          ? (ctx, _, _) => widget.errorBuilder!(ctx)
          : (_, _, _) => SizedBox(width: widget.size, height: widget.size),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? label = widget.semanticLabel;
    final Widget body = _buildBody(context);
    if (label == null) {
      return ExcludeSemantics(child: body);
    }
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: body,
    );
  }

  Widget _buildBody(BuildContext context) {
    final bool animateEmoji = effectiveMotionOf(
      ref,
      context,
    ).effectiveAnimateEmoji;

    if (widget.preferMesh) {
      if (!_meshResolved && !_fallbackVisible) {
        return SizedBox(width: widget.size, height: widget.size);
      }
      if (_meshResolved &&
          (_meshAnimatedFile != null || _meshStaticFile != null)) {
        return _buildMeshImage(
          context,
          animate: widget.animated && animateEmoji,
        );
      }
    }

    if (_usesPickerVisibility) {
      final bool showAnimated = widget.isInView! && animateEmoji;
      if (showAnimated) {
        return _buildImage(
          context,
          animated: true,
          loadingPlaceholder: (BuildContext context, String _) =>
              _buildImage(context, animated: false),
        );
      }
      return _buildImage(context, animated: false);
    }
    if (!widget.animated || !widget.pauseWhenOffscreen) {
      return _buildImage(context, animated: widget.animated && animateEmoji);
    }
    return VisibilityDetector(
      key: ObjectKey(this),
      onVisibilityChanged: _onVisibilityChanged,
      child: ValueListenableBuilder<bool>(
        valueListenable: _visibleNotifier,
        builder: (BuildContext context, bool visible, Widget? _) {
          return _buildImage(context, animated: animateEmoji && visible);
        },
      ),
    );
  }
}
