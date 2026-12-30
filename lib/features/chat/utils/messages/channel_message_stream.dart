import 'package:fluxer_app/core/mesh/mesh_sync_state.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/messages/grouping_utils.dart';

enum ChannelStreamType {
  message,
  messageGroupBlocked,
  messageGroupSpammer,
  divider,
  meshGap,
}

extension ChannelStreamTypeX on ChannelStreamType {
  bool get isCollapsedGroup =>
      this == ChannelStreamType.messageGroupBlocked ||
      this == ChannelStreamType.messageGroupSpammer;
}

class ChannelStreamItem {
  const ChannelStreamItem({
    required this.type,
    this.messages = const <Message>[],
    this.groupKey,
    this.dividerDate,
    this.showUnreadDividerBefore = false,
    this.dividerHasUnread = false,
    this.unreadMessageId,
    this.meshGap,
  });

  final ChannelStreamType type;
  final List<Message> messages;
  final String? groupKey;
  final DateTime? dividerDate;
  final bool showUnreadDividerBefore;
  final bool dividerHasUnread;
  final String? unreadMessageId;
  final MeshMissingMessage? meshGap;

  Message? get singleMessage => messages.length == 1 ? messages.first : null;

  bool containsMessageId(String messageId) =>
      messages.any((Message message) => message.id == messageId);
}

typedef IsUserMarkedAsSpammer = bool Function(String userId, int userFlags);

class ChannelCollapseContext {
  const ChannelCollapseContext({
    required this.treatSpam,
    required this.currentUserId,
    required this.blockedUserIds,
    required this.isUserMarkedAsSpammer,
  });

  final bool treatSpam;
  final String? currentUserId;
  final Set<String> blockedUserIds;
  final IsUserMarkedAsSpammer isUserMarkedAsSpammer;

  ChannelStreamType? collapsedTypeFor(Message message) {
    if (message.isUserMessage && blockedUserIds.contains(message.authorId)) {
      return ChannelStreamType.messageGroupBlocked;
    }
    final String? userId = currentUserId;
    if (treatSpam &&
        userId != null &&
        userId.isNotEmpty &&
        message.authorId != userId &&
        isUserMarkedAsSpammer(message.authorId, message.authorPublicFlags)) {
      return ChannelStreamType.messageGroupSpammer;
    }
    return null;
  }
}

class MessageCollapseAssignment {
  const MessageCollapseAssignment({this.collapsedType, this.groupKey});

  final ChannelStreamType? collapsedType;
  final String? groupKey;
}

List<MessageCollapseAssignment> buildMessageCollapseAssignments({
  required List<Message> messages,
  required ChannelCollapseContext context,
}) {
  if (messages.isEmpty) {
    return const <MessageCollapseAssignment>[];
  }
  final List<MessageCollapseAssignment> assignments =
      <MessageCollapseAssignment>[];
  ChannelStreamType? currentType;
  String? currentGroupKey;
  DateTime? previousTimestamp;
  for (final Message message in messages) {
    final ChannelStreamType? collapsedType = context.collapsedTypeFor(message);
    if (collapsedType == null) {
      currentType = null;
      currentGroupKey = null;
      assignments.add(const MessageCollapseAssignment());
      previousTimestamp = message.timestamp;
      continue;
    }
    if (collapsedType != currentType ||
        (previousTimestamp != null &&
            !isSameLocalDay(previousTimestamp, message.timestamp))) {
      currentType = collapsedType;
      currentGroupKey = message.id;
    }
    assignments.add(
      MessageCollapseAssignment(
        collapsedType: collapsedType,
        groupKey: currentGroupKey,
      ),
    );
    previousTimestamp = message.timestamp;
  }
  return assignments;
}

String? getCollapsedMessageGroupKey({
  required List<Message> messages,
  required String messageId,
  required ChannelCollapseContext context,
}) {
  final List<MessageCollapseAssignment> assignments =
      buildMessageCollapseAssignments(messages: messages, context: context);
  for (var i = 0; i < messages.length; i++) {
    if (messages[i].id == messageId) {
      return assignments[i].groupKey;
    }
  }
  return null;
}

