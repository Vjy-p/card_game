import 'dart:async';

import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/online_player_model.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/models/seat_player.dart';
import 'package:card_game/features/online/room/repositories/online_game_services.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAdsController extends AdsController {
  @override
  void loadInterstitialAd() {}

  @override
  void showInterstitialAd() {}
}

class _FakeRoomRepo extends Fake implements SupabaseRoomRepository {}

class _FakeOnlineGameService extends Fake implements OnlineGameService {
  final handStream = StreamController<List<CardModel>>.broadcast();
  final allCardsStream = StreamController<List<CardModel>>.broadcast();
  final tableStream = StreamController<Map<String, dynamic>>.broadcast();
  final openCardStream = StreamController<CardModel?>.broadcast();

  int drawDeckCalls = 0;
  int discardCalls = 0;
  bool unlockResult = true;
  bool declareResult = true;

  @override
  Stream<List<CardModel>> watchMyHand(String roomId, String myPlayerId) =>
      handStream.stream;

  @override
  Stream<List<CardModel>> watchAllRoomCards(String roomId) =>
      allCardsStream.stream;

  @override
  Stream<Map<String, dynamic>> watchTableState(String roomId) =>
      tableStream.stream;

  @override
  Stream<CardModel?> watchOpenCard(String roomId) => openCardStream.stream;

  @override
  Future<Map<String, dynamic>> drawFromDeck({required String roomId}) async {
    drawDeckCalls++;
    return {'success': true, 'card_id': 'c_14'};
  }

  @override
  Future<void> discardCard({
    required String roomId,
    required String cardId,
  }) async {
    discardCalls++;
  }

  @override
  Future<bool> unlockJoker({
    required String roomId,
    required List<String> cardIds,
  }) async {
    return unlockResult;
  }

  @override
  Future<bool> declareEndGame({
    required String roomId,
    required List<List<int>> sets,
  }) async {
    return declareResult;
  }

  @override
  Future<List<OnlinePlayerModel>> watchRankings(String roomId) async =>
      const [];

  @override
  Future<void> clearData() async {}

  void dispose() {
    handStream.close();
    allCardsStream.close();
    tableStream.close();
    openCardStream.close();
  }
}

RoomLobbySnapshot _buildSnapshot(int playerCount, {String localId = 'p2'}) {
  final players = List.generate(
    playerCount,
    (i) => RoomLobbyPlayer(
      playerId: 'p${i + 1}',
      displayName: 'Player ${i + 1}',
      seatIndex: i,
      isHost: i == 0,
      isConnected: true,
      isReady: true,
    ),
  );
  return RoomLobbySnapshot(
    roomId: 'room_1',
    roomName: 'Royal Room',
    joinCode: 'ROY1',
    status: 'playing',
    revision: 2,
    players: players,
    localPlayerId: localId,
    hostPlayer: players.first,
    maxPlayers: 4,
  );
}

void main() {
  late _FakeOnlineGameService service;

  setUp(() {
    Get.testMode = true;
    Get.put<AdsController>(_FakeAdsController());
    Get.put<RoomController>(RoomController(_FakeRoomRepo()));
    service = _FakeOnlineGameService();
  });

  tearDown(() {
    service.dispose();
    Get.reset();
  });

  test('seatPlayers rotates local player to bottom seat for 4 players', () {
    final snap = _buildSnapshot(4, localId: 'p2');
    final controller = Get.put(
      OnlineGameController(
        'room_1',
        'p2',
        snap.toRawJson(),
        service: service,
      ),
    );

    final seats = controller.seatPlayers;
    expect(seats[0]?.seat, SeatPosition.bottom);
    expect(seats[0]?.player.playerId, 'p2');
    expect(seats[1]?.player.playerId, 'p3');
    expect(seats[2]?.player.playerId, 'p4');
    expect(seats[3]?.player.playerId, 'p1');
  });

  test('turnPhase and hand guards block invalid draws and discards', () async {
    final snap = _buildSnapshot(2, localId: 'p1');
    final controller = Get.put(
      OnlineGameController(
        'room_1',
        'p1',
        snap.toRawJson(),
        service: service,
      ),
    );

    // Not my turn initially
    controller.roomState.value = {
      'current_player_id': 'p2',
      'turn_phase': 'must_draw',
      'game_status': 'playing',
    };
    expect(controller.isMyTurn, isFalse);
    expect(controller.canDraw, isFalse);
    await controller.drawFromDeck();
    expect(service.drawDeckCalls, 0);

    // My turn, must_draw
    controller.roomState.value = {
      'current_player_id': 'p1',
      'turn_phase': 'must_draw',
      'game_status': 'playing',
    };
    expect(controller.canDraw, isTrue);
    expect(controller.phaseInstructions, 'Draw a card');

    // Cannot discard during must_draw even with card selected
    final card = CardModel(id: '10', suit: Suit.hearts, rank: 5, zone: 'player_hand');
    controller.selectCard(card: card);
    expect(controller.canDiscard, isFalse);
    await controller.discardCard(cardId: '10');
    expect(service.discardCalls, 0);

    // My turn, must_discard, 14 cards -> allowed and clears selection
    controller.myHand.assignAll(
      List.generate(
        14,
        (i) => CardModel(id: '${i + 1}', suit: Suit.spades, rank: (i % 13) + 1, zone: 'player_hand'),
      ),
    );
    controller.roomState.value = {
      'current_player_id': 'p1',
      'turn_phase': 'must_discard',
      'game_status': 'playing',
    };
    expect(controller.canDiscard, isTrue);
    await controller.discardCard(cardId: '10');
    expect(service.discardCalls, 1);
    expect(controller.selectedCard.value, isNull);
  });

  test('unlockJoker, endGame, and clearData update state cleanly', () async {
    final snap = _buildSnapshot(2, localId: 'p1');
    final controller = Get.put(
      OnlineGameController(
        'room_1',
        'p1',
        snap.toRawJson(),
        service: service,
      ),
    );

    final fourth = List.generate(
      4,
      (i) => CardModel(id: '${i + 1}', suit: Suit.values[i], rank: 7, zone: 'player_hand'),
    );
    expect(await controller.unlockJoker(fourth), isTrue);
    expect(controller.jokerUnlocked.value, isTrue);
    expect(controller.fourthCard.length, 4);

    final won = await controller.endGame(sets: [fourth]);
    expect(won, isTrue);
    expect(controller.isWinner.value, isTrue);

    controller.clearData();
    expect(controller.myHand, isEmpty);
    expect(controller.jokerUnlocked.value, isFalse);
    expect(controller.isWinner.value, isFalse);
  });
}
