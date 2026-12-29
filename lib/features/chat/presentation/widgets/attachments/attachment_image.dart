import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/domain/fullscreen_video_launch_context.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/forward_message_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/attachments/mesh_attachment_controls.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/alt_text.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/embed_animated_image.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/hover_actions/hover_actions.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/load_error_placeholder.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/network_image.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/thumb_hash_placeholder.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/double_tap_exemption.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/spoiler_overlay.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/chat/utils/attachments/download_service.dart';
import 'package:fluxer_app/features/chat/utils/embeds/animated_image_url.dart';
import 'package:fluxer_app/features/chat/utils/media/dimension_utils.dart';
import 'package:fluxer_app/features/chat/utils/media/hdr_aware_image_url.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/features/ui/media_viewer/attachment_media_viewer.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_gesture_detector.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AttachmentImage extends ConsumerWidget {
  final Attachment attachment;
  final MediaDimensionSize dimensionSize;
  final bool revealSpoiler;
  final bool wrapWithSpoiler;
  final List<Attachment>? imageGallery;
  final int imageGalleryIndex;
  final String? channelId;
  final String? messageId;
  final MessageMediaActionScope? mediaActionScope;
  final bool showGifIndicator;
  final MeshChatDownloadLocator? mesh;

  const AttachmentImage({
    required this.attachment,
    this.dimensionSize = MediaDimensionSize.small,
    this.revealSpoiler = false,
    this.wrapWithSpoiler = true,
    this.imageGallery,
    this.imageGalleryIndex = 0,
    this.channelId,
    this.messageId,
    this.mediaActionScope,
    this.showGifIndicator = true,
    this.mesh,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HdrDisplayMode hdrDisplayMode = ref.watch(
      appearancePreferencesProvider.select(
        (AppearancePreferencesState state) => state.hdrDisplayMode,
      ),
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) =>
          _buildImage(
            context,
            hdrDisplayMode: hdrDisplayMode,
            dimensions: mediaDimensionsWithinWidth(
              mediaDimensionsForSize(dimensionSize),
              constraints.maxWidth,
            ),
          ),
    );
  }

  Widget _buildImage(
    BuildContext context, {
    required HdrDisplayMode hdrDisplayMode,
    required FluxerMediaDimensions dimensions,
  }) {
    final Size? constrainedSize = constrainMediaSize(
      dimensions: dimensions,
      width: attachment.width,
      height: attachment.height,
    );
    if (constrainedSize == null &&
        (mesh == null || attachmentHasLoadableUrl(attachment))) {
      return const SizedBox.shrink();
    }
    final Size displaySize =
        constrainedSize ?? _meshFallbackDisplaySize(dimensions);
    final List<Attachment> gallery = _buildGallery();
    final bool animate = attachment.isAnimated;
    final String effectiveUrl = attachmentEffectiveUrl(attachment);
    final Widget image = _buildImageFrame(
      context,
      hdrDisplayMode: hdrDisplayMode,
      displaySize: displaySize,
      gallery: gallery,
      animate: animate,
      effectiveUrl: effectiveUrl,
      localPath: null,
    );
    final Widget withMesh = mesh == null || attachmentHasLoadableUrl(attachment)
        ? image
        : MeshImageDownloadOverlay(
            mesh: mesh,
            sizeBytes: attachment.size,
            fallbackUrl: attachmentEffectiveDownloadUrl(
              url: attachment.url,
              isExpired: attachment.expired ?? false,
              proxyUrl: attachment.proxyUrl,
            ),
            fallbackFilename: attachment.filename,
            downloadedChildBuilder: (BuildContext context, String? localPath) =>
                _buildImageFrame(
                  context,
                  hdrDisplayMode: hdrDisplayMode,
                  displaySize: displaySize,
                  gallery: gallery,
                  animate: animate,
                  effectiveUrl: effectiveUrl,
                  localPath: localPath,
                ),
            child: image,
          );
    if (!wrapWithSpoiler) {
      return withMesh;
    }
    return SpoilerOverlay(
      isSpoiler: attachment.isSpoiler,
      initiallyRevealed: revealSpoiler,
      child: withMesh,
    );
  }

  Widget _buildImageFrame(
    BuildContext context, {
    required HdrDisplayMode hdrDisplayMode,
    required Size displaySize,
    required List<Attachment> gallery,
    required bool animate,
    required String effectiveUrl,
    required String? localPath,
  }) {
    final bool hasLocalPath = localPath != null && localPath.isNotEmpty;
    final bool canOpen =
        gallery.isNotEmpty &&
        (attachmentHasLoadableUrl(attachment) || hasLocalPath);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 3),
      child: MediaAltText(
        altText: attachment.description,
        captionWidth: displaySize.width,
        child: SizedBox(
          width: displaySize.width,
          height: displaySize.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: MediaHoverActions(
              size: displaySize,
              filename: attachment.filename,
              actionScope: mediaActionScope,
              attachment: attachment,
              downloadUrl: attachmentEffectiveDownloadUrl(
                url: attachment.url,
                isExpired: attachment.expired ?? false,
                proxyUrl: attachment.proxyUrl,
              ),
              contentHash: attachment.contentHash,
              isMatureMedia: attachment.isMatureMedia,
              child: Stack(
                children: [
                  Semantics(
                    button: canOpen,
                    image: true,
                    label: showGifIndicator && animate
                        ? '${_semanticLabel(context)}, ${FluxerLocalizations.of(context).savedMediaGifBadge}'
                        : _semanticLabel(context),
                    child: MessageDoubleTapExempt(
                      child: FluxerGestureDetector(
                        onTap: canOpen
                            ? () => _openGallery(
                                context,
                                gallery,
                                localPath: localPath,
                              )
                            : null,
                        child: SizedBox.expand(
                          child: _buildImageVisual(
                            context,
                            hdrDisplayMode: hdrDisplayMode,
                            animate: animate,
                            effectiveUrl: effectiveUrl,
                            displaySize: displaySize,
                            localPath: localPath,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showGifIndicator && animate)
                    PositionedDirectional(
                      start: 8,
                      bottom: 8,
                      child: ExcludeSemantics(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              'GIF',
                              style: context.textStyles.smallText.copyWith(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageVisual(
    BuildContext context, {
    required HdrDisplayMode hdrDisplayMode,
    required bool animate,
    required String effectiveUrl,
    required Size displaySize,
    required String? localPath,
  }) {
    final ({int? width, int? height}) cache = coverDecodeCacheSize(
      cellWidth: displaySize.width,
      cellHeight: displaySize.height,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      sourceWidth: attachment.width,
      sourceHeight: attachment.height,
    );
    if (localPath != null && localPath.isNotEmpty) {
      return Image.file(
        File(localPath),
        fit: BoxFit.cover,
        gaplessPlayback: true,
        cacheWidth: cache.width,
        cacheHeight: cache.height,
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) => const MediaLoadErrorPlaceholder(),
      );
    }
    if (effectiveUrl.trim().isEmpty) {
      return _buildImagePlaceholder(context);
    }
    if (animate) {
      return EmbedAnimatedImage(
        animatedUrl: animatedEmbedImageUrl(effectiveUrl),
        staticUrl: staticEmbedImageUrl(effectiveUrl),
        placeholder: _buildImagePlaceholder(context),
        errorPlaceholder: const MediaLoadErrorPlaceholder(),
      );
    }
    return _AttachmentStaticImage(
      imageUrl: buildHdrAwareImageUrl(
        url: effectiveUrl,
        mode: hdrDisplayMode,
        contentType: attachment.contentType,
        width: cache.width,
        height: cache.height,
      ),
      filename: attachment.filename,
      contentType: attachment.contentType,
      displaySize: displaySize,
      placeholder: _buildImagePlaceholder(context),
    );
  }

  void _openGallery(
    BuildContext context,
    List<Attachment> gallery, {
    String? localPath,
  }) {
    unawaited(
      showAttachmentMediaViewer(
        context,
        items: [
          for (final Attachment item in gallery)
            AttachmentMediaViewerItem.fromAttachment(
              item,
              localPath: item.id == attachment.id ? localPath : null,
            ),
        ],
        initialIndex: imageGalleryIndex.clamp(0, gallery.length - 1),
        channelId: channelId,
        onForward: (channelId != null && messageId != null)
            ? (int index) => showForwardMediaSheet(
                context,
                sourceChannelId: channelId!,
                sourceMessageId: messageId!,
                attachmentIds: <String>[gallery[index].id],
              )
            : null,
        actionScope: mediaActionScope,
      ),
    );
  }

  String _semanticLabel(BuildContext context) {
    final String? description = resolvedMediaAltText(attachment.description);
    if (description != null) {
      return description;
    }
    final String filename = attachment.filename.trim();
    if (filename.isNotEmpty) {
      return filename;
    }
    return FluxerLocalizations.of(context).messageAccessibilityImageSummary;
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return ColoredBox(
      color: context.colors.backgroundSecondaryAlt,
      child: MediaThumbHashPlaceholder(
        thumbHash: attachment.placeholder,
        fallback: const Skeletonizer(child: SizedBox.expand()),
      ),
    );
  }

  Size _meshFallbackDisplaySize(FluxerMediaDimensions dimensions) {
    const double aspectRatio = 4 / 3;
    double width = dimensions.maxWidth;
    double height = width / aspectRatio;
    if (height > dimensions.maxHeight) {
      height = dimensions.maxHeight;
      width = height * aspectRatio;
    }
    return Size(width, height);
  }

  List<Attachment> _buildGallery() {
    if (imageGallery != null && imageGallery!.isNotEmpty) {
      return imageGallery!;
    }
    if (!attachmentHasLoadableUrl(attachment) && mesh == null) {
      return const <Attachment>[];
    }
    return <Attachment>[attachment];
  }
}

class _AttachmentStaticImage extends StatelessWidget {
  const _AttachmentStaticImage({
    required this.imageUrl,
    required this.filename,
    required this.contentType,
    required this.displaySize,
    required this.placeholder,
  });

  final String imageUrl;
  final String filename;
  final String? contentType;
  final Size displaySize;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final double devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return ChatNetworkImage(
      imageUrl: imageUrl,
      filename: filename,
      contentType: contentType,
      width: displaySize.width,
      height: displaySize.height,
      memCacheWidth: (displaySize.width * devicePixelRatio).round(),
      memCacheHeight: (displaySize.height * devicePixelRatio).round(),
      fit: BoxFit.cover,
      placeholder: placeholder,
      errorPlaceholder: const MediaLoadErrorPlaceholder(),
    );
  }
}
