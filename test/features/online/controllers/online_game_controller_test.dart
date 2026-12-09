import 'dart:async';

import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/card_animation_type.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/online_player_model.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/models/seat_player.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_card_face.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_joker_tile.dart';
import 'package:card_game/features/online/room/repositories/online_game_services.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAdsController extends AdsController {
  int showCalls = 0;

  @override
  void loadInterstitialAd() {}

  @override
  void showInterstitialAd() {
    showCalls++;
  }
}

class _FakeRoomRepo extends Fake implements SupabaseRoomRepository {}

class _FakeOnlineGameService extends Fake implements OnlineGameService {
  final handStream = StreamController<List<CardModel>>.broadcast();
  final allCardsStream = StreamController<List<CardModel>>.broadcast();
  final tableStream = StreamController<Map<String, dynamic>>.broadcast();
  final openCardStream = StreamController<CardModel?>.broadcast();

  int drawDeckCalls = 0;
  int discardCalls = 0;
  bool discardResult = true;
  bool unlockResult = true;
  bool declareResult = true;
  @override
  CardModel? lastUnlockedJoker;
  CardModel? roomJokerResult;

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
  Future<Map<String, dynamic>> drawFromOpenCard({
    required String roomId,
  }) async {
    return {'success': true, 'card_id': 'open_1'};
  }

  @override
  Future<bool> discardCard({
    required String roomId,
    required String cardId,
  }) async {
    discardCalls++;
    return discardResult;
  }

  @override
  Future<bool> unlockJoker({
    required String roomId,
    required List<String> cardIds,
  }) async {
    return unlockResult;
  }

  @override
  Future<CardModel?> getRoomJoker({required String roomId}) async =>
      roomJokerResult;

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

