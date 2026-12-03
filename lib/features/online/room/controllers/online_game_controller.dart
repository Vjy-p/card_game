import 'dart:async';
import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/online/room/controllers/base_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/card_animation_type.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/online_player_model.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/models/seat_player.dart';
import 'package:card_game/features/online/room/repositories/online_game_services.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnlineGameController extends BaseController {
  OnlineGameController(
    this.roomId,
    this.myPlayerId,
    this.snapshotString, {
    OnlineGameService? service,
    AdsController? adsController,
  }) : _service =
           service ??
           (Get.isRegistered<OnlineGameService>()
               ? Get.find<OnlineGameService>()
               : Get.put(OnlineGameService())),
       adsController = adsController ?? Get.find<AdsController>() {
    snapshot = RoomLobbySnapshot.fromRawJson(snapshotString).obs;
  }
  final String roomId;
  final String myPlayerId;
  final String snapshotString;

  final List<StreamSubscription> _subscriptions = [];

  ConfettiController confettiController = ConfettiController(
    duration: const Duration(seconds: 5),
  );

  final AdsController adsController;

  final OnlineGameService _service;

  final myHand = <CardModel>[].obs;

  final allCards = <CardModel>[].obs;

  RxList<OnlinePlayerModel> rankings = <OnlinePlayerModel>[].obs;

  RxList<CardModel> fourthCard = <CardModel>[].obs;
  Rx<CardModel?> joker = Rx<CardModel?>(null);

  Rx<CardModel?> selectedCard = Rx<CardModel?>(null);
  Rx<CardModel?> openCard = Rx<CardModel?>(null);

  final discardPile = <CardModel>[].obs;

  late final Rx<RoomLobbySnapshot> snapshot;
  RxMap roomState = {}.obs;
  RoomLobbySnapshot? get room => snapshot.value;
  bool get gameEnded => roomState['game_status'] == 'finished';

  // List<RoomLobbyPlayer> get players => snapshot.value.players;

  String? get currentPlayerInternalId =>
      roomState['current_player_id']?.toString();

  bool get isMyTurn => currentPlayerInternalId == snapshot.value.localPlayerId;

  // 3. Get the phase (must_draw or must_discard)
  String get turnPhase => roomState['turn_phase'] ?? 'waiting';

  bool get canDraw => isMyTurn && turnPhase == 'must_draw' && !gameEnded;

  bool get canDiscard =>
      isMyTurn &&
      turnPhase == 'must_discard' &&
      selectedCard.value != null &&
      !gameEnded;

  bool _navigatedToRankings = false;

  // 4. Find the name of the player who is currently active
  String get activePlayerName {
    if (isMyTurn) return 'Your Turn';

    final activePlayer = snapshot.value.players.firstWhereOrNull(
      (p) => p.playerId == currentPlayerInternalId,
    );
    return activePlayer?.displayName ?? 'Waiting...';
  }

  // 5. Action Helper
  String get phaseInstructions {
    if (!isMyTurn) return 'Waiting for $activePlayerName...';
    return turnPhase == 'must_draw' ? 'Draw a card' : 'Discard a card';
  }

  RxBool jokerUnlocked = false.obs;
  RxBool isWinner = false.obs;

  final deckKey = GlobalKey();
  final openCardKey = GlobalKey();
  final handKey = GlobalKey();
  final cardFlight = Rx<CardFlight?>(null);

  @override
  void onInit() {
    super.onInit();
    // Listen to Hand
    _subscriptions.add(
      _service.watchMyHand(roomId, myPlayerId).listen((cards) {
        myHand.assignAll(cards);
        sortCardsById();
      }),
    );

    _subscriptions.add(
      _service.watchAllRoomCards(roomId).listen((cards) {
        allCards.assignAll(cards);
      }),
    );

    // Listen to Room State (Wild Joker Rank)
    _subscriptions.add(
      _service.watchTableState(roomId).listen((room) async {
        roomState.value = room;
        log('room state $room');
        if (joker.value == null) {
          joker.value = CardModel(
            id: room['joker_card_id'].toString(),
            suit: Suit.values.firstWhere(
              (e) =>
                  e.name ==
                  (room['joker_suit']?.toString().toLowerCase() ?? 'joker'),
              orElse: () => Suit.joker,
            ),
            rank: room['joker_rank'],
            zone: room['joker_zone'] ?? 'joker_indicator',
          );
        }

        if (room['open_card_id'] != null) {
          openCard.value = CardModel(
            id: room['open_card_id'].toString(),
            suit: Suit.values.firstWhere(
              (e) =>
                  e.name ==
                  (room['open_card_suit']?.toString().toLowerCase() ?? ''),
              orElse: () => Suit.joker,
            ),
            rank: int.parse(room['open_card_rank']),
            zone: 'discard_pile',
          );
        } else {
          openCard.value = null;
        }

        if (room['game_status'] == 'finished') {
          rankings.value = await _service.watchRankings(roomId);

          if (rankings.isNotEmpty && !_navigatedToRankings) {
            _navigatedToRankings = true;
            AppRoute.onlineRanking.go();
          }
          adsController.showInterstitialAd();
          log('rankings $rankings');
        }
      }),
    );

    _subscriptions.add(
      _service.watchOpenCard(roomId).listen((card) {
        log('watch open card $card');
        openCard.value = card;
      }),
    );
  }

  void sortCardsById() {
    // myHand.sort((a, b) => a.rank.compareTo(b.pilePosition ?? 0));
    myHand.sort((a, b) => a.rank.compareTo(b.rank));
  }

  List<SeatPlayer?> get seatPlayers {
    final players = snapshot.value.players;

    if (players.isEmpty) {
      return [null, null, null, null];
    }

    final myIndex = players.indexWhere(
      (e) => e.playerId == snapshot.value.localPlayerId,
    );

    if (myIndex == -1) {
      return [null, null, null, null];
    }

    // Rotate so I'm always first (bottom)
    final rotated = List<RoomLobbyPlayer>.generate(
      players.length,
      (i) => players[(myIndex + i) % players.length],
    );

    final seats = List<SeatPlayer?>.filled(4, null);

    switch (rotated.length) {
      case 2:
        seats[0] = SeatPlayer(seat: SeatPosition.bottom, player: rotated[0]);

        seats[2] = SeatPlayer(seat: SeatPosition.top, player: rotated[1]);
        break;

      case 3:
        seats[0] = SeatPlayer(seat: SeatPosition.bottom, player: rotated[0]);

        seats[1] = SeatPlayer(seat: SeatPosition.left, player: rotated[1]);

        seats[2] = SeatPlayer(seat: SeatPosition.top, player: rotated[2]);
        break;

      default:
        seats[0] = SeatPlayer(seat: SeatPosition.bottom, player: rotated[0]);

        seats[1] = SeatPlayer(seat: SeatPosition.left, player: rotated[1]);

        seats[2] = SeatPlayer(seat: SeatPosition.top, player: rotated[2]);

        seats[3] = SeatPlayer(seat: SeatPosition.right, player: rotated[3]);
    }

    return seats;
  }

  void selectCard({required CardModel card}) {
    if (selectedCard.value?.id == card.id) {
      selectedCard.value = null;
    } else {
      selectedCard.value = card;
    }
  }

  Future<void> pickOpenCard({required CardModel card}) async {
    if (isLoading.value) return;
    if (!canDraw) {
      customToast(message: 'It is not your turn to draw.');
      return;
    }

    await execute(() async {
      final result = await _service.drawFromOpenCard(roomId: roomId);
      if (result['success'] == true) {
        log("Successfully drew card: ${result['card_id']}");

        cardFlight.value = CardFlight(
          type: CardAnimationType.drawFromOpen,
          card: card,
        );
      }
    });
  }

  Future<void> discardCard({required String cardId}) async {
    if (isLoading.value) return;
    if (!isMyTurn || turnPhase != 'must_discard') {
      customToast(message: 'Draw a card before discarding.');
      return;
    }
    if (myHand.length < 14 || fourthCard.any((e) => e.id == cardId)) {
      selectedCard.value = null;
      customToast(message: "You can't discard!");
      return;
    }
    selectedCard.value = null;
    await execute(() => _service.discardCard(roomId: roomId, cardId: cardId));
  }

  Future<void> sort() async {
    try {
      myHand.sort((a, b) => a.rank.compareTo(b.rank));

      final List<String> mapListIds = [];

      for (CardModel card in myHand) {
        log('cards id ${card.id} ${card.pilePosition}');
        mapListIds.add(card.id);
      }
      await execute(
        () => _service.reorderHand(roomId: roomId, cardIds: mapListIds),
      );
    } catch (e) {
      log('Error Sort Cards $e');
    }
  }

  Future<void> drawFromDeck() async {
    if (isLoading.value) return;
    if (!canDraw) {
      customToast(message: 'It is not your turn to draw.');
      return;
    }

    await execute(() async {
      final result = await _service.drawFromDeck(roomId: roomId);
      if (result['success'] == true) {
        log('Successfully drew card: $result');

        cardFlight.value = CardFlight(
          type: CardAnimationType.drawFromDeck,
          cardId: result['card_id'],
          card: null,
        );
      }
    });
  }

  Future<bool> unlockJoker(List<CardModel> cards) async {
    final List<String> ids = [];

    for (CardModel v in cards) {
      ids.add(v.id);
    }
    log('ids $ids');

    final response = await execute(
      () => _service.unlockJoker(roomId: roomId, cardIds: ids),
    );
    log('4th card resp $response');
    if (response == true) {
      selectedCard.value = null;
      fourthCard.clear();
      fourthCard.value = List.from(cards);
      jokerUnlocked.value = true;
    }
    return response ?? false;
  }

  Future<bool> endGame({required List<List<CardModel>> sets}) async {
    final List<List<int>> setsIds = [];
    for (int i = 0; i < sets.length; i++) {
      final List<int> ids = [];
      for (CardModel v in sets[i]) {
        ids.add(int.parse(v.id));
      }
      setsIds.add(ids);
    }
    log('declare ids $setsIds');
    final response = await execute(
      () => _service.declareEndGame(roomId: roomId, sets: setsIds),
    );

    log('resp $response');

    if (response == true) {
      isWinner.value = true;
      confettiController.play();
      return true;
    } else {
      return false;
    }
  }

  @override
  void onClose() {
    clearData();
    confettiController.dispose();
    super.onClose();
  }

  @override
  void dispose() {
    clearData();
    confettiController.dispose();
    super.dispose();
  }

  void clearData() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    confettiController.stop();
    _service.clearData();
    myHand.clear();
    allCards.clear();
    rankings.clear();
    fourthCard.clear();
    joker.value = null;
    selectedCard.value = null;
    openCard.value = null;
    discardPile.clear();
    roomState.value = {};
    jokerUnlocked.value = false;
    isWinner.value = false;
    _navigatedToRankings = false;
    Get.find<RoomController>().clearData();
  }
}