String channelStreamDividerKey(String nextMessageId) =>
    'divider-$nextMessageId';

String channelStreamMeshGapKey(String meshGapId) => 'meshGap-$meshGapId';

String channelStreamDividerKeyForNext(ChannelStreamItem next) {
  final MeshMissingMessage? gap = next.meshGap;
  if (gap != null) {
    return channelStreamDividerKey(channelStreamMeshGapKey(gap.id));
  }
  final Message? first = next.messages.isEmpty ? null : next.messages.first;
  if (first != null) {
    return channelStreamDividerKey(first.id);
  }
  return 'divider-empty';
}

class ChannelStreamIndex {
  ChannelStreamIndex._(this.messages);

  static final ChannelStreamIndex empty = ChannelStreamIndex._(
    const <Message>[],
  );

  final List<Message> messages;
  final Map<String, int> _itemByMessageId = <String, int>{};
  final Map<String, int> _itemByGroupKey = <String, int>{};
  final Map<String, int> _itemByDividerKey = <String, int>{};
  final Map<String, int> _itemByMeshGapKey = <String, int>{};
  final Map<String, int> _windowIndexByMessageId = <String, int>{};
  final Map<String, String> _groupByMessageId = <String, String>{};

  int? itemOfMessage(String messageId) => _itemByMessageId[messageId];

  int? itemOfGroup(String groupKey) => _itemByGroupKey[groupKey];

  int? itemOfDivider(String dividerKey) => _itemByDividerKey[dividerKey];

  int? itemOfMeshGap(String meshGapId) => _itemByMeshGapKey[meshGapId];

  int? windowIndexOf(String messageId) => _windowIndexByMessageId[messageId];

  String? groupOfMessage(String messageId) => _groupByMessageId[messageId];
}

List<ChannelStreamItem> createChannelStream({
  required List<Message> messages,
  required String? oldestUnreadMessageId,
  required ChannelCollapseContext context,
  String? groupSplitBoundaryId,
  List<MeshMissingMessage> missingMessages = const <MeshMissingMessage>[],
}) {
  return createIndexedChannelStream(
    messages: messages,
    oldestUnreadMessageId: oldestUnreadMessageId,
    context: context,
    groupSplitBoundaryId: groupSplitBoundaryId,
    missingMessages: missingMessages,
  ).items;
}