  test(
    'triggers local draw, open-pick, discard and opponent flights from room card diffs',
    () async {
      final snap = _buildSnapshot(4, localId: 'p1');
      final controller = Get.put(
        OnlineGameController(
          'room_1',
          'p1',
          snap.toRawJson(),
          service: service,
        ),
      );

      final recordedFlights = <CardFlight>[];
      controller.attachFlightRunner((flight) async {
        recordedFlights.add(flight);
      });

      // Initial snapshot should NOT emit animations.
      final initialCards = [
        CardModel(id: 'd_1', suit: Suit.hearts, rank: 2, zone: 'closed_deck'),
        CardModel(id: 'd_2', suit: Suit.clubs, rank: 4, zone: 'closed_deck'),
        CardModel(id: 'o_1', suit: Suit.spades, rank: 9, zone: 'discard_pile'),
        CardModel(
          id: 'p2_h1',
          suit: Suit.diamonds,
          rank: 6,
          zone: 'player_hand',
          ownerPlayerId: 'p2',
        ),
      ];
      service.allCardsStream.add(initialCards);
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights, isEmpty);

      // Local user draw from deck -> SeatPosition.bottom drawFromDeck.
      controller.roomState.value = {
        'current_player_id': 'p1',
        'turn_phase': 'must_draw',
        'game_status': 'playing',
      };
      await controller.drawFromDeck();
      expect(recordedFlights.length, 1);
      expect(recordedFlights.last.type, CardAnimationType.drawFromDeck);
      expect(recordedFlights.last.seat, SeatPosition.bottom);
      expect(recordedFlights.last.cardId, 'c_14');

      // Local user pick open card -> SeatPosition.bottom drawFromOpen.
      await controller.pickOpenCard(card: initialCards[2]);
      expect(recordedFlights.length, 2);
      expect(recordedFlights.last.type, CardAnimationType.drawFromOpen);
      expect(recordedFlights.last.seat, SeatPosition.bottom);

      // Local user discard -> SeatPosition.bottom discard.
      controller.myHand.assignAll(
        List.generate(
          14,
          (i) => CardModel(
            id: 'h_$i',
            suit: Suit.spades,
            rank: (i % 13) + 1,
            zone: 'player_hand',
          ),
        ),
      );
      controller.roomState.value = {
        'current_player_id': 'p1',
        'turn_phase': 'must_discard',
        'game_status': 'playing',
      };
      await controller.discardCard(cardId: 'h_0');
      expect(recordedFlights.length, 3);
      expect(recordedFlights.last.type, CardAnimationType.discard);
      expect(recordedFlights.last.seat, SeatPosition.bottom);
      expect(recordedFlights.last.cardId, 'h_0');

      // Opponent p2 (left seat) draws from deck -> drawFromDeck at SeatPosition.left.
      service.allCardsStream.add([
        CardModel(
          id: 'd_1',
          suit: Suit.hearts,
          rank: 2,
          zone: 'player_hand',
          ownerPlayerId: 'p2',
        ),
        initialCards[1],
        initialCards[2],
        initialCards[3],
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights.length, 4);
      expect(recordedFlights.last.type, CardAnimationType.drawFromDeck);
      expect(recordedFlights.last.seat, SeatPosition.left);

      // Opponent p3 (top seat) picks open card -> drawFromOpen at SeatPosition.top.
      service.allCardsStream.add([
        CardModel(
          id: 'd_1',
          suit: Suit.hearts,
          rank: 2,
          zone: 'player_hand',
          ownerPlayerId: 'p2',
        ),
        initialCards[1],
        CardModel(
          id: 'o_1',
          suit: Suit.spades,
          rank: 9,
          zone: 'player_hand',
          ownerPlayerId: 'p3',
        ),
        initialCards[3],
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights.length, 5);
      expect(recordedFlights.last.type, CardAnimationType.drawFromOpen);
      expect(recordedFlights.last.seat, SeatPosition.top);

      // Opponent p2 (left seat) discards p2_h1 -> discard at SeatPosition.left.
      service.allCardsStream.add([
        CardModel(
          id: 'd_1',
          suit: Suit.hearts,
          rank: 2,
          zone: 'player_hand',
          ownerPlayerId: 'p2',
        ),
        initialCards[1],
        CardModel(
          id: 'o_1',
          suit: Suit.spades,
          rank: 9,
          zone: 'player_hand',
          ownerPlayerId: 'p3',
        ),
        CardModel(
          id: 'p2_h1',
          suit: Suit.diamonds,
          rank: 6,
          zone: 'discard_pile',
        ),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights.length, 6);
      expect(recordedFlights.last.type, CardAnimationType.discard);
      expect(recordedFlights.last.seat, SeatPosition.left);
      expect(recordedFlights.last.cardId, 'p2_h1');
    },
  );

  test(
    'handles null rooms.joker_rank safely and populates joker on unlock',
    () async {
      final snap = _buildSnapshot(2, localId: 'p1');
      final controller = Get.put(
        OnlineGameController(
          'room_1',
          'p1',
          snap.toRawJson(),
          service: service,
        ),
      );

      // Server leaves rooms.joker_* null while game is playing.
      service.tableStream.add({
        'game_status': 'playing',
        'current_player_id': 'p1',
        'turn_phase': 'must_draw',
        'joker_card_id': null,
        'joker_rank': null,
        'joker_suit': null,
        'open_card_id': '99',
        'open_card_suit': 'hearts',
        'open_card_rank': '11',
      });
      await Future<void>.delayed(Duration.zero);

      expect(controller.joker.value, isNull);
      expect(controller.openCard.value?.id, '99');
      expect(controller.openCard.value?.rank, 11);

      // Unlocking populates joker from service.lastUnlockedJoker.
      service.lastUnlockedJoker = CardModel(
        id: 'j_1',
        suit: Suit.spades,
        rank: 7,
        zone: 'joker_indicator',
      );
      final fourth = List.generate(
        4,
        (i) => CardModel(
          id: '${i + 1}',
          suit: Suit.values[i],
          rank: 5,
          zone: 'player_hand',
        ),
      );
      expect(await controller.unlockJoker(fourth), isTrue);
      expect(controller.jokerUnlocked.value, isTrue);
      expect(controller.joker.value?.id, 'j_1');
      expect(controller.joker.value?.rank, 7);
    },
  );

  testWidgets(
    'OnlineJokerTile renders CardBack when locked with null card and CardFace when unlocked',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OnlineJokerTile(
              card: null,
              enabled: false,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CardBack), findsOneWidget);
      expect(find.text('Empty'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OnlineJokerTile(
              card: CardModel(
                id: 'j_1',
                suit: Suit.hearts,
                rank: 9,
                zone: 'joker_indicator',
              ),
              enabled: true,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OnlineCardFace), findsOneWidget);
    },
  );

  test(
    'triggers opponent flights from watchTableState transitions when RLS hides opponent hands',
    () async {
      final snap = _buildSnapshot(4, localId: 'p1');
      final controller = Get.put(
        OnlineGameController(
          'room_1',
          'p1',
          snap.toRawJson(),
          service: service,
        ),
      );

      final recordedFlights = <CardFlight>[];
      controller.attachFlightRunner((flight) async {
        recordedFlights.add(flight);
      });

      // Initial room state: p2 (left) must draw, open card = 50.
      service.tableStream.add({
        'game_status': 'playing',
        'revision': 2,
        'current_player_id': 'p2',
        'turn_phase': 'must_draw',
        'open_card_id': 50,
        'open_card_rank': 5,
        'open_card_suit': 'clubs',
      });
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights, isEmpty);

      // p2 draws from deck -> same open_card_id, phase -> must_discard.
      service.tableStream.add({
        'game_status': 'playing',
        'revision': 3,
        'current_player_id': 'p2',
        'turn_phase': 'must_discard',
        'open_card_id': 50,
        'open_card_rank': 5,
        'open_card_suit': 'clubs',
      });
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights.length, 1);
      expect(recordedFlights.last.type, CardAnimationType.drawFromDeck);
      expect(recordedFlights.last.seat, SeatPosition.left);

      // p2 discards card 77 -> phase -> must_draw for p3 (top), open_card_id = 77.
      service.tableStream.add({
        'game_status': 'playing',
        'revision': 4,
        'current_player_id': 'p3',
        'turn_phase': 'must_draw',
        'open_card_id': 77,
        'open_card_rank': 12,
        'open_card_suit': 'hearts',
      });
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights.length, 2);
      expect(recordedFlights.last.type, CardAnimationType.discard);
      expect(recordedFlights.last.seat, SeatPosition.left);
      expect(recordedFlights.last.cardId, '77');
      expect(recordedFlights.last.card?.rank, 12);

