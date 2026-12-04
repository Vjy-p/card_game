import 'dart:async';
import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/features/online/room/controllers/base_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:get/get.dart';

class RoomController extends BaseController {
  RoomController(this._repository);

  final SupabaseRoomRepository _repository;

  // ----------------------------
  // Lobby
  // ----------------------------

  final snapshot = Rxn<RoomLobbySnapshot>();

  final startedRoomId = RxnString();

  // ----------------------------
  // Tables
  // ----------------------------

  RxList<PublicTableSummary> publicTables = <PublicTableSummary>[].obs;

  final rejoinableSessions = <RejoinableSession>[].obs;

  final privateInvite = Rxn<PrivateTableInvite>();

  StreamSubscription<int>? _revisionSubscription;
  String? _navigatedGameRoomId;
  bool _isFetchingRevision = false;
  bool _hasPendingRevision = false;

  RoomLobbySnapshot? get room => snapshot.value;

  bool get isHost => snapshot.value?.isLocalHost ?? false;

  bool get gameStarted => snapshot.value?.gameStarted ?? false;

  bool get canStart => snapshot.value?.canStart ?? false;

  String get hostName => snapshot.value?.hostPlayer.displayName ?? '';

  List<RoomLobbyPlayer> get players => snapshot.value?.players ?? [];
  String get roomName => room?.roomName ?? '';

  int get playerCount => players.length;

  int get maxPlayers => room?.maxPlayers ?? 4;

  @override
  void onInit() {
    super.onInit();
    log('RoomController init ${identityHashCode(this)}');
  }

  @override
  void onClose() {
    clearData();
    super.onClose();
  }

  //=========================================================
  // CREATE ROOM
  //=========================================================

  Future<void> createTable({
    required String displayName,
    required String tableName,
    required int maxPlayers,
    required String visibility,
  }) async {
    log('create table');

    await execute(() async {
      final result = await _repository.createTable(
        displayName: displayName,
        tableName: tableName,
        maxPlayers: maxPlayers,
        visibility: visibility,
      );

      snapshot.value = result;
      log('create table resp ${snapshot.value?.roomId}');

      _watch(result.roomId);
      final roomCode = snapshot.value?.joinCode ?? result.roomId;
      AppRoute.hostLobby.go(
        pathParams: {'roomCode': roomCode},
      );
    });
  }

  //=========================================================
  // JOIN ROOM
  //=========================================================

  Future<void> joinRoom({
    required String joinCode,
    required String displayName,
  }) async {
    await execute(() async {
      final result = await _repository.joinRoom(
        joinCode: joinCode,
        displayName: displayName,
      );

      snapshot.value = result;

      _watch(result.roomId);
      final roomCode = result.joinCode.isNotEmpty ? result.joinCode : joinCode;
      if (result.isLocalHost) {
        AppRoute.hostLobby.go(pathParams: {'roomCode': roomCode});
      } else {
        AppRoute.guestLobby.go(pathParams: {'roomCode': roomCode});
      }
    });
  }

  //=========================================================
  // MATCHMAKING
  //=========================================================

  Future<void> joinMatchmaking({
    required String displayName,
    int maxPlayers = 4,
  }) async {
    await execute(() async {
      final result = await _repository.joinMatchmaking(
        displayName: displayName,
        maxPlayers: maxPlayers,
      );

      snapshot.value = result;
      log('join matchmaking ${result.toJson()}');

      _watch(result.roomId);
      final roomCode = snapshot.value?.joinCode ?? result.roomId;
      if (snapshot.value?.isLocalHost == true) {
        AppRoute.hostLobby.go(
          pathParams: {'roomCode': roomCode},
        );
      } else {
        AppRoute.guestLobby.go(
          pathParams: {'roomCode': roomCode},
        );
      }
    });
  }

  //=========================================================
  // PUBLIC
  //=========================================================

  Future<void> getPublicRooms({
    bool createIfEmpty = false,
    bool showLoading = true,
  }) async {
    await execute(() async {
      final result = await _repository.getPublicTables();

      publicTables.value = List.from(result);
      if (publicTables.isEmpty && createIfEmpty) {
        await _createAndRefreshPublicTable();
      }
      log('get table resp ${publicTables.toJson()}');
    }, showLoading: showLoading);
  }

  Future<void> _createAndRefreshPublicTable({String? displayName}) async {
    final name = (displayName ?? CommonServices.getUserName()).trim();
    await _repository.createTable(
      displayName: name.isEmpty ? 'Player' : name,
      tableName: 'Open Table',
      maxPlayers: 4,
      visibility: 'public',
    );
    publicTables.value = List.from(await _repository.getPublicTables());
  }

  Future<RoomLobbySnapshot?> joinPublicTable({
    required String displayName,
    required String roomId,
  }) async {
    return await execute<RoomLobbySnapshot>(() async {
      final response = await _repository.joinPublicTable(
        roomId: roomId,
        displayName: displayName,
      );

      snapshot.value = response;
      _watch(snapshot.value?.roomId ?? '');
      log('joined room details ${response.toJson()}');
      final roomCode = snapshot.value?.joinCode ?? roomId;
      if (snapshot.value?.isLocalHost == true) {
        AppRoute.hostLobby.go(
          pathParams: {'roomCode': roomCode},
        );
      } else {
        AppRoute.guestLobby.go(
          pathParams: {'roomCode': roomCode},
        );
      }
      return response;
    });
  }

