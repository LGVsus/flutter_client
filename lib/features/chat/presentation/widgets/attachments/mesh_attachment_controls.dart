import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/content/mesh_content_service.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/spinner/fluxer_loading_spinner.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';

class MeshAttachmentControls extends ConsumerStatefulWidget {
  const MeshAttachmentControls({
    required this.channelId,
    required this.messageId,
    required this.attachmentId,
    this.authorId,
    super.key,
  });

  final String channelId;
  final String messageId;
  final String attachmentId;
  final String? authorId;

  @override
  ConsumerState<MeshAttachmentControls> createState() =>
      _MeshAttachmentControlsState();
}

class _MeshAttachmentControlsState
    extends ConsumerState<MeshAttachmentControls> {
  static const Duration _refreshInterval = Duration(seconds: 45);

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
      unawaited(_refresh());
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
        unawaited(_refresh());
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
        unawaited(_refresh());
      }
    }
  }

  Future<void> _refresh() async {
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

  Future<void> _download() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final MeshChatDownloadResult result = await ref
          .read(meshRuntimeProvider)
          .downloadChatAttachment(
            channelId: widget.channelId,
            messageId: widget.messageId,
            attachmentId: widget.attachmentId,
            authorUserId: widget.authorId,
          );
      if (!mounted) {
        return;
      }
      if (result.outcome != MeshContentDownloadOutcome.complete) {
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
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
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
    if (state.totalSeeders > 0) {
      if (children.isNotEmpty) {
        children.add(Text('·', style: statusStyle));
      }
      children.add(
        Text(
          l10n.meshAttachmentSeederCount(state.totalSeeders),
          style: statusStyle,
        ),
      );
    }
    if (!state.downloaded) {
      children.add(
        _MeshAttachmentActionButton(
          label: l10n.chatAttachmentDownload,
          onPressed: _busy || !runtime.contentPlaneReady
              ? null
              : () => unawaited(_download()),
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
    }
    if (_busy) {
      children.add(
        const SizedBox.square(
          dimension: 12,
          child: FluxerLoadingSpinner(size: FluxerLoadingSpinnerSize.small),
        ),
      );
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