      // p3 picks open card 77 -> open_card_id changes to 40, phase -> must_discard.
      service.tableStream.add({
        'game_status': 'playing',
        'revision': 5,
        'current_player_id': 'p3',
        'turn_phase': 'must_discard',
        'open_card_id': 40,
        'open_card_rank': 2,
        'open_card_suit': 'spades',
      });
      await Future<void>.delayed(Duration.zero);
      expect(recordedFlights.length, 3);
      expect(recordedFlights.last.type, CardAnimationType.drawFromOpen);
      expect(recordedFlights.last.seat, SeatPosition.top);
      expect(recordedFlights.last.cardId, '77');
      expect(recordedFlights.last.card?.rank, 12);
    },
  );

  test(
    'shows end-game interstitial ad only once across repeated finished room events',
    () async {
      final ads = Get.find<AdsController>() as _FakeAdsController;
      final snap = _buildSnapshot(2, localId: 'p1');
      Get.put(
        OnlineGameController(
          'room_1',
          'p1',
          snap.toRawJson(),
          service: service,
          adsController: ads,
        ),
      );

      service.tableStream.add({'game_status': 'finished', 'revision': 10});
      await Future<void>.delayed(Duration.zero);
      service.tableStream.add({'game_status': 'finished', 'revision': 10});
      await Future<void>.delayed(Duration.zero);

      expect(ads.showCalls, 1);
    },
  );

  test(
    'discardCard does not trigger flight on failure and watchMyHand preserves pilePosition order',
    () async {
      final snap = _buildSnapshot(2, localId: 'p1');
      final controller = Get.put(
        OnlineGameController(
          'room_1',
          'p1',
          snap.toRawJson(),
          service: service,
        ),
      );
      final recordedFlights = <CardFlight>[];
      controller.attachFlightRunner((flight) async {
        recordedFlights.add(flight);
      });

      final hand = List.generate(
        14,
        (i) => CardModel(
          id: '${i + 1}',
          suit: Suit.spades,
          rank: 13 - (i % 13),
          zone: 'player_hand',
          pilePosition: i,
        ),
      );
      service.handStream.add(hand);
      await Future<void>.delayed(Duration.zero);
      expect(controller.myHand.map((c) => c.pilePosition).toList(), [
        0,
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12,
        13,
      ]);

      controller.roomState.value = {
        'current_player_id': 'p1',
        'turn_phase': 'must_discard',
        'game_status': 'playing',
      };
      service.discardResult = false;
      await controller.discardCard(cardId: '1');
      expect(recordedFlights, isEmpty);

      final parsedPlayer = OnlinePlayerModel.fromJson({
        'id': 1,
        'display_name': 'Winner',
        'seat_index': 0,
        'score': 0,
        'final_rank': 1,
        'cards': [null],
      });
      expect(parsedPlayer.cards, isEmpty);
    },
  );
}
