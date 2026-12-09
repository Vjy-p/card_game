import 'dart:async';
import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/widgets/card_flight_overlay.dart';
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
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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
       adsController =
           adsController ??
           (Get.isRegistered<AdsController>()
               ? Get.find<AdsController>()
               : Get.put(AdsController())) {
    snapshot = _resolveInitialSnapshot(snapshotString, roomId, myPlayerId).obs;
  }

  static RoomLobbySnapshot _resolveInitialSnapshot(
    String raw,
    String roomId,
    String myPlayerId,
  ) {
    if (raw.isNotEmpty) {
      try {
        return RoomLobbySnapshot.fromRawJson(raw);
      } catch (e, stackTrace) {
        log(
          'OnlineGameController failed to parse snapshotString: $e',
          stackTrace: stackTrace,
        );
      }
    }
    if (Get.isRegistered<RoomController>()) {
      final cached = Get.find<RoomController>().snapshot.value;
      if (cached != null && cached.roomId == roomId) {
        return cached;
      }
    }
    final placeholder = RoomLobbyPlayer(
      playerId: myPlayerId,
      displayName: 'Player',
      seatIndex: 0,
      isHost: false,
      isConnected: true,
      isReady: true,
    );
    return RoomLobbySnapshot(
      roomId: roomId,
      roomName: 'Game Room',
      joinCode: '',
      status: 'playing',
      revision: 0,
      players: [placeholder],
      localPlayerId: myPlayerId,
      hostPlayer: placeholder,
      maxPlayers: 4,
    );
  }
  final String roomId;
  final String myPlayerId;
  final String snapshotString;

  final List<StreamSubscription> _subscriptions = [];
  Timer? _heartbeatTimer;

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
  bool _shownEndGameAd = false;
  bool _isFetchingRankings = false;
  final RxInt drawPileCount = 52.obs;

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
  final actionBarKey = GlobalKey();
  final Map<SeatPosition, GlobalKey> seatKeys = {
    SeatPosition.bottom: GlobalKey(),
    SeatPosition.left: GlobalKey(),
    SeatPosition.top: GlobalKey(),
    SeatPosition.right: GlobalKey(),
  };

  final cardFlight = Rx<CardFlight?>(null);
  final RxnString suppressedHandCardId = RxnString();
  final RxnString suppressedOpenCardId = RxnString();
  CardModel? fallbackOpenCard;
  CardModel? _lastSettledOpenCard;

  final Map<String, CardModel> _previousCardsById = {};
  bool _hasInitialRoomCardsSnapshot = false;
  String? _lastHandledOpponentEventKey;
  String? _lastAllCardsDeckDrawPlayerId;

  Future<void> Function(CardFlight flight)? _flightRunner;
  bool get hasFlightRunner => _flightRunner != null;

  void attachFlightRunner(Future<void> Function(CardFlight flight) runner) {
    _flightRunner = runner;
  }

  void detachFlightRunner(Future<void> Function(CardFlight flight) runner) {
    if (_flightRunner == runner) {
      _flightRunner = null;
    }
  }

  bool _isLocalPlayerId(String? playerId) {
    if (playerId == null) return false;
    return playerId == myPlayerId || playerId == snapshot.value.localPlayerId;
  }

  SeatPosition? seatForPlayer(String? playerId) {
    if (playerId == null) return null;
    for (final seatPlayer in seatPlayers) {
      if (seatPlayer?.player.playerId == playerId) {
        return seatPlayer!.seat;
      }
    }
    return null;
  }

  Offset? resolveUserCardCenter(String cardId) {
    final index = myHand.indexWhere((c) => c.id == cardId);
    return CardFlightGeometry.userHandCardCenter(
      handKey: handKey,
      actionBarKey: actionBarKey,
      index: index,
      cardCount: myHand.length,
      isSelected: true,
    );
  }

  void _setOpenCard(CardModel? next) {
    final current = openCard.value;
    if (current != null &&
        next?.id != current.id &&
        suppressedOpenCardId.value != current.id) {
      _lastSettledOpenCard = current;
    }
    openCard.value = next;
  }

  void _triggerFlight(CardFlight flight) {
    cardFlight.value = flight;
    final runner = _flightRunner;
    if (runner == null) return;

    final isLocalDraw =
        flight.seat == SeatPosition.bottom &&
        (flight.type == CardAnimationType.drawFromDeck ||
            flight.type == CardAnimationType.drawFromOpen);
    if (isLocalDraw && flight.cardId != null) {
      suppressedHandCardId.value = flight.cardId;
    }

    if (flight.type == CardAnimationType.discard && flight.cardId != null) {
      fallbackOpenCard = openCard.value?.id == flight.cardId
          ? _lastSettledOpenCard
          : openCard.value;
      suppressedOpenCardId.value = flight.cardId;
    }

    runner(flight).whenComplete(() {
      if (isLocalDraw && suppressedHandCardId.value == flight.cardId) {
        suppressedHandCardId.value = null;
      }
      if (flight.type == CardAnimationType.discard &&
          suppressedOpenCardId.value == flight.cardId) {
        suppressedOpenCardId.value = null;
        fallbackOpenCard = null;
      }
      if (cardFlight.value == flight) {
        cardFlight.value = null;
      }
    });
  }

  void _handleRoomCardsUpdate(List<CardModel> cards) {
    if (!_hasInitialRoomCardsSnapshot) {
      if (cards.isNotEmpty) {
        _hasInitialRoomCardsSnapshot = true;
        for (final card in cards) {
          _previousCardsById[card.id] = card;
        }
      }
      allCards.assignAll(cards);
      return;
    }

    final previousOpenBeforeUpdate = _lastSettledOpenCard ?? openCard.value;

    for (final next in cards) {
      final prev = _previousCardsById[next.id];
      if (prev == null) continue;

      final enteredOpponentHand =
          next.zone == 'player_hand' &&
          next.ownerPlayerId != null &&
          !_isLocalPlayerId(next.ownerPlayerId) &&
          (prev.zone != 'player_hand' ||
              prev.ownerPlayerId != next.ownerPlayerId);

      if (enteredOpponentHand) {
        final seat = seatForPlayer(next.ownerPlayerId);
        if (seat != null) {
          final fromOpen = prev.zone == 'discard_pile';
          if (fromOpen) {
            _lastHandledOpponentEventKey = 'draw:${next.ownerPlayerId}:${next.id}';
          } else {
            _lastAllCardsDeckDrawPlayerId = next.ownerPlayerId;
          }
          _triggerFlight(
            CardFlight(
              type: fromOpen
                  ? CardAnimationType.drawFromOpen
                  : CardAnimationType.drawFromDeck,
              seat: seat,
              playerId: next.ownerPlayerId,
              cardId: next.id,
              card: fromOpen ? next : null,
            ),
          );
        }
      }

      final opponentDiscarded =
          next.zone == 'discard_pile' &&
          prev.zone == 'player_hand' &&
          prev.ownerPlayerId != null &&
          !_isLocalPlayerId(prev.ownerPlayerId);

      if (opponentDiscarded) {
        final seat = seatForPlayer(prev.ownerPlayerId);
        if (seat != null) {
          _lastSettledOpenCard = previousOpenBeforeUpdate;
          _lastHandledOpponentEventKey =
              'discard:${prev.ownerPlayerId}:${next.id}';
          _triggerFlight(
            CardFlight(
              type: CardAnimationType.discard,
              seat: seat,
              playerId: prev.ownerPlayerId,
              cardId: next.id,
              card: next,
            ),
          );
        }
      }
    }

    _previousCardsById
      ..clear()
      ..addEntries(cards.map((c) => MapEntry(c.id, c)));
    allCards.assignAll(cards);

    final jokerIndicator = cards.firstWhereOrNull(
      (c) => c.zone == 'joker_indicator',
    );
    if (jokerIndicator != null && joker.value?.id != jokerIndicator.id) {
      joker.value = jokerIndicator;
    }
  }

  Future<void> _syncUnlockedJoker() async {
    try {
      final revealed = await _service.getRoomJoker(roomId: roomId);
      if (revealed != null) {
        joker.value = revealed;
        jokerUnlocked.value = true;
      }
    } catch (e, stackTrace) {
      log('OnlineGameController._syncUnlockedJoker failed: $e', stackTrace: stackTrace);
    }
  }

  Future<void> _refreshDrawPileCount() async {
    if (Get.testMode) return;
    final count = await _service.getDrawPileCount(roomId: roomId);
    if (count != null && !isClosed) {
      drawPileCount.value = count;
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    if (Get.testMode) return;
    _service.heartbeatPresence(roomId: roomId);
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!isClosed && !gameEnded) {
        _service.heartbeatPresence(roomId: roomId);
      }
    });
  }

  @override
  void onInit() {
    super.onInit();
    // Listen to Hand
    _subscriptions.add(
      _service.watchMyHand(roomId, myPlayerId).listen((cards) {
        final ordered = List<CardModel>.from(cards)
          ..sort(
            (a, b) => (a.pilePosition ?? (1 << 30)).compareTo(
              b.pilePosition ?? (1 << 30),
            ),
          );
        myHand.assignAll(ordered);
      }),
    );

    _subscriptions.add(
      _service.watchAllRoomCards(roomId).listen((cards) {
        _handleRoomCardsUpdate(cards);
        _refreshDrawPileCount();
      }),
    );

    // Listen to Room State (Wild Joker Rank)
    _subscriptions.add(
      _service.watchTableState(roomId).listen((room) async {
        try {
          final previousRoom = Map<String, dynamic>.from(roomState);
          final previousOpen = openCard.value;

          roomState.value = room;
          log('room state $room');
          final rawJokerRank = room['joker_rank'];
          final jokerRank = rawJokerRank is int
              ? rawJokerRank
              : int.tryParse(rawJokerRank?.toString() ?? '');
          if (joker.value == null &&
              room['joker_card_id'] != null &&
              jokerRank != null) {
            joker.value = CardModel(
              id: room['joker_card_id'].toString(),
              suit: Suit.values.firstWhere(
                (e) =>
                    e.name ==
                    (room['joker_suit']?.toString().toLowerCase() ?? 'joker'),
                orElse: () => Suit.joker,
              ),
              rank: jokerRank,
              zone: room['joker_zone'] ?? 'joker_indicator',
            );
          }

          CardModel? nextOpenCard;
          final rawOpenRank = room['open_card_rank'];
          final openRank = rawOpenRank is int
              ? rawOpenRank
              : int.tryParse(rawOpenRank?.toString() ?? '');
          if (room['open_card_id'] != null && openRank != null) {
            nextOpenCard = CardModel(
              id: room['open_card_id'].toString(),
              suit: Suit.values.firstWhere(
                (e) =>
                    e.name ==
                    (room['open_card_suit']?.toString().toLowerCase() ?? ''),
                orElse: () => Suit.joker,
              ),
              rank: openRank,
              zone: 'discard_pile',
            );
            _setOpenCard(nextOpenCard);
          } else if (room['open_card_id'] == null) {
            _setOpenCard(null);
          }

          _detectOpponentFlightFromRoomState(
            previousRoom: previousRoom,
            nextRoom: room,
            previousOpenCard: previousOpen,
            nextOpenCard: nextOpenCard,
          );

          if (room['game_status'] == 'finished') {
            if (rankings.isEmpty && !_isFetchingRankings) {
              _isFetchingRankings = true;
              try {
                rankings.value = await _service.watchRankings(roomId);
              } finally {
                _isFetchingRankings = false;
              }
            }

            if (rankings.isNotEmpty && !_navigatedToRankings) {
              _navigatedToRankings = true;
              AppRoute.onlineRanking.go();
            }
            if (!_shownEndGameAd) {
              _shownEndGameAd = true;
              adsController.showInterstitialAd();
            }
            if (rankings.isNotEmpty) {
              _cancelSubscriptions();
            }
            log('rankings $rankings');
          }
        } catch (e, stackTrace) {
          log(
            'OnlineGameController.watchTableState listener failed: $e',
            stackTrace: stackTrace,
          );
        }
      }),
    );

    _subscriptions.add(
      _service.watchOpenCard(roomId).listen((card) {
        log('watch open card $card');
        _setOpenCard(card);
      }),
    );

    _syncUnlockedJoker();
    _refreshDrawPileCount();
    _startHeartbeat();
  }

  void _detectOpponentFlightFromRoomState({
    required Map<String, dynamic> previousRoom,
    required Map<String, dynamic> nextRoom,
    required CardModel? previousOpenCard,
    required CardModel? nextOpenCard,
  }) {
    if (previousRoom.isEmpty) return;

    final prevPlayerId = previousRoom['current_player_id']?.toString();
    final nextPlayerId = nextRoom['current_player_id']?.toString();
    final prevPhase = previousRoom['turn_phase']?.toString();
    final nextPhase = nextRoom['turn_phase']?.toString();
    final prevOpenId = previousRoom['open_card_id']?.toString();
    final nextOpenId = nextRoom['open_card_id']?.toString();

    if (nextPlayerId != null &&
        nextPlayerId == prevPlayerId &&
        !_isLocalPlayerId(nextPlayerId) &&
        prevPhase == 'must_draw' &&
        nextPhase == 'must_discard') {
      final seat = seatForPlayer(nextPlayerId);
      if (seat == null) return;

      final drewFromOpen = prevOpenId != null && prevOpenId != nextOpenId;
      if (drewFromOpen) {
        final key = 'draw:$nextPlayerId:$prevOpenId';
        if (_lastHandledOpponentEventKey == key) return;
        _lastHandledOpponentEventKey = key;
        _triggerFlight(
          CardFlight(
            type: CardAnimationType.drawFromOpen,
            seat: seat,
            playerId: nextPlayerId,
            cardId: prevOpenId,
            card: previousOpenCard,
          ),
        );
      } else {
        if (_lastAllCardsDeckDrawPlayerId == nextPlayerId) {
          _lastAllCardsDeckDrawPlayerId = null;
          return;
        }
        final rev = nextRoom['revision']?.toString() ?? '';
        final key = 'draw:$nextPlayerId:deck:$rev';
        if (_lastHandledOpponentEventKey == key) return;
        _lastHandledOpponentEventKey = key;
        _triggerFlight(
          CardFlight(
            type: CardAnimationType.drawFromDeck,
            seat: seat,
            playerId: nextPlayerId,
          ),
        );
      }
      return;
    }

    if (prevPlayerId != null &&
        !_isLocalPlayerId(prevPlayerId) &&
        prevPhase == 'must_discard' &&
        nextPhase == 'must_draw' &&
        nextOpenId != null &&
        nextOpenId != prevOpenId) {
      final seat = seatForPlayer(prevPlayerId);
      if (seat == null) return;

      final key = 'discard:$prevPlayerId:$nextOpenId';
      if (_lastHandledOpponentEventKey == key) return;
      _lastHandledOpponentEventKey = key;

      _lastSettledOpenCard = previousOpenCard;
      _triggerFlight(
        CardFlight(
          type: CardAnimationType.discard,
          seat: seat,
          playerId: prevPlayerId,
          cardId: nextOpenId,
          card: nextOpenCard,
        ),
      );
    }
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
        final seatsList = List<SeatPlayer?>.filled(
          rotated.length,
          null,
          growable: false,
        );
        seatsList[0] = SeatPlayer(
          seat: SeatPosition.bottom,
          player: rotated[0],
        );
        seatsList[1] = SeatPlayer(seat: SeatPosition.left, player: rotated[1]);
        seatsList[2] = SeatPlayer(seat: SeatPosition.top, player: rotated[2]);
        seatsList[3] = SeatPlayer(
          seat: SeatPosition.right,
          player: rotated[3],
        );
        for (var i = 4; i < rotated.length; i++) {
          seatsList[i] = SeatPlayer(
            seat: SeatPosition.top,
            player: rotated[i],
          );
        }
        return seatsList;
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

        _triggerFlight(
          CardFlight(
            type: CardAnimationType.drawFromOpen,
            seat: SeatPosition.bottom,
            playerId: snapshot.value.localPlayerId,
            cardId: card.id,
            card: card,
          ),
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
    final discardedCard = myHand.firstWhereOrNull((c) => c.id == cardId);
    final startOffset = resolveUserCardCenter(cardId);
    selectedCard.value = null;
    final discarded = await execute(
      () => _service.discardCard(roomId: roomId, cardId: cardId),
    );
    if (discarded != true) return;
    _triggerFlight(
      CardFlight(
        type: CardAnimationType.discard,
        seat: SeatPosition.bottom,
        playerId: snapshot.value.localPlayerId,
        cardId: cardId,
        card: discardedCard,
        startOffsetOverride: startOffset,
      ),
    );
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
        final drawnId = result['card_id']?.toString();
        final knownCard = drawnId == null
            ? null
            : (myHand.firstWhereOrNull((c) => c.id == drawnId) ??
                  allCards.firstWhereOrNull((c) => c.id == drawnId));

        _triggerFlight(
          CardFlight(
            type: CardAnimationType.drawFromDeck,
            seat: SeatPosition.bottom,
            playerId: snapshot.value.localPlayerId,
            cardId: drawnId,
            card: knownCard,
          ),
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

      joker.value ??=
          _service.lastUnlockedJoker ??
          allCards.firstWhereOrNull((c) => c.zone == 'joker_indicator') ??
          await _service.getRoomJoker(roomId: roomId);
    }
    return response ?? false;
  }

  Future<bool> endGame({required List<List<CardModel>> sets}) async {
    final response = await execute<bool>(() async {
      final List<List<int>> setsIds = [];
      for (int i = 0; i < sets.length; i++) {
        final List<int> ids = [];
        for (CardModel v in sets[i]) {
          ids.add(int.parse(v.id));
        }
        setsIds.add(ids);
      }
      log('declare ids $setsIds');
      return _service.declareEndGame(roomId: roomId, sets: setsIds);
    });

    log('resp $response');

    if (response == true) {
      isWinner.value = true;
      confettiController.play();
      return true;
    } else {
      return false;
    }
  }

  Future<void> leaveGame() async {
    final rawRevision = roomState['revision'];
    final expectedRevision = rawRevision is int
        ? rawRevision
        : int.tryParse(rawRevision?.toString() ?? '') ??
              snapshot.value.revision;
    if (!gameEnded && !Get.testMode) {
      await _service.leaveGame(
        roomId: roomId,
        expectedRevision: expectedRevision,
      );
    }
    clearData();
  }

  @override
  void onClose() {
    clearData();
    confettiController.dispose();
    super.onClose();
  }

  void _cancelSubscriptions() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  void clearData() {
    _cancelSubscriptions();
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
    _shownEndGameAd = false;
    _isFetchingRankings = false;
    drawPileCount.value = 52;
    cardFlight.value = null;
    suppressedHandCardId.value = null;
    suppressedOpenCardId.value = null;
    fallbackOpenCard = null;
    _lastSettledOpenCard = null;
    _previousCardsById.clear();
    _hasInitialRoomCardsSnapshot = false;
    _lastHandledOpponentEventKey = null;
    _lastAllCardsDeckDrawPlayerId = null;
    if (Get.isRegistered<RoomController>()) {
      Get.find<RoomController>().clearData();
    }
  }
}
