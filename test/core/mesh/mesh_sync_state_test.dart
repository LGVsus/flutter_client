import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/mesh/mesh_sync_state.dart';

void main() {
  group('MeshSyncRegistryState', () {
    test('round trips spaces and missing messages', () {
      final MeshSyncScope scope = const MeshSyncScope.guild('guild-1');
      final DateTime updatedAt = DateTime.utc(2026, 1, 2, 3, 4);
      final DateTime missingTime = DateTime.utc(2026, 1, 2, 3, 5);
      final MeshSyncRegistryState state = MeshSyncRegistryState(
        spaces: <String, MeshSpaceSyncState>{
          scope.key: MeshSpaceSyncState(
            scope: scope,
            status: MeshSyncStatus.waitingForSeeders,
            reason: MeshSyncReason.join,
            channelId: 'channel-1',
            progress: 0.35,
            updatedAt: updatedAt,
          ),
        },
        missingByChannel: <String, List<MeshMissingMessage>>{
          'channel-1': <MeshMissingMessage>[
            MeshMissingMessage(
              id: 'gap-1',
              channelId: 'channel-1',
              timestamp: missingTime,
              authorId: 'user-1',
              authorName: 'Alice',
            ),
          ],
        },
      );

      final MeshSyncRegistryState restored = MeshSyncRegistryState.fromJson(
        state.toJson(),
      );

      final MeshSpaceSyncState? space = restored.stateForScope(scope);
      expect(space, isNotNull);
      expect(space?.status, MeshSyncStatus.waitingForSeeders);
      expect(space?.reason, MeshSyncReason.join);
      expect(space?.channelId, 'channel-1');
      expect(space?.progress, 0.35);
      expect(space?.updatedAt, updatedAt);
      final List<MeshMissingMessage> missing = restored.missingForChannel(
        'channel-1',
      );
      expect(missing, hasLength(1));
      expect(missing.single.id, 'gap-1');
      expect(missing.single.authorName, 'Alice');
      expect(missing.single.timestamp, missingTime);
    });

    test('ignores malformed entries', () {
      final MeshSyncRegistryState state = MeshSyncRegistryState.fromJson(
        <String, Object?>{
          'spaces': <String, Object?>{
            'guild:bad': <String, Object?>{'scope_kind': 'bad'},
          },
          'missing': <String, Object?>{
            'channel-1': <Object?>[
              <String, Object?>{
                'id': 'gap-1',
                'channel_id': 'channel-1',
                'timestamp': 'not-a-date',
              },
            ],
          },
        },
      );

      expect(state.spaces, isEmpty);
      expect(state.missingByChannel, isEmpty);
    });

    test('rejects mismatched space keys and sorts missing messages', () {
      final MeshSyncRegistryState state = MeshSyncRegistryState.fromJson(
        <String, Object?>{
          'spaces': <String, Object?>{
            'guild:one': <String, Object?>{
              'scope_kind': 'guild',
              'scope_id': 'two',
            },
          },
          'missing': <String, Object?>{
            'channel-1': <Object?>[
              <String, Object?>{
                'id': 'b',
                'channel_id': 'channel-1',
                'timestamp': '2026-01-01T12:00:00Z',
              },
              <String, Object?>{
                'id': 'a',
                'channel_id': 'channel-1',
                'timestamp': '2026-01-01T11:00:00Z',
              },
            ],
          },
        },
      );

      expect(state.spaces, isEmpty);
      expect(
        state
            .missingForChannel('channel-1')
            .map((MeshMissingMessage message) => message.id),
        <String>['a', 'b'],
      );
    });
  });
}