({List<ChannelStreamItem> items, ChannelStreamIndex index})
createIndexedChannelStream({
  required List<Message> messages,
  required String? oldestUnreadMessageId,
  required ChannelCollapseContext context,
  String? groupSplitBoundaryId,
  List<MeshMissingMessage> missingMessages = const <MeshMissingMessage>[],
}) {
  if (messages.isEmpty && missingMessages.isEmpty) {
    return (
      items: const <ChannelStreamItem>[],
      index: ChannelStreamIndex.empty,
    );
  }
  final List<MeshMissingMessage> sortedMissing = <MeshMissingMessage>[
    ...missingMessages,
  ]..sort(compareMeshMissingMessages);
  final ChannelStreamIndex index = ChannelStreamIndex._(messages);
  final List<MessageCollapseAssignment> assignments =
      buildMessageCollapseAssignments(messages: messages, context: context);
  final List<ChannelStreamItem> stream = <ChannelStreamItem>[];
  DateTime? lastDateDividerTimestamp;
  String? activeCollapsedGroupKey;
  String? brokenCollapsedGroupKey;
  ChannelStreamItem? activeCollapsedItem;
  bool unreadBoundaryPending = oldestUnreadMessageId != null;
  final bool unreadBoundaryInWindow =
      unreadBoundaryPending &&
      messages.isNotEmpty &&
      compareSnowflakeIds(messages.first.id, oldestUnreadMessageId) < 0;

  void ensureDateDivider(DateTime timestamp) {
    if (lastDateDividerTimestamp == null ||
        !isSameLocalDay(lastDateDividerTimestamp!, timestamp)) {
      activeCollapsedGroupKey = null;
      activeCollapsedItem = null;
      brokenCollapsedGroupKey = null;
      stream.add(
        ChannelStreamItem(
          type: ChannelStreamType.divider,
          dividerDate: timestamp,
        ),
      );
      lastDateDividerTimestamp = timestamp;
    }
  }

  var messageIndex = 0;
  var gapIndex = 0;
  while (messageIndex < messages.length || gapIndex < sortedMissing.length) {
    final MeshMissingMessage? gap = gapIndex < sortedMissing.length
        ? sortedMissing[gapIndex]
        : null;
    final Message? nextMessage = messageIndex < messages.length
        ? messages[messageIndex]
        : null;
    final bool takeGap =
        gap != null &&
        (nextMessage == null || !nextMessage.timestamp.isBefore(gap.timestamp));
    if (takeGap) {
      final String? separatedKey = activeCollapsedGroupKey;
      ensureDateDivider(gap.timestamp);
      if (separatedKey != null && activeCollapsedGroupKey == separatedKey) {
        activeCollapsedGroupKey = null;
        activeCollapsedItem = null;
        brokenCollapsedGroupKey = separatedKey;
      }
      stream.add(
        ChannelStreamItem(type: ChannelStreamType.meshGap, meshGap: gap),
      );
      index._itemByMeshGapKey[gap.id] = stream.length - 1;
      gapIndex++;
      continue;
    }

    final int i = messageIndex;
    final Message message = messages[i];
    final MessageCollapseAssignment assignment = assignments[i];
    ensureDateDivider(message.timestamp);

    final ChannelStreamType? collapsedType = assignment.collapsedType;
    final String? groupKey = assignment.groupKey;

    ChannelStreamItem targetItem;
    if (collapsedType != null && groupKey != null) {
      final ChannelStreamItem? openItem = activeCollapsedItem;
      final bool splitAtBoundary =
          openItem != null &&
          activeCollapsedGroupKey == groupKey &&
          groupSplitBoundaryId != null &&
          openItem.messages.last.id == groupSplitBoundaryId;
      if (openItem != null &&
          activeCollapsedGroupKey == groupKey &&
          !splitAtBoundary) {
        final ChannelStreamItem merged = ChannelStreamItem(
          type: openItem.type,
          messages: <Message>[...openItem.messages, message],
          groupKey: openItem.groupKey,
          showUnreadDividerBefore: openItem.showUnreadDividerBefore,
          unreadMessageId: openItem.unreadMessageId,
        );
        activeCollapsedItem = merged;
        stream[stream.length - 1] = merged;
        targetItem = merged;
      } else {
        activeCollapsedGroupKey = groupKey;
        String resolvedGroupKey = splitAtBoundary ? message.id : groupKey;
        if (!splitAtBoundary && brokenCollapsedGroupKey == groupKey) {
          resolvedGroupKey = '$groupKey-gap-${message.id}';
        }
        if (brokenCollapsedGroupKey == groupKey) {
          brokenCollapsedGroupKey = null;
        }
        final ChannelStreamItem created = ChannelStreamItem(
          type: collapsedType,
          messages: <Message>[message],
          groupKey: resolvedGroupKey,
        );
        activeCollapsedItem = created;
        stream.add(created);
        targetItem = created;
        index._itemByGroupKey.putIfAbsent(
          created.groupKey!,
          () => stream.length - 1,
        );
      }
    } else {
      activeCollapsedGroupKey = null;
      activeCollapsedItem = null;
      targetItem = ChannelStreamItem(
        type: ChannelStreamType.message,
        messages: <Message>[message],
      );
      stream.add(targetItem);
    }
    index._itemByMessageId.putIfAbsent(message.id, () => stream.length - 1);
    index._windowIndexByMessageId.putIfAbsent(message.id, () => i);
    final String? targetGroupKey = targetItem.groupKey;
    if (targetGroupKey != null) {
      index._groupByMessageId[message.id] = targetGroupKey;
    }

    if (unreadBoundaryPending &&
        (oldestUnreadMessageId == message.id ||
            (unreadBoundaryInWindow &&
                compareSnowflakeIds(message.id, oldestUnreadMessageId) > 0))) {
      final ChannelStreamItem? previousItem = stream.length > 1
          ? stream[stream.length - 2]
          : null;
      if (previousItem?.type == ChannelStreamType.divider &&
          previousItem?.dividerDate != null &&
          targetItem.messages.first.id == message.id) {
        stream[stream.length - 2] = ChannelStreamItem(
          type: ChannelStreamType.divider,
          dividerDate: previousItem!.dividerDate,
          dividerHasUnread: true,
        );
      } else {
        final int targetIndex = stream.length - 1;
        stream[targetIndex] = ChannelStreamItem(
          type: targetItem.type,
          messages: targetItem.messages,
          groupKey: targetItem.groupKey,
          showUnreadDividerBefore: true,
          unreadMessageId: collapsedType != null ? message.id : null,
        );
        if (collapsedType != null) {
          activeCollapsedItem = stream[targetIndex];
        }
      }
      unreadBoundaryPending = false;
    }
    messageIndex++;
  }

  for (var i = 0; i + 1 < stream.length; i++) {
    if (stream[i].type == ChannelStreamType.divider) {
      index._itemByDividerKey[channelStreamDividerKeyForNext(stream[i + 1])] =
          i;
    }
  }

  return (items: stream, index: index);
}

