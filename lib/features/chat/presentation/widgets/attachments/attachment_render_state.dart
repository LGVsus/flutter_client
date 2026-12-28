import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';

enum AttachmentRenderType { image, video, audio, file }

class AttachmentRenderState {
  const AttachmentRenderState({
    required this.attachment,
    required this.type,
    required this.canRenderInlineMedia,
    this.hasMeshSource = false,
  });

  final Attachment attachment;
  final AttachmentRenderType type;
  final bool canRenderInlineMedia;
  final bool hasMeshSource;

  bool get shouldRenderAsFile =>
      !canRenderInlineMedia ||
      (!attachmentHasLoadableUrl(attachment) && !hasMeshSource);
}

AttachmentRenderState buildAttachmentRenderState({
  required Attachment attachment,
  required bool inlineAttachmentMedia,
  bool hasMeshSource = false,
}) {
  final bool hasUrl = attachmentHasLoadableUrl(attachment);
  final bool hasMediaSource = hasUrl || hasMeshSource;
  final bool canRenderInlineMedia = inlineAttachmentMedia && hasMediaSource;
  final bool canRenderInlineVisualMedia =
      canRenderInlineMedia &&
      (attachment.hasRenderableDimensions || hasMeshSource);
  if (attachment.isImage) {
    return AttachmentRenderState(
      attachment: attachment,
      type: AttachmentRenderType.image,
      canRenderInlineMedia: canRenderInlineVisualMedia,
      hasMeshSource: hasMeshSource,
    );
  }
  if (attachment.isVideo) {
    return AttachmentRenderState(
      attachment: attachment,
      type: AttachmentRenderType.video,
      canRenderInlineMedia: canRenderInlineVisualMedia,
      hasMeshSource: hasMeshSource,
    );
  }
  if (_isAudioAttachment(attachment)) {
    return AttachmentRenderState(
      attachment: attachment,
      type: AttachmentRenderType.audio,
      canRenderInlineMedia: canRenderInlineMedia,
      hasMeshSource: hasMeshSource,
    );
  }
  return AttachmentRenderState(
    attachment: attachment,
    type: AttachmentRenderType.file,
    canRenderInlineMedia: false,
    hasMeshSource: hasMeshSource,
  );
}

bool _isAudioAttachment(Attachment attachment) {
  final String normalizedType = attachment.contentType?.toLowerCase() ?? '';
  if (normalizedType.startsWith('audio/')) {
    return true;
  }
  final String lowerFilename = attachment.filename.toLowerCase();
  return lowerFilename.endsWith('.mp3') ||
      lowerFilename.endsWith('.wav') ||
      lowerFilename.endsWith('.ogg') ||
      lowerFilename.endsWith('.m4a') ||
      lowerFilename.endsWith('.flac') ||
      lowerFilename.endsWith('.aac');
}
