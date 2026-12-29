import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_api_features.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/push/notification/reply.dart';
import 'package:fluxer_app/features/auth/data/token_storage.dart';
import 'package:fluxer_dart/export.dart' show MentionReplyPreferences;

import '../../helpers/open_test_database.dart';

void main() {
  group('pushNotificationCanReply', () {
    test('message payloads can reply', () {
      expect(
        pushNotificationCanReply(<String, String>{
          'channel_id': 'c',
          'message_id': 'm',
          'target_user_id': 'user-b',
        }),
        isTrue,
      );
    });

    test('clears and incomplete payloads cannot reply', () {
      expect(
        pushNotificationCanReply(<String, String>{
          'type': 'notification_clear',
          'channel_id': 'c',
          'message_id': 'm',
        }),
        isFalse,
      );
      expect(
        pushNotificationCanReply(<String, String>{'channel_id': 'c'}),
        isFalse,
      );
    });
  });

  group('androidNotificationReplyTarget', () {
    test('message replies identify the account without a token', () {
      final AndroidNotificationReplyTarget? target =
          androidNotificationReplyTarget(<String, String>{
            'channel_id': 'c',
            'message_id': 'm',
            'target_user_id': 'user-b',
          });
      expect(target?.channelId, 'c');
      expect(target?.messageId, 'm');
      expect(target?.userId, 'user-b');
    });

    test('clears and missing accounts are not reply targets', () {
      expect(
        androidNotificationReplyTarget(<String, String>{
          'action': 'clear_channel',
          'channel_id': 'c',
          'message_id': 'm',
          'target_user_id': 'user-b',
        }),
        isNull,
      );
      expect(
        androidNotificationReplyTarget(<String, String>{
          'channel_id': 'c',
          'message_id': 'm',
        }),
        isNull,
      );
    });
  });

  group('sendPushNotificationReply', () {
    const PushReplyAccount accountB = PushReplyAccount(
      token: 'token-b',
      apiBaseUrl: 'https://example.test/v1',
    );

    test('posts as the notification account', () async {
      String? lookedUpUser;
      PushReplySend? sent;
      final PushReplyResult result = await sendPushNotificationReply(
        payload: <String, String>{
          'channel_id': 'c',
          'message_id': 'm',
          'target_user_id': 'user-b',
        },
        text: ' hello ',
        lookupAccount: (String userId) async {
          lookedUpUser = userId;
          return accountB;
        },
        post: (PushReplySend send) async {
          sent = send;
        },
        resolveReplyMention: (Map<String, String> payload) async => true,
      );
      expect(result, PushReplyResult.sent);
      expect(lookedUpUser, 'user-b');
      expect(sent?.token, 'token-b');
      expect(sent?.apiBaseUrl, 'https://example.test/v1');
      expect(sent?.channelId, 'c');
      expect(sent?.body['content'], 'hello');
      expect(sent?.body['message_reference'], <String, dynamic>{
        'message_id': 'm',
      });
      expect(sent?.body['allowed_mentions'], <String, dynamic>{
        'replied_user': true,
      });
    });

    test('sends the resolved mention choice', () async {
      PushReplySend? sent;
      Map<String, String>? resolvedFor;
      await sendPushNotificationReply(
        payload: <String, String>{
          'channel_id': 'c',
          'message_id': 'm',
          'target_user_id': 'user-b',
          'guild_id': 'g',
          'author_id': 'author',
        },
        text: 'hi',
        lookupAccount: (String userId) async => accountB,
        post: (PushReplySend send) async {
          sent = send;
        },
        resolveReplyMention: (Map<String, String> payload) async {
          resolvedFor = payload;
          return false;
        },
      );
      expect(resolvedFor?['author_id'], 'author');
      expect(sent?.body['allowed_mentions'], <String, dynamic>{
        'replied_user': false,
      });
    });

    test('does not send when the text or ids are missing', () async {
      var lookups = 0;
      Future<PushReplyAccount?> lookup(String userId) async {
        lookups++;
        return accountB;
      }

      expect(
        await sendPushNotificationReply(
          payload: <String, String>{
            'channel_id': 'c',
            'message_id': 'm',
            'target_user_id': 'user-b',
          },
          text: '   ',
          lookupAccount: lookup,
        ),
        PushReplyResult.skipped,
      );
      expect(
        await sendPushNotificationReply(
          payload: <String, String>{
            'type': 'notification_clear',
            'channel_id': 'c',
            'message_id': 'm',
            'target_user_id': 'user-b',
          },
          text: 'hi',
          lookupAccount: lookup,
        ),
        PushReplyResult.skipped,
      );
      expect(
        await sendPushNotificationReply(
          payload: <String, String>{'channel_id': 'c', 'message_id': 'm'},
          text: 'hi',
          lookupAccount: lookup,
        ),
        PushReplyResult.skipped,
      );
      expect(lookups, 0);
    });

    test('fails when the account lookup or the request throws', () async {
      const Map<String, String> payload = <String, String>{
        'channel_id': 'c',
        'message_id': 'm',
        'target_user_id': 'user-b',
      };
      expect(
        await sendPushNotificationReply(
          payload: payload,
          text: 'hi',
          lookupAccount: (String userId) async => throw StateError('locked'),
        ),
        PushReplyResult.failed,
      );
      expect(
        await sendPushNotificationReply(
          payload: payload,
          text: 'hi',
          lookupAccount: (String userId) async => accountB,
          post: (PushReplySend send) async => throw StateError('offline'),
          resolveReplyMention: (Map<String, String> payload) async => true,
        ),
        PushReplyResult.failed,
      );
    });

    test('fails when that account has no token', () async {
      var posted = false;
      final PushReplyResult result = await sendPushNotificationReply(
        payload: <String, String>{
          'channel_id': 'c',
          'message_id': 'm',
          'target_user_id': 'user-b',
        },
        text: 'hi',
        lookupAccount: (String userId) async => null,
        post: (PushReplySend send) async {
          posted = true;
        },
      );
      expect(result, PushReplyResult.failed);
      expect(posted, isFalse);
    });
  });

  group('resolvePushReplyMention', () {
    const Map<String, String> guildPayload = <String, String>{
      'channel_id': 'c',
      'message_id': 'm',
      'target_user_id': 'user-b',
      'guild_id': 'g',
      'author_id': 'author',
    };

    Future<int> Function(String, String) preferring(
      MentionReplyPreferences preference, {
      List<String>? calls,
    }) {
      return (String authorId, String guildId) async {
        calls?.add('$authorId@$guildId');
        return preference.json!;
      };
    }

    test('does not mention authors who prefer no mention', () async {
      final List<String> calls = <String>[];
      expect(
        await resolvePushReplyMention(
          guildPayload,
          lookupPreference: preferring(
            MentionReplyPreferences.preferNoMention,
            calls: calls,
          ),
        ),
        isFalse,
      );
      expect(calls, <String>['author@g']);
    });

    test('mentions authors who prefer or do not mind a mention', () async {
      expect(
        await resolvePushReplyMention(
          guildPayload,
          lookupPreference: preferring(MentionReplyPreferences.preferMention),
        ),
        isTrue,
      );
      expect(
        await resolvePushReplyMention(
          guildPayload,
          lookupPreference: preferring(MentionReplyPreferences.noPreference),
        ),
        isTrue,
      );
      expect(
        await resolvePushReplyMention(
          guildPayload,
          lookupPreference: preferring(
            MentionReplyPreferences.preferMentionNoWarning,
          ),
        ),
        isTrue,
      );
    });

    test('does not mention authors who quietly prefer no mention', () async {
      expect(
        await resolvePushReplyMention(
          guildPayload,
          lookupPreference: preferring(
            MentionReplyPreferences.preferNoMentionNoWarning,
          ),
        ),
        isFalse,
      );
    });

    test('falls back to mentioning when the lookup fails', () async {
      expect(
        await resolvePushReplyMention(
          guildPayload,
          lookupPreference: (String authorId, String guildId) =>
              Future<int>.error(StateError('no db')),
        ),
        isTrue,
      );
    });

    test('does not mention in DMs or on own messages', () async {
      final List<String> calls = <String>[];
      expect(
        await resolvePushReplyMention(
          <String, String>{...guildPayload}..remove('guild_id'),
          lookupPreference: preferring(
            MentionReplyPreferences.preferMention,
            calls: calls,
          ),
        ),
        isFalse,
      );
      expect(
        await resolvePushReplyMention(
          <String, String>{...guildPayload, 'author_id': 'user-b'},
          lookupPreference: preferring(
            MentionReplyPreferences.preferMention,
            calls: calls,
          ),
        ),
        isFalse,
      );
      expect(calls, isEmpty);
    });
  });

  group('lookupPushReplyAccount', () {
    test('reads token and api url from storage', () async {
      final MapAuthTokenStorage storage = MapAuthTokenStorage();
      await storage.saveToken(userId: 'user-b', token: 'token-b');
      await storage.saveApiBaseUrl(
        userId: 'user-b',
        apiBaseUrl: 'https://chat.example.com/api',
      );

      final PushReplyAccount? account = await lookupPushReplyAccount(
        'user-b',
        tokenStorage: storage,
      );

      expect(account?.token, 'token-b');
      expect(account?.apiBaseUrl, 'https://chat.example.com/api');
    });

    test('returns null when no api url is stored', () async {
      final MapAuthTokenStorage storage = MapAuthTokenStorage();
      await storage.saveToken(userId: 'user-b', token: 'token-b');

      expect(
        await lookupPushReplyAccount('user-b', tokenStorage: storage),
        isNull,
      );
    });

    test('returns null when that account has no token', () async {
      expect(
        await lookupPushReplyAccount(
          'user-b',
          tokenStorage: MapAuthTokenStorage(),
        ),
        isNull,
      );
    });
  });

  group('resolvePushReplyMeshContext', () {
    const String selfId = '100000000000000001';
    const String otherId = '100000000000000002';
    const String channelId = '200000000000000001';
    const String messageId = '200000000000000010';
    const String guildId = '300000000000000001';
    const String outgoingId = '900000000000000001';
    const Map<String, String> payload = <String, String>{
      'channel_id': channelId,
      'message_id': messageId,
      'target_user_id': selfId,
    };

    Future<void> seedUser(
      FluxerDatabase database, {
      String id = selfId,
      String username = 'me',
      String discriminator = '0042',
      String? globalName = 'Me',
      String? avatar = 'avatar-1',
      int? avatarColor = 16711680,
      bool bot = false,
      bool system = true,
    }) {
      return database.userDao.upsertUser(
        UsersCompanion.insert(
          id: id,
          username: username,
          discriminator: Value<String>(discriminator),
          globalName: Value<String?>(globalName),
          avatar: Value<String?>(avatar),
          avatarColor: Value<int?>(avatarColor),
          bot: Value<bool>(bot),
          system: Value<bool>(system),
        ),
      );
    }

    test('resolves a DM reply from local mesh state', () async {
      final FluxerDatabase database = openTestDatabase();
      await seedUser(database);
      await database.dmChannelDao.upsertDmChannels(<DmChannelsCompanion>[
        DmChannelsCompanion.insert(id: channelId, recipientId: otherId),
      ]);

      final PushReplyMeshContext? context = await resolvePushReplyMeshContext(
        payload,
        meshEnabled: true,
        relayUrlOverride: 'https://relay.example',
        databaseOverride: database,
        nextMessageId: () => outgoingId,
      );

      expect(context?.relayUrl, 'https://relay.example');
      expect(context?.spaceId, 'sp_channel_$channelId');
      expect(context?.outgoingMessageId, outgoingId);
      expect(context?.guildId, isNull);
      expect(context?.recipientUserIds, <String>[otherId]);
      expect(context?.toMap(), <String, Object?>{
        'relayUrl': 'https://relay.example',
        'spaceId': 'sp_channel_$channelId',
        'outgoingMessageId': outgoingId,
        'guildId': null,
        'recipientUserIds': <String>[otherId],
        'author': <String, Object?>{
          'id': selfId,
          'username': 'me',
          'discriminator': '0042',
          'globalName': 'Me',
          'avatar': 'avatar-1',
          'avatarColor': 16711680,
          'bot': false,
          'system': true,
        },
      });
    });

    test('resolves guild recipients and guild reference id', () async {
      final FluxerDatabase database = openTestDatabase();
      await seedUser(database);
      await database.channelDao.upsertChannel(
        ChannelsCompanion.insert(
          id: channelId,
          guildId: guildId,
          name: 'general',
        ),
      );
      await database.memberDao.upsertMembers(<MembersCompanion>[
        MembersCompanion.insert(userId: selfId, guildId: guildId),
        MembersCompanion.insert(userId: otherId, guildId: guildId),
      ]);

      final PushReplyMeshContext? context = await resolvePushReplyMeshContext(
        payload,
        meshEnabled: true,
        relayUrlOverride: 'https://relay.example',
        databaseOverride: database,
        nextMessageId: () => outgoingId,
      );

      expect(context?.guildId, guildId);
      expect(context?.recipientUserIds, <String>[otherId]);
    });

    test('keeps nullable author fields nullable', () async {
      final FluxerDatabase database = openTestDatabase();
      await seedUser(
        database,
        globalName: null,
        avatar: null,
        avatarColor: null,
        bot: true,
        system: false,
      );
      await database.dmChannelDao.upsertDmChannels(<DmChannelsCompanion>[
        DmChannelsCompanion.insert(id: channelId, recipientId: otherId),
      ]);

      final PushReplyMeshContext? context = await resolvePushReplyMeshContext(
        payload,
        meshEnabled: true,
        relayUrlOverride: 'https://relay.example',
        databaseOverride: database,
        nextMessageId: () => outgoingId,
      );

      expect(context?.authorGlobalName, isNull);
      expect(context?.authorAvatar, isNull);
      expect(context?.authorAvatarColor, isNull);
      expect(context?.authorBot, isTrue);
      expect(context?.authorSystem, isFalse);
    });

    test('returns null when mesh is disabled or state is missing', () async {
      final FluxerDatabase database = openTestDatabase();
      await seedUser(database);

      expect(
        await resolvePushReplyMeshContext(
          payload,
          meshEnabled: false,
          relayUrlOverride: 'https://relay.example',
          databaseOverride: database,
        ),
        isNull,
      );
      expect(
        await resolvePushReplyMeshContext(
          payload,
          meshEnabled: true,
          relayUrlOverride: 'https://relay.example',
          databaseOverride: database,
          nextMessageId: () => outgoingId,
        ),
        isNull,
      );
      expect(
        await resolvePushReplyMeshContext(
          <String, String>{...payload, 'target_user_id': otherId},
          meshEnabled: true,
          relayUrlOverride: 'https://relay.example',
          databaseOverride: database,
          nextMessageId: () => outgoingId,
        ),
        isNull,
      );
      expect(
        await resolvePushReplyMeshContext(
          <String, String>{...payload, 'channel_id': 'channel-1'},
          meshEnabled: true,
          relayUrlOverride: 'https://relay.example',
          databaseOverride: database,
          nextMessageId: () => outgoingId,
        ),
        isNull,
      );
    });
  });

  test('reply requests carry the client features header', () {
    final Map<String, String> headers = pushReplyHeaders('token');
    expect(headers[fluxerApiFeaturesHeaderName], contains('channel_threads'));
  });
}
