import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/mesh/chat/mesh_chat_attachment_store.dart';
import 'package:fluxer_app/core/mesh/expression/mesh_expression_store.dart';
import 'package:fluxer_app/core/mesh/storage/mesh_storage_metadata.dart';

enum MeshStorageEntryKind { emoji, sticker, attachment }

class MeshStorageItem {
  const MeshStorageItem({
    required this.content,
    required this.kind,
    required this.label,
    this.guildId,
    this.channelId,
  });

  final MeshStoredContent content;
  final MeshStorageEntryKind kind;
  final String label;
  final String? guildId;
  final String? channelId;

  String get contentKey => content.contentKey;
  int get sizeBytes => content.sizeBytes;
  bool get seeding => content.seeding;
  bool get complete => content.complete;
  bool get isExpression => content.isExpression;
}

class MeshStorageSnapshot {
  const MeshStorageSnapshot({
    required this.scope,
    required this.items,
    required this.totalBytes,
    required this.seedingBytes,
    required this.seedingCount,
  });

  final MeshStorageScope scope;
  final List<MeshStorageItem> items;
  final int totalBytes;
  final int seedingBytes;
  final int seedingCount;
}

String? _nonEmpty(String? value) {
  final String trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

Future<MeshStorageSnapshot> loadMeshStorageSnapshot({
  required String userId,
  required FluxerDatabase database,
  required MeshStorageScope scope,
}) async {
  if (userId.trim().isEmpty) {
    return MeshStorageSnapshot(
      scope: scope,
      items: const <MeshStorageItem>[],
      totalBytes: 0,
      seedingBytes: 0,
      seedingCount: 0,
    );
  }
  final MeshExpressionStore expressionStore = MeshExpressionStore(userId);
  final MeshChatAttachmentStore chatStore = MeshChatAttachmentStore(userId);
  final List<List<MeshStoredContent>> scanned =
      await Future.wait(<Future<List<MeshStoredContent>>>[
        expressionStore.scanStoredEntries(),
        chatStore.scanStoredEntries(),
      ]);
  final List<MeshStoredContent> expressions = scanned[0];
  final List<MeshStoredContent> attachments = scanned[1];

  final Map<String, String> channelGuildIds = <String, String>{};
  for (final Channel channel in await database.channelDao.getAllChannels(
    includeThreads: true,
  )) {
    if (channel.guildId.isNotEmpty) {
      channelGuildIds[channel.id] = channel.guildId;
    }
  }
  final Map<String, String> emojiGuildIds = <String, String>{};
  final Map<String, String> emojiNames = <String, String>{};
  for (final GuildEmoji emoji in await database.guildEmojiDao.getAll()) {
    emojiGuildIds[emoji.id] = emoji.guildId;
    emojiNames[emoji.id] = emoji.name;
  }
  final Map<String, String> stickerGuildIds = <String, String>{};
  final Map<String, String> stickerNames = <String, String>{};
  for (final GuildSticker sticker in await database.guildStickerDao.getAll()) {
    stickerGuildIds[sticker.id] = sticker.guildId;
    stickerNames[sticker.id] = sticker.name;
  }

  final List<MeshStorageItem> items = <MeshStorageItem>[];
  if (scope.kind == MeshStorageScopeKind.guild) {
    for (final MeshStoredContent content in expressions) {
      final String? expressionId = _nonEmpty(content.expressionId);
      final bool isSticker = content.expressionKind == 'sticker';
      final String? guildId =
          _nonEmpty(content.guildId) ??
          (expressionId == null
              ? null
              : (isSticker
                    ? stickerGuildIds[expressionId]
                    : emojiGuildIds[expressionId]));
      if (guildId != scope.id) {
        continue;
      }
      final String? dbName = expressionId == null
          ? null
          : (isSticker ? stickerNames[expressionId] : emojiNames[expressionId]);
      final String? label = _nonEmpty(content.label);
      items.add(
        MeshStorageItem(
          content: content,
          kind: isSticker
              ? MeshStorageEntryKind.sticker
              : MeshStorageEntryKind.emoji,
          label:
              dbName ??
              label ??
              expressionId ??
              content.contentKey.substring(0, 8),
          guildId: guildId,
        ),
      );
    }
  }
  for (final MeshStoredContent content in attachments) {
    final String? channelId = _nonEmpty(content.channelId);
    final String? guildId =
        _nonEmpty(content.guildId) ??
        (channelId == null ? null : channelGuildIds[channelId]);
    final bool matches = switch (scope.kind) {
      MeshStorageScopeKind.guild => guildId == scope.id,
      MeshStorageScopeKind.dm =>
        channelId == scope.id && (guildId == null || guildId.isEmpty),
      MeshStorageScopeKind.unknown => guildId == null && channelId == null,
    };
    if (!matches) {
      continue;
    }
    items.add(
      MeshStorageItem(
        content: content,
        kind: MeshStorageEntryKind.attachment,
        label: _nonEmpty(content.label) ?? content.contentKey.substring(0, 8),
        guildId: guildId,
        channelId: channelId,
      ),
    );
  }
  items.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
  int totalBytes = 0;
  int seedingBytes = 0;
  int seedingCount = 0;
  for (final MeshStorageItem item in items) {
    totalBytes += item.sizeBytes;
    if (item.seeding) {
      seedingBytes += item.sizeBytes;
      seedingCount++;
    }
  }
  return MeshStorageSnapshot(
    scope: scope,
    items: items,
    totalBytes: totalBytes,
    seedingBytes: seedingBytes,
    seedingCount: seedingCount,
  );
}
