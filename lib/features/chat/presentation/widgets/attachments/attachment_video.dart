import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/domain/fullscreen_video_launch_context.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/attachments/mesh_attachment_controls.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/alt_text.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/hover_actions/hover_actions.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/inline_video_player.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/menu_target/message_media_menu_region.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/chat/utils/attachments/download_service.dart';
import 'package:fluxer_app/features/chat/utils/media/dimension_utils.dart';
import 'package:fluxer_app/features/chat/utils/media/video_playback_utils.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/material_ui.dart';

typedef AttachmentVideoControlsBuilder = ChatVideoControlsBuilder;

class AttachmentVideo extends StatelessWidget {
  const AttachmentVideo({
    required this.attachment,
    this.dimensionSize = MediaDimensionSize.small,
    this.controlsBuilder,
    this.videoActionScope,
    this.mesh,
    super.key,
  });

  final Attachment attachment;
  final MediaDimensionSize dimensionSize;
  final AttachmentVideoControlsBuilder? controlsBuilder;
  final MessageMediaActionScope? videoActionScope;
  final MeshChatDownloadLocator? mesh;

  Future<String?> _preparePlaybackUrl(BuildContext context) async {
    final MeshChatDownloadLocator? mesh = this.mesh;
    if (mesh == null ||
        attachmentHasLoadableUrl(attachment) ||
        !context.mounted) {
      return null;
    }
    return downloadMeshAttachmentFile(
      context: context,
      locator: mesh,
      filename: attachment.filename,
      url: attachmentEffectiveDownloadUrl(
        url: attachment.url,
        isExpired: attachment.expired ?? false,
        proxyUrl: attachment.proxyUrl,
      ),
    );
  }

  Widget _buildPlayer(BuildContext context, {String? localThumbnailPath}) {
    final bool usesMeshPlayback =
        mesh != null && !attachmentHasLoadableUrl(attachment);
    final ChatFullscreenVideoLaunchContext launchContext =
        ChatFullscreenVideoLaunchContext.fromAttachment(
          attachment: attachment,
          layoutDimensions: mediaDimensionsForSize(dimensionSize),
          actionScope: videoActionScope,
        );
    return ChatInlineVideoPlayer(
      semanticLabel:
          resolvedMediaAltText(attachment.description) ?? attachment.filename,
      source: launchContext.source,
      launchContext: launchContext,
      dimensionSize: dimensionSize,
      controlsBuilder: controlsBuilder,
      localThumbnailPath: localThumbnailPath,
      preparePlaybackUrl: usesMeshPlayback
          ? () => _preparePlaybackUrl(context)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final FluxerMediaDimensions dimensions = mediaDimensionsForSize(
      dimensionSize,
    );
    final bool usesMeshPlayback =
        mesh != null && !attachmentHasLoadableUrl(attachment);
    final Size? displaySize =
        constrainMediaSize(
          dimensions: dimensions,
          width: attachment.width,
          height: attachment.height,
        ) ??
        (usesMeshPlayback
            ? chatVideoDisplaySize(
                dimensions: dimensions,
                width: attachment.width,
                height: attachment.height,
              )
            : null);
    return MessageMediaMenuRegion(
      target: messageMediaMenuTargetForAttachment(attachment),
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 3),
        child: MediaAltText(
          altText: attachment.description,
          captionWidth: displaySize?.width ?? dimensions.maxWidth,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: dimensions.maxWidth,
              maxHeight: dimensions.maxHeight,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.backgroundSecondaryAlt,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: MediaHoverActions(
                  size:
                      displaySize ??
                      Size(dimensions.maxWidth, dimensions.maxHeight),
                  filename: attachment.filename,
                  actionScope: videoActionScope,
                  attachment: attachment,
                  downloadUrl: attachmentEffectiveDownloadUrl(
                    url: attachment.url,
                    isExpired: attachment.expired ?? false,
                    proxyUrl: attachment.proxyUrl,
                  ),
                  contentHash: attachment.contentHash,
                  isMatureMedia: attachment.isMatureMedia,
                  favoritesRolloutOnly: true,
                  child: mesh != null
                      ? MeshLocalVideoPathBuilder(
                          mesh: mesh,
                          builder:
                              (BuildContext context, String? localVideoPath) =>
                                  _buildPlayer(
                                    context,
                                    localThumbnailPath: localVideoPath,
                                  ),
                        )
                      : _buildPlayer(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
