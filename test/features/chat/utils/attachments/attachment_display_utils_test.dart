import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/attachments/attachment_render_state.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';

void main() {
  group('attachmentEffectiveUrl', () {
    test('prefers proxyUrl when present', () {
      const Attachment attachment = Attachment(
        id: '1',
        filename: 'image.png',
        url: 'https://cdn.example.com/image.png',
        proxyUrl: 'https://proxy.example.com/image.png',
      );
      expect(
        attachmentEffectiveUrl(attachment),
        'https://proxy.example.com/image.png',
      );
    });

    test('falls back to url when proxyUrl is absent', () {
      const Attachment attachment = Attachment(
        id: '1',
        filename: 'image.png',
        url: 'https://cdn.example.com/image.png',
      );
      expect(
        attachmentEffectiveUrl(attachment),
        'https://cdn.example.com/image.png',
      );
    });
  });

  group('attachmentHasLoadableUrl', () {
    test('returns true when proxyUrl is present', () {
      const Attachment attachment = Attachment(
        id: '1',
        filename: 'image.png',
        url: '',
        proxyUrl: 'https://proxy.example.com/image.png',
      );
      expect(attachmentHasLoadableUrl(attachment), isTrue);
    });

    test('returns false when both urls are empty', () {
      const Attachment attachment = Attachment(
        id: '1',
        filename: 'image.png',
        url: '',
      );
      expect(attachmentHasLoadableUrl(attachment), isFalse);
    });
  });

  group('isImageAttachment', () {
    test('detects svg by extension and content type', () {
      expect(isImageAttachment(filename: 'icon.svg'), isTrue);
      expect(
        isImageAttachment(filename: 'attachment', contentType: 'image/svg+xml'),
        isTrue,
      );
      expect(
        isImageAttachment(
          filename: 'attachment',
          contentType: 'image/svg+xml; charset=utf-8',
        ),
        isTrue,
      );
    });

    test('isSvgImageMedia matches mime, filename, and url', () {
      expect(
        isSvgImageMedia(
          url: 'https://cdn.example/attachments/1',
          contentType: 'image/svg+xml',
        ),
        isTrue,
      );
      expect(
        isSvgImageMedia(
          url: 'https://cdn.example/icon.svg',
          filename: 'other.png',
        ),
        isTrue,
      );
      expect(
        isSvgImageMedia(url: 'https://cdn.example/a', filename: 'diagram.svg'),
        isTrue,
      );
      expect(
        isSvgImageMedia(
          url: 'https://cdn.example/a.png',
          contentType: 'image/png',
        ),
        isFalse,
      );
    });
  });

  group('isVideoAttachment', () {
    test('detects common video extensions', () {
      expect(isVideoAttachment(filename: 'clip.mp4'), isTrue);
      expect(isVideoAttachment(filename: 'clip.MOV'), isTrue);
    });

    test('detects video content type', () {
      expect(
        isVideoAttachment(filename: 'attachment', contentType: 'video/mp4'),
        isTrue,
      );
    });

    test('returns false for images', () {
      expect(
        isVideoAttachment(filename: 'CleanShot_2026-07-27_at_19.49.162x.png'),
        isFalse,
      );
      expect(isVideoAttachment(filename: 'attachment'), isFalse);
    });
  });

  group('buildAttachmentRenderState with Mesh media', () {
    test('renders a URL-less Mesh image inline without dimensions', () {
      const Attachment attachment = Attachment(
        id: 'mesh-image',
        filename: 'photo.png',
        url: '',
      );
      final AttachmentRenderState state = buildAttachmentRenderState(
        attachment: attachment,
        inlineAttachmentMedia: true,
        hasMeshSource: true,
      );
      expect(state.type, AttachmentRenderType.image);
      expect(state.canRenderInlineMedia, isTrue);
      expect(state.shouldRenderAsFile, isFalse);
    });

    test('renders a URL-less Mesh video inline without dimensions', () {
      const Attachment attachment = Attachment(
        id: 'mesh-video',
        filename: 'clip.mp4',
        url: '',
      );
      final AttachmentRenderState state = buildAttachmentRenderState(
        attachment: attachment,
        inlineAttachmentMedia: true,
        hasMeshSource: true,
      );
      expect(state.type, AttachmentRenderType.video);
      expect(state.canRenderInlineMedia, isTrue);
      expect(state.shouldRenderAsFile, isFalse);
    });

    test('keeps a URL-less attachment without Mesh as a file', () {
      const Attachment attachment = Attachment(
        id: 'mesh-image',
        filename: 'photo.png',
        url: '',
      );
      final AttachmentRenderState state = buildAttachmentRenderState(
        attachment: attachment,
        inlineAttachmentMedia: true,
      );
      expect(state.type, AttachmentRenderType.image);
      expect(state.canRenderInlineMedia, isFalse);
      expect(state.shouldRenderAsFile, isTrue);
    });

    test('renders a URL-less Mesh audio attachment inline', () {
      const Attachment attachment = Attachment(
        id: 'mesh-audio',
        filename: 'voice.ogg',
        url: '',
        contentType: 'audio/ogg',
      );
      final AttachmentRenderState state = buildAttachmentRenderState(
        attachment: attachment,
        inlineAttachmentMedia: true,
        hasMeshSource: true,
      );
      expect(state.type, AttachmentRenderType.audio);
      expect(state.canRenderInlineMedia, isTrue);
      expect(state.shouldRenderAsFile, isFalse);
    });
  });
}