int? findChannelStreamDataIndex(
  List<ChannelStreamItem> stream,
  String messageId,
) {
  final int index = stream.indexWhere(
    (ChannelStreamItem item) => item.containsMessageId(messageId),
  );
  return index == -1 ? null : index;
}

ChannelStreamItem? previousRenderableStreamItem(
  List<ChannelStreamItem> stream,
  int index,
) {
  if (index <= 0 || index >= stream.length) {
    return null;
  }
  for (var i = index - 1; i >= 0; i--) {
    final ChannelStreamItem item = stream[i];
    if (item.type == ChannelStreamType.divider) {
      continue;
    }
    return item;
  }
  return null;
}

bool followsCollapsedGroup(List<ChannelStreamItem> stream, int index) =>
    previousRenderableStreamItem(stream, index)?.type.isCollapsedGroup ?? false;

double leadingGroupSpacingBeforeStreamItem(
  List<ChannelStreamItem> stream,
  int index, {
  required double spacing,
}) {
  if (spacing <= 0 || previousRenderableStreamItem(stream, index) == null) {
    return 0;
  }
  return spacing;
}

Message? resolvePreviousMessageForStreamItem(
  List<ChannelStreamItem> stream,
  int index,
) {
  final ChannelStreamItem? previousItem = previousRenderableStreamItem(
    stream,
    index,
  );
  if (previousItem == null) {
    return null;
  }
  if (previousItem.type == ChannelStreamType.meshGap ||
      previousItem.messages.isEmpty) {
    return null;
  }
  if (stream[index].type == ChannelStreamType.message &&
      previousItem.type.isCollapsedGroup) {
    return null;
  }
  return previousItem.messages.last;
}

bool isMessageInRevealedCollapsedGroup({
  required List<Message> messages,
  required String messageId,
  required String? revealedCollapsedGroupKey,
  required ChannelCollapseContext context,
}) {
  if (revealedCollapsedGroupKey == null) {
    return false;
  }
  final String? groupKey = getCollapsedMessageGroupKey(
    messages: messages,
    messageId: messageId,
    context: context,
  );
  return groupKey != null && revealedCollapsedGroupKey == groupKey;
}
