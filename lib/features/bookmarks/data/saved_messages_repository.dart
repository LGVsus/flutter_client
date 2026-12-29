import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/features/bookmarks/domain/bookmark_item.dart';
import 'package:fluxer_app/features/bookmarks/domain/saved_messages.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart';

const int kSavedMessagesPageSize = 50;

class SavedMessagesRepository {
  SavedMessagesRepository({
    required this._database,
    required this._client,
    required this._currentUserId,
  });

  final db.FluxerDatabase _database;
  final FluxerClient _client;
  final String? _currentUserId;

  Future<SavedMessagesFetchPage> fetch({String? before}) async {
    final List<SavedMessageEntryResponse> entries = await _client.users
        .listSavedMessages(limit: '$kSavedMessagesPageSize', before: before);
    final List<Message> messages = <Message>[];
    final List<SavedMessageMissingEntry> missing = <SavedMessageMissingEntry>[];
    final List<db.MessagesCompanion> toUpsert = <db.MessagesCompanion>[];
    for (final SavedMessageEntryResponse entry in entries) {
      final MessageResponseSchema? schema = entry.message;
      if (entry.status == SavedMessageStatusSchema.available &&
          schema != null) {
        final Message message = Message.fromSdk(
          schema,
          currentUserId: _currentUserId,
        );
        messages.add(message);
        toUpsert.add(message.toCompanion());
      } else {
        missing.add(
          SavedMessageMissingEntry(
            id: entry.id,
            channelId: entry.channelId,
            messageId: entry.messageId,
          ),
        );
      }
    }
    final List<Message> localMessages = await _localMeshMessages();
    messages
      ..addAll(localMessages)
      ..sort((Message a, Message b) => compareSnowflakeIds(b.id, a.id));
    final Map<String, Message> uniqueMessages = <String, Message>{
      for (final Message message in messages) message.id: message,
    };
    final List<Message> mergedMessages = uniqueMessages.values.toList()
      ..sort((Message a, Message b) => compareSnowflakeIds(b.id, a.id));
    await _database.transaction(() async {
      for (final SavedMessageEntryResponse entry in entries.reversed) {
        await _database.savedMessageDao.addSavedMessage(entry.messageId);
      }
      if (toUpsert.isNotEmpty) {
        await _database.messageDao.upsertMessages(toUpsert);
      }
    });
    return SavedMessagesFetchPage(
      messages: mergedMessages,
      missing: missing,
      hasMore: entries.length == kSavedMessagesPageSize,
      cursor: entries.isEmpty ? null : entries.last.messageId,
    );
  }

  Future<List<Message>> _localMeshMessages() async {
    final List<String> ids = await _database.savedMessageDao.savedMessageIds();
    if (ids.isEmpty) {
      return const <Message>[];
    }
    final List<db.Message> rows = await _database.messageDao.getMessagesByIds(
      ids,
    );
    return <Message>[
      for (final db.Message row in rows)
        if (row.deliveryState == MessageDeliveryState.mesh.index)
          Message.fromRow(row),
    ];
  }

  Future<Message?> localMeshMessage(String messageId) async {
    final List<db.Message> rows = await _database.messageDao.getMessagesByIds(
      <String>[messageId],
    );
    for (final db.Message row in rows) {
      if (row.deliveryState == MessageDeliveryState.mesh.index) {
        return Message.fromRow(row);
      }
    }
    return null;
  }

  Future<void> saveLocalMeshMessage(String messageId) =>
      _database.savedMessageDao.addSavedMessage(messageId);

  Future<void> unsaveLocalMeshMessage(String messageId) =>
      _database.savedMessageDao.removeSavedMessage(messageId);

  Future<BookmarkItem> saveFavoriteMessage({
    required String channelId,
    required String messageId,
  }) async {
    final AnyFavoriteItemResponse response = await _client.favorites
        .favoriteItem(
          body: FavoriteItemRequest.patch(<String, Object?>{
            'source': <String, Object?>{
              'type': 'message',
              'channel_id': channelId,
              'message_id': messageId,
            },
          }),
        );
    await _database.savedMessageDao.addSavedMessage(messageId);
    return bookmarkFromJson(response.toJson());
  }

  Future<void> saveMessage({
    required String channelId,
    required String messageId,
  }) async {
    await _client.users.saveMessage(
      body: SaveMessageRequest(channelId: channelId, messageId: messageId),
    );
    await _database.savedMessageDao.addSavedMessage(messageId);
  }

  Future<void> unsaveMessage(String messageId) async {
    await _database.savedMessageDao.removeSavedMessage(messageId);
    try {
      await _client.users.unsaveMessage(messageId: messageId);
    } on Object {
      await _database.savedMessageDao.addSavedMessage(messageId);
      rethrow;
    }
  }
}