  Future<void> createPublicTable({
    String? displayName,
    String tableName = 'Open Table',
    int maxPlayers = 4,
  }) async {
    log('create public table');

    await execute(() async {
      final resolvedName = (displayName ?? CommonServices.getUserName()).trim();
      final result = await _repository.createTable(
        displayName: resolvedName.isEmpty ? 'Player' : resolvedName,
        tableName: tableName,
        maxPlayers: maxPlayers,
        visibility: 'public',
      );
      log('create public table ${result.toJson()}');
      snapshot.value = result;
      _watch(result.roomId);
      AppRoute.hostLobby.go(
        pathParams: {'roomCode': result.joinCode},
      );
    });
  }

  //=========================================================
  // PRIVATE INVITE
  //=========================================================

  Future<void> loadPrivateInvite(String roomId) async {
    await execute(() async {
      privateInvite.value = await _repository.getPrivateInvite(roomId: roomId);
    });
  }

  Future<void> joinPrivateInvite({
    required String inviteToken,
    required String displayName,
  }) async {
    await execute(() async {
      final result = await _repository.joinPrivateInvite(
        inviteToken: inviteToken,
        displayName: displayName,
      );

      snapshot.value = result;

      _watch(result.roomId);
      AppRoute.guestLobby.go(pathParams: {'roomCode': result.joinCode});
    });
  }

  //=========================================================
  // REJOIN
  //=========================================================

  Future<void> discoverSessions({bool showLoading = false}) async {
    await execute(() async {
      rejoinableSessions.assignAll(
        await _repository.discoverRejoinableSessions(),
      );
    }, showLoading: showLoading);
  }

  Future<bool> resumeRoom(String roomId) async {
    final resumed = await execute<bool>(() async {
      final result = await _repository.fetchLobby(roomId: roomId);

      snapshot.value = result;

      if (result.status == 'playing') {
        startedRoomId.value = result.roomId;
        _navigatedGameRoomId = result.roomId;
        _revisionSubscription?.cancel();
        _revisionSubscription = null;
      } else {
        _watch(roomId);
      }
      return true;
    });
    return resumed ?? false;
  }

  //=========================================================
  // REFRESH
  //=========================================================

  @override
  Future<void> refresh() async {
    final room = snapshot.value;
    if (room == null) return;

    await execute(() async {
      final latest = await _repository.fetchLobby(roomId: room.roomId);
      snapshot.value = latest;

      if (latest.status == 'playing') {
        startedRoomId.value = latest.roomId;
      }
    }, showLoading: false);
  }

  //=========================================================
  // START GAME
  //=========================================================

  Future<void> startGame() async {
    final room = snapshot.value;

    if (room == null) return;

    if (!room.canStart) return;

    await execute(() async {
      final id = await _repository.startGame(
        roomId: room.roomId,
        expectedRevision: room.revision,
      );

      startedRoomId.value = id;
    });
  }

  //=========================================================
  // LEAVE
  //=========================================================

  Future<bool> leaveLobby() async {
    final room = snapshot.value;

    if (room == null) {
      clearData();
      return true;
    }

    final left = await execute<bool>(() async {
      await _repository.leaveLobby(
        roomId: room.roomId,
        expectedRevision: room.revision,
      );
      clearData();
      return true;
    });
    return left ?? false;
  }

  //=========================================================
  // WATCH REVISION
  //=========================================================

  void _watch(String roomId) {
    if (roomId.isEmpty) return;
    _revisionSubscription?.cancel();
    _navigatedGameRoomId = null;
    _hasPendingRevision = false;

    _revisionSubscription = _repository
        .watchLobbyRevision(roomId: roomId)
        .listen((revision) async {
          final current = snapshot.value;
          if (current == null || revision <= current.revision) return;
          if (_isFetchingRevision) {
            _hasPendingRevision = true;
            return;
          }
          _isFetchingRevision = true;
          try {
            do {
              _hasPendingRevision = false;
              final snap = await _repository.fetchLobby(roomId: roomId);
              log('Revision changed: $revision $snap');
              snapshot.value = snap;
              if (snap.status == 'playing' && _navigatedGameRoomId != roomId) {
                _navigatedGameRoomId = roomId;
                startedRoomId.value = roomId;
                _revisionSubscription?.cancel();
                _revisionSubscription = null;
                AppRoute.gameTable.offAll(
                  pathParams: {'gameId': roomId},
                  queryParams: {
                    'roomId': roomId,
                    'localPlayerId': snap.localPlayerId,
                    'snapshotString': snap.toRawJson(),
                  },
                );
                break;
              }
            } while (_hasPendingRevision);
          } catch (e, stackTrace) {
            log('Error handling lobby revision: $e $stackTrace');
          } finally {
            _isFetchingRevision = false;
          }
        });
  }

  // Add this method to RoomController
  Future<void> toggleReady(bool ready) async {
    final currentRoom = snapshot.value;
    if (currentRoom == null) return;

    await execute(() async {
      final result = await _repository.toggleReady(
        roomId: currentRoom.roomId,
        isReady: ready,
      );
      snapshot.value = result;
    });
  }

  // Improve the canStart logic (Add this to your RoomLobbySnapshot entity if not there)
  // Or put it in the controller:
  bool get allPlayersReady {
    final others = players.where((p) => !p.isHost && p.isConnected);
    if (others.isEmpty) {
      return true; // Host alone can start if you allow solo testing
    }
    return others.every((p) => p.isReady);
  }

  void clearData() {
    _revisionSubscription?.cancel();
    _revisionSubscription = null;
    snapshot.value = null;
    startedRoomId.value = null;
    _navigatedGameRoomId = null;
    _isFetchingRevision = false;
    _hasPendingRevision = false;
    rejoinableSessions.clear();
    privateInvite.value = null;
    _revisionSubscription?.cancel();
    _revisionSubscription = null;
    log('RoomController close ${identityHashCode(this)}');
  }
}
