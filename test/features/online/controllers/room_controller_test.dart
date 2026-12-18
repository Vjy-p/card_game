import 'dart:async';

import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot_dto.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeRoomRepository extends Fake implements SupabaseRoomRepository {
  final revisionController = StreamController<int>.broadcast();
  final publicTablesRevisionController = StreamController<int>.broadcast();
  int leaveCallCount = 0;
  int startCallCount = 0;
  int fetchCount = 0;
  int getPublicTablesCount = 0;
  int heartbeatCallCount = 0;
  final List<String> heartbeatRoomIds = <String>[];
  List<PublicTableSummary> publicTablesToReturn = const [
    PublicTableSummary(
      roomId: 'room_1',
      tableName: 'Open Sapphire',
      playerCount: 2,
      maxPlayers: 4,
      createdAt: null,
    ),
  ];
  bool returnPlayingOnFetch = false;

  static const hostPlayer = RoomLobbyPlayer(
    playerId: 'p1',
    displayName: 'Host',
    seatIndex: 0,
    isHost: true,
    isConnected: true,
    isReady: true,
  );

  static const guestPlayer = RoomLobbyPlayer(
    playerId: 'p2',
    displayName: 'Guest',
    seatIndex: 1,
    isHost: false,
    isConnected: true,
    isReady: true,
  );

  RoomLobbySnapshot waitingSnapshot({bool asHost = true}) => RoomLobbySnapshot(
    roomId: 'room_1',
    roomName: 'Sapphire Table',
    joinCode: 'SAP123',
    status: 'waiting',
    revision: 1,
    players: const [hostPlayer, guestPlayer],
    localPlayerId: asHost ? 'p1' : 'p2',
    hostPlayer: hostPlayer,
    maxPlayers: 4,
  );

  @override
  Future<RoomLobbySnapshot> createTable({
    required String displayName,
    required String tableName,
    required int maxPlayers,
    required String visibility,
  }) async {
    return waitingSnapshot(asHost: true);
  }

  @override
  Future<RoomLobbySnapshot> joinRoom({
    required String joinCode,
    required String displayName,
  }) async {
    return waitingSnapshot(asHost: false);
  }

  @override
  Future<List<PublicTableSummary>> getPublicTables({int limit = 20}) async {
    getPublicTablesCount++;
    return publicTablesToReturn;
  }

  @override
  Future<List<RejoinableSession>> discoverRejoinableSessions() async => const [
    RejoinableSession(
      roomId: 'room_1',
      tableName: 'Sapphire Table',
      status: 'waiting',
      revision: 1,
      seatIndex: 0,
      isHost: true,
      updatedAt: null,
    ),
  ];

  @override
  Future<RoomLobbySnapshot> fetchLobby({required String roomId}) async {
    fetchCount++;
    if (returnPlayingOnFetch) {
      return const RoomLobbySnapshot(
        roomId: 'room_1',
        roomName: 'Sapphire Table',
        joinCode: 'SAP123',
        status: 'playing',
        revision: 3,
        players: [hostPlayer, guestPlayer],
        localPlayerId: 'p1',
        hostPlayer: hostPlayer,
        maxPlayers: 4,
      );
    }
    return waitingSnapshot(asHost: true);
  }

  @override
  Future<String> startGame({
    required String roomId,
    required int expectedRevision,
  }) async {
    startCallCount++;
    return roomId;
  }

  @override
  Future<void> leaveLobby({
    required String roomId,
    required int expectedRevision,
  }) async {
    leaveCallCount++;
  }

  @override
  Future<RoomLobbySnapshot> toggleReady({
    required String roomId,
    required bool isReady,
  }) async {
    return waitingSnapshot(asHost: false);
  }

  @override
  Future<void> heartbeatPresence({required String roomId}) async {
    heartbeatCallCount++;
    heartbeatRoomIds.add(roomId);
  }

  @override
  Stream<int> watchLobbyRevision({required String roomId}) =>
      revisionController.stream;

  @override
  Stream<int> watchPublicTablesRevision() =>
      publicTablesRevisionController.stream;

  void dispose() {
    revisionController.close();
    publicTablesRevisionController.close();
  }
}

