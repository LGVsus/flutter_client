import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_service.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/utils/attachments/download_service.dart';
import 'package:fluxer_app/features/chat/utils/attachments/mesh_download_warning.dart';
import 'package:fluxer_app/features/ui/spinner/fluxer_loading_spinner.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

const int kMeshImageAutoDownloadMaxBytes = 5 * 1024 * 1024;
const double _kMeshImagePreviewBlurSigma = 12;

class MeshAttachmentControls extends ConsumerStatefulWidget {
  const MeshAttachmentControls({
    required this.channelId,
    required this.messageId,
    required this.attachmentId,
    this.filename,
    this.contentType,
    this.authorId,
    this.showDownload = true,
    super.key,
  });

  final String channelId;
  final String messageId;
  final String attachmentId;
  final String? filename;
  final String? contentType;
  final String? authorId;
  final bool showDownload;

  @override
  ConsumerState<MeshAttachmentControls> createState() =>
      _MeshAttachmentControlsState();
}

class _MeshAttachmentControlsState
    extends ConsumerState<MeshAttachmentControls> {
  static const Duration _refreshInterval = Duration(seconds: 10);

  MeshChatAttachmentState? _state;
  Timer? _refreshTimer;
  MeshRuntime? _runtime;
  bool _busy = false;
  bool _lastContentPlaneReady = false;
  int _refreshToken = 0;

  bool get _enabled => isFluxerMeshSupported && MeshConfig.isConfigured;

  @override
  void initState() {
    super.initState();
    if (!_enabled) {
      return;
    }
    final MeshRuntime runtime = ref.read(meshRuntimeProvider);
    _runtime = runtime;
    _lastContentPlaneReady = runtime.contentPlaneReady;
    runtime.chatAttachmentStateRevision.addListener(_onRuntimeChanged);
    runtime.status.addListener(_onRuntimeStatusChanged);
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      if (_runtime?.contentPlaneReady ?? false) {
        unawaited(_refresh());
      }
    });
    if (runtime.contentPlaneReady) {
      unawaited(_refreshInitial());
    }
  }

  @override
  void didUpdateWidget(covariant MeshAttachmentControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.channelId != widget.channelId ||
        oldWidget.messageId != widget.messageId ||
        oldWidget.attachmentId != widget.attachmentId) {
      setState(() => _state = null);
      if (_enabled) {
        unawaited(_refreshInitial());
      }
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _runtime?.chatAttachmentStateRevision.removeListener(_onRuntimeChanged);
    _runtime?.status.removeListener(_onRuntimeStatusChanged);
    super.dispose();
  }

  void _onRuntimeChanged() {
    if (mounted) {
      unawaited(_refresh());
    }
  }

  void _onRuntimeStatusChanged() {
    final MeshRuntime? runtime = _runtime;
    if (runtime == null) {
      return;
    }
    final bool ready = runtime.contentPlaneReady;
    if (ready != _lastContentPlaneReady) {
      _lastContentPlaneReady = ready;
      if (mounted) {
        unawaited(_refreshInitial());
      }
    }
  }

  Future<void> _refreshInitial() async {
    await _refresh(includeRemoteSeeders: false);
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _refresh({bool includeRemoteSeeders = true}) async {
    if (!_enabled) {
      return;
    }
    final int token = ++_refreshToken;
    try {
      final MeshChatAttachmentState state = await ref
          .read(meshRuntimeProvider)
          .chatAttachmentState(
            channelId: widget.channelId,
            messageId: widget.messageId,
            attachmentId: widget.attachmentId,
            includeRemoteSeeders: includeRemoteSeeders,
          );
      if (!mounted || token != _refreshToken) {
        return;
      }
      setState(() => _state = state);
    } on Object {
      if (!mounted || token != _refreshToken || _state != null) {
        return;
      }
      setState(() => _state = const MeshChatAttachmentState());
    }
  }

  Future<void> _stopSharing() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(meshRuntimeProvider)
          .stopSeedingChatAttachment(
            channelId: widget.channelId,
            messageId: widget.messageId,
            attachmentId: widget.attachmentId,
          );
      await _refresh();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _startSharing() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(meshRuntimeProvider)
          .startSeedingChatAttachment(
            channelId: widget.channelId,
            messageId: widget.messageId,
            attachmentId: widget.attachmentId,
          );
      await _refresh();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _downloadAttachment() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await downloadChatAttachmentFile(
        context: context,
        url: '',
        filename: widget.filename,
        contentType: widget.contentType,
        mesh: MeshChatDownloadLocator(
          channelId: widget.channelId,
          messageId: widget.messageId,
          attachmentId: widget.attachmentId,
          authorId: widget.authorId,
        ),
      );
      await _refresh();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) {
      return const SizedBox.shrink();
    }
    final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
    final MeshChatAttachmentState? state = _state;
    if (!runtime.contentPlaneReady || state == null) {
      return const SizedBox.shrink();
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final TextStyle statusStyle = context.textStyles.smallText.copyWith(
      color: context.colors.textChatMuted,
      fontSize: 10,
      height: 1.2,
    );
    final List<Widget> children = <Widget>[];
    if (!state.downloaded) {
      children.add(Text(l10n.meshAttachmentNotDownloaded, style: statusStyle));
    }
    if (state.registeredSeeders > 0) {
      if (children.isNotEmpty) {
        children.add(Text('·', style: statusStyle));
      }
      children.add(
        Text(
          l10n.meshAttachmentSeederPresence(
            state.activeSeeders,
            state.registeredSeeders,
          ),
          style: statusStyle,
        ),
      );
    }
    if (state.leechers > 0) {
      if (children.isNotEmpty) {
        children.add(Text('·', style: statusStyle));
      }
      children.add(
        Text(
          l10n.meshAttachmentLeecherCount(state.leechers),
          style: statusStyle,
        ),
      );
    }
    if (widget.showDownload) {
      children.add(
        _MeshAttachmentActionButton(
          label: l10n.chatAttachmentDownload,
          onPressed: _busy ? null : () => unawaited(_downloadAttachment()),
        ),
      );
    }
    if (state.seeding) {
      children.add(
        _MeshAttachmentActionButton(
          label: l10n.meshAttachmentStopSharing,
          onPressed: _busy ? null : () => unawaited(_stopSharing()),
        ),
      );
    } else if (state.downloaded) {
      children.add(
        _MeshAttachmentActionButton(
          label: l10n.meshAttachmentResumeSharing,
          onPressed: _busy ? null : () => unawaited(_startSharing()),
        ),
      );
    }
    if (_busy) {
      children.add(
        const SizedBox.square(
          dimension: 12,
          child: FluxerLoadingSpinner(size: FluxerLoadingSpinnerSize.small),
        ),
      );
    }
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}

