import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/utils/composer/custom_emoji_send_context.dart';

void main() {
  const CustomEmojiSendContext context = CustomEmojiSendContext(
    markdownByName: <String, String>{'party': '<a:party:111>'},
    usableIds: <String>{'111'},
  );

  group('CustomEmojiSendContext.blocksContent', () {
    test('allows custom emojis usable in the current channel', () {
      expect(context.blocksContent('hello <a:party:111>'), isFalse);
      expect(context.blocksContent('hello <:party:111>'), isFalse);
    });

    test('blocks deleted or unknown custom emoji ids', () {
      expect(
        context.blocksContent('hello <a:5341:1583661362888835072>'),
        isTrue,
      );
      expect(context.blocksContent('hello <:party:999>'), isTrue);
    });

    test('blocks a message when any custom emoji is unavailable', () {
      expect(context.blocksContent('<:party:111> <a:old:222>'), isTrue);
    });

    test('blocks custom emojis when no emoji is usable', () {
      expect(
        const CustomEmojiSendContext.empty().blocksContent('<a:party:111>'),
        isTrue,
      );
    });

    test('leaves plain text, unicode and shortcodes untouched', () {
      expect(context.blocksContent('plain text'), isFalse);
      expect(context.blocksContent('hello 😀'), isFalse);
      expect(context.blocksContent('hello :party:'), isFalse);
      expect(context.blocksContent('a < b'), isFalse);
    });

    test('allows keeping a historical unavailable emoji while editing', () {
      expect(
        context.blocksContent(
          'edited <a:old:1583661362888835072>',
          previousContent: 'original <a:old:1583661362888835072>',
        ),
        isFalse,
      );
    });

    test('blocks introducing a new unavailable emoji while editing', () {
      expect(
        context.blocksContent(
          'edited <a:old:1583661362888835072> <a:new:222>',
          previousContent: 'original <a:old:1583661362888835072>',
        ),
        isTrue,
      );
    });
  });
}
