import 'dart:async';
import 'dart:developer';

import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot_dto.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseRoomRepository extends GetxService {
  SupabaseRoomRepository({SupabaseClient? client}) : _injectedClient = client;

  final SupabaseClient? _injectedClient;
  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  Future<T> _run<T>(String operation, Future<T> Function() action) async {
    try {
      return await action();
    } catch (e, stackTrace) {
      log(
        'SupabaseRoomRepository.$operation failed: $e',
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<RoomLobbySnapshot> createRoom({required String displayName}) {
    return _run('createRoom', () async {
      final response = await _client.rpc(
        'create_table',
        params: {
          'p_display_name': displayName.trim(),
          'p_table_name': 'Card Table',
          'p_max_players': 4,
          'p_visibility': 'private',
        },
      );
      return _snapshot(response);
    });
  }

  Future<RoomLobbySnapshot> createTable({
    required String displayName,
    required String tableName,
    required int maxPlayers,
    required String visibility,
  }) {
    return _run('createTable', () async {
      final response = await _client.rpc(
        'create_table',
        params: {
          'p_display_name': displayName.trim(),
          'p_table_name': tableName.trim(),
          'p_max_players': maxPlayers,
          'p_visibility': visibility,
        },
      );
      log('create table resp $response');
      return _snapshot(response);
    });
  }

  Future<RoomLobbySnapshot> joinRoom({
    required String joinCode,
    required String displayName,
  }) {
    return _run('joinRoom', () async {
      final response = await _client.rpc(
        'join_game_room',
        params: {
          'p_join_code': joinCode.replaceAll(RegExp(r'\s+'), '').toUpperCase(),
          'p_display_name': displayName.trim(),
        },
      );
      return _snapshot(response);
    });
  }

  Future<RoomLobbySnapshot> joinMatchmaking({
    required String displayName,
    required int maxPlayers,
  }) {
    return _run('joinMatchmaking', () async {
      final response = await _client.rpc(
        'join_matchmaking',
        params: {
          'p_display_name': displayName.trim(),
          'p_max_players': maxPlayers,
        },
      );
      return _snapshot(response);
    });
  }

  Future<List<PublicTableSummary>> getPublicTables({int limit = 30}) {
    return _run('getPublicTables', () async {
      final response = await _client.rpc(
        'list_public_tables',
        params: {'p_limit': limit},
      );
      return _list(response)
          .map(
            (row) => PublicTableSummary(
              roomId: '${row['room_id'] ?? ''}',
              tableName: '${row['table_name'] ?? 'Public Table'}',
              maxPlayers: _int(row['max_players']),
              playerCount: _int(row['player_count']),
              createdAt: DateTime.tryParse('${row['created_at'] ?? ''}'),
            ),
          )
          .toList(growable: false);
    });
  }

  Future<RoomLobbySnapshot> joinPublicTable({
    required String roomId,
    required String displayName,
  }) {
    return _run('joinPublicTable', () async {
      final response = await _client.rpc(
        'join_public_table',
        params: {'p_room_id': roomId, 'p_display_name': displayName.trim()},
      );
      return _snapshot(response);
    });
  }

  Future<PrivateTableInvite> getPrivateInvite({required String roomId}) {
    return _run('getPrivateInvite', () async {
      final row = _map(
        await _client.rpc('get_private_invite', params: {'p_room_id': roomId}),
      );
      return PrivateTableInvite(
        roomId: '${row['room_id'] ?? roomId}',
        joinCode: '${row['join_code'] ?? ''}',
        inviteToken: '${row['invite_token'] ?? ''}',
      );
    });
  }

  Future<RoomLobbySnapshot> joinPrivateInvite({
    required String inviteToken,
    required String displayName,
  }) {
    return _run('joinPrivateInvite', () async {
      final response = await _client.rpc(
        'join_private_invite',
        params: {
          'p_invite_token': inviteToken,
          'p_display_name': displayName.trim(),
        },
      );
      return _snapshot(response);
    });
  }

  Future<List<RejoinableSession>> discoverRejoinableSessions() {
    return _run('discoverRejoinableSessions', () async {
      final response = await _client.rpc('discover_rejoinable_sessions');
      return _list(response)
          .map(
            (row) => RejoinableSession(
              roomId: '${row['room_id'] ?? ''}',
              tableName: '${row['table_name'] ?? 'Card Table'}',
              status: '${row['status'] ?? 'waiting'}',
              revision: _int(row['revision']),
              seatIndex: _int(row['seat_index']),
              isHost: row['is_host'] == true,
              updatedAt: DateTime.tryParse('${row['updated_at'] ?? ''}'),
            ),
          )
          .toList(growable: false);
    });
  }

  Future<RoomLobbySnapshot> fetchLobby({required String roomId}) {
    return _run('fetchLobby', () async {
      return _snapshot(
        await _client.rpc(
          'get_room_lobby_snapshot',
          params: {'p_room_id': roomId},
        ),
      );
    });
  }

  Stream<int> watchLobbyRevision({required String roomId}) {
    return _watchRevisionStream(
      operation: 'watchLobbyRevision',
      streamFactory: () =>
          _client.from('rooms').stream(primaryKey: ['id']).eq('id', roomId),
    );
  }

  /// Watches the global public-tables feed revision for immediate lobby list updates.
  Stream<int> watchPublicTablesRevision() {
    return _watchRevisionStream(
      operation: 'watchPublicTablesRevision',
      streamFactory: () => _client
          .from('public_tables_feed')
          .stream(primaryKey: ['id'])
          .eq('id', 1),
    );
  }

  Stream<int> _watchRevisionStream({
    required String operation,
    required Stream<List<Map<String, dynamic>>> Function() streamFactory,
  }) {
    try {
      return streamFactory()
          .map((rows) {
            try {
              log('STREAM EVENT ($operation): $rows');
              return rows.isEmpty ? 0 : _int(rows.first['revision']);
            } catch (e, stackTrace) {
              log(
                'SupabaseRoomRepository.$operation map failed: $e',
                stackTrace: stackTrace,
              );
              return 0;
            }
          })
          .handleError((Object e, StackTrace stackTrace) {
            log(
              'SupabaseRoomRepository.$operation stream error: $e',
              stackTrace: stackTrace,
            );
          });
    } catch (e, stackTrace) {
      log(
        'SupabaseRoomRepository.$operation failed: $e',
        stackTrace: stackTrace,
      );
      return const Stream<int>.empty();
    }
  }

  Future<String> startGame({
    required String roomId,
    required int expectedRevision,
  }) {
    return _run('startGame', () async {
      final response = await _client.rpc(
        'start_game',
        params: {'p_room_id': roomId, 'p_expected_revision': expectedRevision},
      );
      return _map(response)['room_id']?.toString() ?? roomId;
    });
  }

  Future<void> leaveLobby({
    required String roomId,
    required int expectedRevision,
  }) {
    return _run('leaveLobby', () async {
      await _client.rpc(
        'leave_game',
        params: {'p_room_id': roomId, 'p_expected_revision': expectedRevision},
      );
    });
  }

  /// Refreshes lobby presence so active waiting rooms are not marked stale.
  Future<void> heartbeatPresence({required String roomId}) async {
    try {
      await _client.rpc(
        'heartbeat_game_presence',
        params: {'p_room_id': roomId},
      );
    } catch (e, stackTrace) {
      log(
        'SupabaseRoomRepository.heartbeatPresence failed: $e',
        stackTrace: stackTrace,
      );
    }
  }

  static RoomLobbySnapshot _snapshot(dynamic value) =>
      RoomLobbySnapshotDto(_map(value)).toDomain();
  static int _int(dynamic value) =>
      value is int ? value : int.tryParse('$value') ?? 0;
  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List && value.isNotEmpty && value.first is Map) {
      return Map<String, dynamic>.from(value.first as Map);
    }
    return const {};
  }

  static List<Map<String, dynamic>> _list(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList(growable: false);
  }

  Future<RoomLobbySnapshot> toggleReady({
    required String roomId,
    required bool isReady,
  }) {
    return _run('toggleReady', () async {
      final response = await _client.rpc(
        'toggle_ready',
        params: {'p_room_id': roomId, 'p_is_ready': isReady},
      );
      return _snapshot(response);
    });
  }
}