class _MeshAttachmentActionButton extends StatelessWidget {
  const _MeshAttachmentActionButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: context.colors.brandPrimary,
        disabledForegroundColor: context.colors.textChatMuted.withValues(
          alpha: 0.5,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        textStyle: context.textStyles.smallText.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
      child: Text(label),
    );
  }
}

class MeshImageDownloadOverlay extends ConsumerStatefulWidget {
  const MeshImageDownloadOverlay({
    required this.mesh,
    required this.child,
    this.sizeBytes,
    this.fallbackUrl,
    this.fallbackFilename,
    this.onDownloaded,
    this.downloadedChildBuilder,
    super.key,
  });

  final MeshChatDownloadLocator? mesh;
  final int? sizeBytes;
  final String? fallbackUrl;
  final String? fallbackFilename;
  final VoidCallback? onDownloaded;
  final Widget Function(BuildContext context, String? localPath)?
  downloadedChildBuilder;
  final Widget child;

  @override
  ConsumerState<MeshImageDownloadOverlay> createState() =>
      _MeshImageDownloadOverlayState();
}

class _MeshImageDownloadOverlayState
    extends ConsumerState<MeshImageDownloadOverlay> {
  MeshChatAttachmentState? _state;
  MeshRuntime? _runtime;
  bool _busy = false;
  bool _manualDownload = false;
  bool _autoTriggered = false;
  bool _lastContentPlaneReady = false;
  int _refreshToken = 0;

  bool get _enabled =>
      widget.mesh != null && isFluxerMeshSupported && MeshConfig.isConfigured;

  bool get _isSmall =>
      widget.sizeBytes != null &&
      widget.sizeBytes! <= kMeshImageAutoDownloadMaxBytes;

  @override
  void initState() {
    super.initState();
    if (!_enabled) {
      return;
    }
    final MeshRuntime runtime = ref.read(meshRuntimeProvider);
    _runtime = runtime;
    _lastContentPlaneReady = runtime.contentPlaneReady;
    runtime.chatAttachmentStateRevision.addListener(_onRuntimeChanged);
    runtime.status.addListener(_onRuntimeStatusChanged);
    if (runtime.contentPlaneReady) {
      unawaited(_refreshInitial());
    }
  }

  @override
  void didUpdateWidget(covariant MeshImageDownloadOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mesh?.channelId != widget.mesh?.channelId ||
        oldWidget.mesh?.messageId != widget.mesh?.messageId ||
        oldWidget.mesh?.attachmentId != widget.mesh?.attachmentId) {
      _autoTriggered = false;
      _state = null;
      if (_enabled) {
        unawaited(_refreshInitial());
      }
    }
  }

  @override
  void dispose() {
    _runtime?.chatAttachmentStateRevision.removeListener(_onRuntimeChanged);
    _runtime?.status.removeListener(_onRuntimeStatusChanged);
    super.dispose();
  }

  void _onRuntimeChanged() {
    if (mounted) {
      unawaited(_refresh());
    }
  }

  void _onRuntimeStatusChanged() {
    final MeshRuntime? runtime = _runtime;
    if (runtime == null) {
      return;
    }
    final bool ready = runtime.contentPlaneReady;
    if (ready != _lastContentPlaneReady) {
      _lastContentPlaneReady = ready;
      if (mounted) {
        unawaited(_refreshInitial());
      }
    }
  }

  Future<void> _refreshInitial() async {
    await _refresh(includeRemoteSeeders: false);
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _refresh({bool includeRemoteSeeders = true}) async {
    final MeshChatDownloadLocator? mesh = widget.mesh;
    if (!_enabled || mesh == null) {
      return;
    }
    final int token = ++_refreshToken;
    try {
      final MeshChatAttachmentState state = await ref
          .read(meshRuntimeProvider)
          .chatAttachmentState(
            channelId: mesh.channelId,
            messageId: mesh.messageId,
            attachmentId: mesh.attachmentId,
            includeRemoteSeeders: includeRemoteSeeders,
          );
      if (!mounted || token != _refreshToken) {
        return;
      }
      setState(() => _state = state);
      if (!state.downloaded &&
          !_autoTriggered &&
          _isSmall &&
          !_busy &&
          isMeshDownloadWarningDismissed(context)) {
        _autoTriggered = true;
        unawaited(_download(manual: false));
      }
    } on Object {
      if (!mounted || token != _refreshToken || _state != null) {
        return;
      }
      setState(() => _state = const MeshChatAttachmentState());
    }
  }

  Future<String?> _guildIdForChannel(String channelId) async {
    final String? guildId =
        (await ref
                .read(fluxerDatabaseProvider)
                .channelDao
                .getChannelById(channelId))
            ?.guildId;
    return guildId == null || guildId.isEmpty ? null : guildId;
  }

  Future<void> _download({required bool manual}) async {
    final MeshChatDownloadLocator? mesh = widget.mesh;
    if (_busy || mesh == null) {
      return;
    }
    if (!await confirmMeshDownloadWarning(context, background: !manual)) {
      return;
    }
    if (!mounted || _busy) {
      return;
    }
    setState(() {
      _busy = true;
      _manualDownload = manual;
    });
    try {
      final String? guildId = await _guildIdForChannel(mesh.channelId);
      final String fallbackUrl = widget.fallbackUrl?.trim() ?? '';
      final MeshChatDownloadResult result = await ref
          .read(meshRuntimeProvider)
          .downloadChatAttachment(
            channelId: mesh.channelId,
            messageId: mesh.messageId,
            attachmentId: mesh.attachmentId,
            authorUserId: mesh.authorId,
            guildId: guildId,
            fallbackDownload: fallbackUrl.isEmpty
                ? null
                : () => downloadAttachmentBytesForMesh(fallbackUrl),
            fallbackRangeDownload: fallbackUrl.isEmpty
                ? null
                : (int offset, int length) =>
                      downloadAttachmentRangeBytesForMesh(
                        fallbackUrl,
                        offset,
                        length,
                      ),
            fallbackFilename: widget.fallbackFilename,
          );
      if (!mounted) {
        return;
      }
      final bool completed =
          result.outcome == MeshContentDownloadOutcome.complete;
      if (!completed && manual) {
        final FluxerLocalizations l10n = FluxerLocalizations.of(context);
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.chatAttachmentDownloadFailedToast,
                variant: FluxerToastVariant.danger,
              ),
            );
      }
      await _refresh();
      if (completed && mounted) {
        widget.onDownloaded?.call();
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _manualDownload = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) {
      return widget.child;
    }
    final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
    final MeshChatAttachmentState? state = _state;
    if (!runtime.contentPlaneReady || state == null) {
      return widget.child;
    }
    if (state.downloaded) {
      return widget.downloadedChildBuilder?.call(context, state.localPath) ??
          widget.child;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool autoDownloading = _busy && !_manualDownload;
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        IgnorePointer(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: _kMeshImagePreviewBlurSigma,
              sigmaY: _kMeshImagePreviewBlurSigma,
            ),
            child: widget.child,
          ),
        ),
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _busy ? () {} : () => unawaited(_download(manual: true)),
            child: Center(
              child: autoDownloading
                  ? const SizedBox.square(
                      dimension: 24,
                      child: FluxerLoadingSpinner(
                        size: FluxerLoadingSpinnerSize.small,
                      ),
                    )
                  : Semantics(
                      button: true,
                      label: l10n.chatAttachmentDownload,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.58),
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _busy
                              ? null
                              : () => unawaited(_download(manual: true)),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: PhosphorIcon(
                              PhosphorIconsBold.downloadSimple,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

typedef MeshLocalVideoPathWidgetBuilder = Widget Function(
  BuildContext context,
  String? localPath,
);

class MeshLocalVideoPathBuilder extends ConsumerStatefulWidget {
  const MeshLocalVideoPathBuilder({
    required this.mesh,
    required this.builder,
    super.key,
  });

  final MeshChatDownloadLocator? mesh;
  final MeshLocalVideoPathWidgetBuilder builder;

  @override
  ConsumerState<MeshLocalVideoPathBuilder> createState() =>
      _MeshLocalVideoPathBuilderState();
}

class _MeshLocalVideoPathBuilderState
    extends ConsumerState<MeshLocalVideoPathBuilder> {
  MeshChatAttachmentState? _state;
  MeshRuntime? _runtime;
  bool _lastContentPlaneReady = false;
  int _refreshToken = 0;

  bool get _enabled =>
      widget.mesh != null && isFluxerMeshSupported && MeshConfig.isConfigured;

  @override
  void initState() {
    super.initState();
    if (!_enabled) {
      return;
    }
    final MeshRuntime runtime = ref.read(meshRuntimeProvider);
    _runtime = runtime;
    _lastContentPlaneReady = runtime.contentPlaneReady;
    runtime.chatAttachmentStateRevision.addListener(_onRuntimeChanged);
    runtime.status.addListener(_onRuntimeStatusChanged);
    if (runtime.contentPlaneReady) {
      unawaited(_refresh());
    }
  }

  @override
  void didUpdateWidget(covariant MeshLocalVideoPathBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mesh?.channelId != widget.mesh?.channelId ||
        oldWidget.mesh?.messageId != widget.mesh?.messageId ||
        oldWidget.mesh?.attachmentId != widget.mesh?.attachmentId) {
      _state = null;
      if (_enabled) {
        unawaited(_refresh());
      }
    }
  }

  @override
  void dispose() {
    _runtime?.chatAttachmentStateRevision.removeListener(_onRuntimeChanged);
    _runtime?.status.removeListener(_onRuntimeStatusChanged);
    super.dispose();
  }

  void _onRuntimeChanged() {
    if (mounted) {
      unawaited(_refresh());
    }
  }

  void _onRuntimeStatusChanged() {
    final MeshRuntime? runtime = _runtime;
    if (runtime == null) {
      return;
    }
    final bool ready = runtime.contentPlaneReady;
    if (ready != _lastContentPlaneReady) {
      _lastContentPlaneReady = ready;
      if (mounted) {
        unawaited(_refresh());
      }
    }
  }

  Future<void> _refresh() async {
    final MeshChatDownloadLocator? mesh = widget.mesh;
    if (!_enabled || mesh == null) {
      return;
    }
    final int token = ++_refreshToken;
    try {
      final MeshChatAttachmentState state = await ref
          .read(meshRuntimeProvider)
          .chatAttachmentState(
            channelId: mesh.channelId,
            messageId: mesh.messageId,
            attachmentId: mesh.attachmentId,
            includeRemoteSeeders: false,
          );
      if (!mounted || token != _refreshToken) {
        return;
      }
      setState(() => _state = state);
    } on Object {
      if (!mounted || token != _refreshToken || _state != null) {
        return;
      }
      setState(() => _state = const MeshChatAttachmentState());
    }
  }

  @override
  Widget build(BuildContext context) {
    final String localPath = _state?.localPath?.trim() ?? '';
    return widget.builder(context, localPath.isEmpty ? null : localPath);
  }
}
