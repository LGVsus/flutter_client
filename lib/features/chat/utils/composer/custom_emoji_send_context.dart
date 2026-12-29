final RegExp _customEmojiIdPattern = RegExp(r'<a?:[^:]+:(\d+)>');

final class CustomEmojiSendContext {
  const CustomEmojiSendContext({
    required this.markdownByName,
    required this.usableIds,
  });
  const CustomEmojiSendContext.empty()
    : markdownByName = const <String, String>{},
      usableIds = const <String>{};

  final Map<String, String> markdownByName;
  final Set<String> usableIds;

  String? lookupMarkdown(String nameLower) => markdownByName[nameLower];

  bool blocksContent(String content, {String previousContent = ''}) {
    if (!content.contains('<')) {
      return false;
    }
    final Set<String> historicalIds = previousContent.contains('<')
        ? _customEmojiIds(previousContent).toSet()
        : const <String>{};
    for (final String id in _customEmojiIds(content)) {
      if (!usableIds.contains(id) && !historicalIds.contains(id)) {
        return true;
      }
    }
    return false;
  }

  Iterable<String> _customEmojiIds(String content) sync* {
    for (final RegExpMatch match in _customEmojiIdPattern.allMatches(content)) {
      yield match.group(1)!;
    }
  }
}
