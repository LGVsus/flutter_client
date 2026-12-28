import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/attachments/textual_attachment_content.dart';

void main() {
  test(
    'loads URL-less textual content through the provided byte loader',
    () async {
      const Attachment attachment = Attachment(
        id: 'mesh-text',
        filename: 'notes.txt',
        url: '',
        contentType: 'text/plain',
        size: 128,
      );
      final TextualAttachmentContentResult result =
          await fetchTextualAttachmentContent(
            attachment: attachment,
            fetchBytes: () async =>
                Uint8List.fromList(utf8.encode('hola mesh')),
          );
      expect(result.isLoaded, isTrue);
      expect(result.content, 'hola mesh');
    },
  );

  test(
    'reports network error when URL-less content cannot be loaded',
    () async {
      const Attachment attachment = Attachment(
        id: 'mesh-text',
        filename: 'notes.txt',
        url: '',
        contentType: 'text/plain',
      );
      final TextualAttachmentContentResult result =
          await fetchTextualAttachmentContent(attachment: attachment);
      expect(result.isLoaded, isFalse);
      expect(result.error?.type, TextualAttachmentPreviewErrorType.network);
    },
  );
}