void main() {
  late _FakeRoomRepository repo;

  setUp(() {
    Get.testMode = true;
    repo = _FakeRoomRepository();
  });

  tearDown(() {
    repo.dispose();
    Get.reset();
  });

  test('createTable sets host snapshot and joinRoom sets guest snapshot', () async {
    final controller = Get.put(RoomController(repo));

    await controller.createTable(
      displayName: 'Host',
      tableName: 'Sapphire Table',
      maxPlayers: 4,
      visibility: 'private',
    );
    expect(controller.room?.roomId, 'room_1');
    expect(controller.isHost, isTrue);
    expect(controller.canStart, isTrue);
    expect(controller.allPlayersReady, isTrue);

    await controller.joinRoom(joinCode: 'SAP123', displayName: 'Guest');
    expect(controller.isHost, isFalse);
    expect(controller.playerCount, 2);
  });

  test('getPublicRooms populates publicTables without auto-creating', () async {
    final controller = Get.put(RoomController(repo));
    await controller.getPublicRooms();

    expect(controller.publicTables.length, 1);
    expect(controller.publicTables.first.tableName, 'Open Sapphire');
  });

  test('discoverSessions and resumeRoom restore session state', () async {
    final controller = Get.put(RoomController(repo));
    await controller.discoverSessions();
    expect(controller.rejoinableSessions.length, 1);

    final ok = await controller.resumeRoom('room_1');
    expect(ok, isTrue);
    expect(controller.room?.joinCode, 'SAP123');
  });

  test('startGame and leaveLobby update and clean up room state', () async {
    final controller = Get.put(RoomController(repo));
    await controller.createTable(
      displayName: 'Host',
      tableName: 'Sapphire Table',
      maxPlayers: 4,
      visibility: 'private',
    );

    await controller.startGame();
    expect(repo.startCallCount, 1);
    expect(controller.startedRoomId.value, 'room_1');

    await controller.leaveLobby();
    expect(repo.leaveCallCount, 1);
    expect(controller.snapshot.value, isNull);
    expect(controller.startedRoomId.value, isNull);
  });

  test('resumeRoom on playing game does not re-subscribe to lobby revisions', () async {
    repo.returnPlayingOnFetch = true;
    final controller = Get.put(RoomController(repo));

    final ok = await controller.resumeRoom('room_1');
    expect(ok, isTrue);
    expect(repo.fetchCount, 1);

    repo.revisionController.add(4);
    await Future<void>.delayed(Duration.zero);
    expect(repo.fetchCount, 1);
  });

  test('RoomLobbySnapshotDto resolves hostPlayer from host_player map', () {
    const dto = RoomLobbySnapshotDto({
      'room_id': 'room_1',
      'room_name': 'Table',
      'join_code': 'ABC123',
      'status': 'waiting',
      'revision': 1,
      'max_players': 4,
      'local_player_id': 'p2',
      'host_player': {'player_id': 'p2'},
      'players': [
        {
          'player_id': 'p1',
          'display_name': 'Guest',
          'seat_index': 1,
          'is_host': false,
          'is_connected': true,
          'is_ready': true,
        },
        {
          'player_id': 'p2',
          'display_name': 'Real Host',
          'seat_index': 0,
          'is_host': true,
          'is_connected': true,
          'is_ready': true,
        },
      ],
    });
    final snap = dto.toDomain();
    expect(snap.hostPlayer.playerId, 'p2');
    expect(snap.isLocalHost, isTrue);
  });

  test('lobby heartbeat runs while waiting and stops on start or leave', () async {
    final controller = Get.put(
      RoomController(
        repo,
        enableHeartbeatInTest: true,
        heartbeatInterval: const Duration(milliseconds: 25),
      ),
    );

    await controller.createTable(
      displayName: 'Host',
      tableName: 'Sapphire Table',
      maxPlayers: 4,
      visibility: 'private',
    );

    expect(repo.heartbeatCallCount, 1);
    expect(repo.heartbeatRoomIds, ['room_1']);

    await Future<void>.delayed(const Duration(milliseconds: 70));
    expect(repo.heartbeatCallCount, greaterThanOrEqualTo(2));

    await controller.leaveLobby();
    final countAfterLeave = repo.heartbeatCallCount;

    await Future<void>.delayed(const Duration(milliseconds: 70));
    expect(repo.heartbeatCallCount, countAfterLeave);

    await controller.createTable(
      displayName: 'Host',
      tableName: 'Sapphire Table',
      maxPlayers: 4,
      visibility: 'private',
    );
    final countBeforeStart = repo.heartbeatCallCount;
    await controller.startGame();
    await Future<void>.delayed(const Duration(milliseconds: 70));
    expect(repo.heartbeatCallCount, countBeforeStart);
  });

  test('watchPublicRooms refreshes publicTables immediately on feed updates', () async {
    repo.publicTablesToReturn = const [];
    final controller = Get.put(
      RoomController(repo, enablePublicTablesWatchInTest: true),
    );

    await controller.getPublicRooms();
    expect(controller.publicTables, isEmpty);

    controller.watchPublicRooms();
    repo.publicTablesRevisionController.add(1);
    await Future<void>.delayed(Duration.zero);

    repo.publicTablesToReturn = const [
      PublicTableSummary(
        roomId: 'room_2',
        tableName: 'Live Table',
        playerCount: 1,
        maxPlayers: 4,
        createdAt: null,
      ),
    ];
    repo.publicTablesRevisionController.add(2);
    await Future<void>.delayed(Duration.zero);

    expect(controller.publicTables.length, 1);
    expect(controller.publicTables.first.tableName, 'Live Table');

    final countBeforeStop = repo.getPublicTablesCount;
    controller.stopWatchingPublicRooms();
    repo.publicTablesRevisionController.add(3);
    await Future<void>.delayed(Duration.zero);
    expect(repo.getPublicTablesCount, countBeforeStop);
  });
}
