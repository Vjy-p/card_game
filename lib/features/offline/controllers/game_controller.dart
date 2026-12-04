import 'dart:developer';

import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/offline/ai/ai_move.dart';
import 'package:card_game/features/offline/controllers/ai_controller.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/engine/rule_engine.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/models/ai_difficulty.dart';
import 'package:card_game/features/offline/models/game_status.dart';
import 'package:card_game/features/offline/models/player_model.dart';
import 'package:card_game/features/offline/models/player_status.dart';
import 'package:card_game/features/offline/models/player_type.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:card_game/features/offline/models/table_view_state.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GameController extends GetxController {
  GameController({
    required GameEngine engine,
    AdsController? adsController,
    SupabaseClient? supabaseClient,
    this.autoInitialize = true,
  }) : _engine = engine,
       _adsController = adsController,
       _injectedSupabase = supabaseClient;

  final GameEngine _engine;
  final AdsController? _adsController;
  final SupabaseClient? _injectedSupabase;
  final bool autoInitialize;
  late final AIController _aiController;
  String gameSessionId = DateTime.now().microsecondsSinceEpoch.toString();
  String? _winnerId;
  AdsController get adsController =>
      _adsController ??
      (Get.isRegistered<AdsController>()
          ? Get.find<AdsController>()
          : Get.put(AdsController()));

  final Rx<TableViewState> _table = TableViewState.initial().obs;

  TableViewState get table => _table.value;

  SupabaseClient get supabase =>
      _injectedSupabase ?? Supabase.instance.client;

  final Rx<PlayingCard?> _selectedCard = Rx<PlayingCard?>(null);

  PlayingCard? get selectedCard => _selectedCard.value;
  PlayingCard? get openCard =>
      _engine.isStarted ? _engine.deckManager.openCard : null;

  ConfettiController confettiController = ConfettiController(
    duration: const Duration(seconds: 5),
  );

  static String _resolveUserName() {
    final name = CommonServices.getUserName().trim();
    return name.isEmpty ? 'You' : name;
  }

  List<PlayerModel> players = [
    PlayerModel(
      id: CommonServices.getUserId(),
      name: _resolveUserName(),
      seat: 0,
      type: PlayerType.human,
    ),
    PlayerModel(
      id: 'AI_1',
      name: 'Player 1',
      seat: 1,
      type: PlayerType.ai,
      difficulty: AIDifficulty.easy,
    ),
    PlayerModel(
      id: 'AI_2',
      name: 'Player 2',
      seat: 2,
      type: PlayerType.ai,
      difficulty: AIDifficulty.hard,
    ),
    PlayerModel(
      id: 'AI_3',
      name: 'Player 3',
      seat: 3,
      type: PlayerType.ai,
      difficulty: AIDifficulty.hard,
    ),
  ];
  List<PlayerModel> winners = [];
  //---------------------------------------------------------------------------
  // Lifecycle
  //---------------------------------------------------------------------------

  @override
  void onInit() {
    super.onInit();
    _aiController = AIController(engine: _engine);
    if (autoInitialize) {
      initializeGame();
    }
  }

  // void initializeGame() {

  //   _engine.startGame(players: players);
  //   refreshTable();
  // }

  Future<void> initializeGame() async {
    final session = DateTime.now().microsecondsSinceEpoch.toString();
    gameSessionId = session;
    final animController = Get.isRegistered<GameAnimationController>()
        ? Get.find<GameAnimationController>()
        : Get.put(GameAnimationController());

    // 1. This initializes the deck and fills player hands internally
    _engine.startGame(players: players);

    // 2. Capture the hands that were just dealt into a temporary Map
    final Map<int, List<PlayingCard>> capturedHands = {};
    for (var player in players) {
      capturedHands[player.seat] = List<PlayingCard>.from(player.hand);
      // 3. Clear the hands so they are empty for the animation
      player.hand.clear();
      player.fourthCard.clear();
      player.score = 0;
    }

    animController.startDealing();
    refreshTable();

    // 4. Staggered animation: Add cards round-by-round to reduce rebuild cycles from 52 to 13
    const int cardsPerPlayer = 13;
    for (int round = 0; round < cardsPerPlayer; round++) {
      if (gameSessionId != session) {
        animController.stopDealing();
        return;
      }
      for (int seat = 0; seat < players.length; seat++) {
        final card = capturedHands[seat]![round];
        players[seat].hand.add(card);
      }
      refreshTable();
      await Future.delayed(const Duration(milliseconds: 55));
    }

    if (gameSessionId != session) {
      animController.stopDealing();
      return;
    }
    animController.stopDealing();
    refreshTable();
    log('game initialised');
  }

  //---------------------------------------------------------------------------
  // Actions
  //---------------------------------------------------------------------------

  bool get _isDealing =>
      Get.isRegistered<GameAnimationController>() &&
      Get.find<GameAnimationController>().isDealing.value;

  bool get _isAnimating =>
      Get.isRegistered<GameAnimationController>() &&
      Get.find<GameAnimationController>().isAnimating.value;

  GameAnimationController? get _animController =>
      Get.isRegistered<GameAnimationController>()
      ? Get.find<GameAnimationController>()
      : null;

  void drawCard() {
    if (_isDealing || _isAnimating || !table.canDraw) return;

    try {
      final card = _engine.drawFromDeck(playerSeat: 0);
      _selectedCard.value = null;

      final anim = _animController;
      if (anim != null && anim.hasFlightRunner) {
        anim.suppressedHandCardId.value = card.id;
        anim
            .playFlight(
              OfflineCardFlight(
                type: OfflineFlightType.drawFromDeck,
                seat: 0,
                card: card,
              ),
            )
            .whenComplete(() {
              if (anim.suppressedHandCardId.value == card.id) {
                anim.suppressedHandCardId.value = null;
              }
            });
      }

      refreshTable();
    } catch (e) {
      refreshTable();
      log('Error Draw Card $e');
    }
  }

  void takeForwardCard() {
    if (_isDealing || _isAnimating || !table.canTakeForward) return;
    try {
      final card = _engine.takeForwardCard(playerSeat: 0);
      _selectedCard.value = null;

      final anim = _animController;
      if (anim != null && anim.hasFlightRunner) {
        anim.suppressedHandCardId.value = card.id;
        anim
            .playFlight(
              OfflineCardFlight(
                type: OfflineFlightType.drawFromOpen,
                seat: 0,
                card: card,
              ),
            )
            .whenComplete(() {
              if (anim.suppressedHandCardId.value == card.id) {
                anim.suppressedHandCardId.value = null;
              }
            });
      }

      refreshTable();
    } catch (e) {
      refreshTable();
      log('Error Forward Card $e');
    }
  }

  void passCard(PlayingCard card) {
    try {
      _engine.passCard(playerSeat: 0, card: card);

      refreshTable();
    } catch (e) {
      refreshTable();
      log('Error Pass Card $e');
    }
  }

  void sortCards() {
    try {
      final List<PlayingCard> cards = List.of(players[0].hand);

      cards.sort(
        (a, b) => a.rank.value == b.rank.value
            ? a.deckNumber.compareTo(b.deckNumber)
            : a.rank.value.compareTo(b.rank.value),
      );

      players[0].hand = List.from(cards);
      refreshTable();
    } catch (e) {
      refreshTable();
      log('Error Sort Cards $e');
    }
  }

  bool validate4thCards({required List<PlayingCard> cards}) {
    if (players.first.jokerUnlocked.value) return true;
    try {
      players.first.jokerUnlocked.value = RuleEngine().validate4thCard(
        cards: cards,
      );
      if (players.first.jokerUnlocked.value) {
        players.first.fourthCard = List.from(cards);
        _selectedCard.value = null;
      }
      sortCards();
      refreshTable();
      return players.first.jokerUnlocked.value;
    } catch (e) {
      refreshTable();
      log('Error Validate 4th Card $e');
      return false;
    }
  }

  bool validateEndGame({required List<List<PlayingCard>> sets}) {
    try {
      final bool value = RuleEngine().validateGame(
        sets: sets,
        joker: table.hiddenJoker!,
        isJokerUnlocked: players.first.jokerUnlocked.value,
      );

      if (value) {
        _winnerId = players.first.id;
        sortCards();
        _engine.endGame(players: players);
        for (int i = 0; i < players.length; i++) {
          final int score = RuleEngine().getScore(
            cards: players[i].hand,
            joker: table.hiddenJoker!,
            isJokerUnlocked: players[i].jokerUnlocked.value,
            fourthCards: players[i].fourthCard,
            isShowCalledPlayer: i == 0,
          );
          players[i].score = score;
          final List<PlayingCard> cards = List.of(players[i].hand);
          cards.sort(
            (a, b) => a.rank.value == b.rank.value
                ? a.deckNumber.compareTo(b.deckNumber)
                : a.rank.value.compareTo(b.rank.value),
          );
          players[i].hand = List.from(cards);
        }
        winners = List.from(players);
        winners.sort((a, b) => b.score.compareTo(a.score));
        log('winner ${winners.first.id} ${winners.first.name}');
        adsController.showInterstitialAd();
        confettiController.play();
        update();
        updateUserScore();
      }
      refreshTable();
      return value;
    } catch (e) {
      refreshTable();
      log('Error Validate Game Cards $e');
      return false;
    }
  }

  //---------------------------------------------------------------------------
  // UI Refresh
  //---------------------------------------------------------------------------

  void refreshTable() {
    if (!_engine.isStarted) return;
    final opponents = players
        .where((e) => e.seat != 0)
        .map(
          (e) => PlayerStatus(
            id: e.id,
            seat: e.seat,
            name: e.name,
            type: e.type,
            difficulty: e.difficulty,
            cardCount: e.hand.length,
            isCurrentTurn: _engine.turnManager.currentPlayer == e.seat,
            isThinking: e.isThinking,
            hasWon: e.id == _winnerId,
            score: e.score,
            isJokerUnlocked: e.jokerUnlocked.value,
          ),
        )
        .toList();
    ActionState actionState;

    if (_engine.turnManager.isFinished) {
      actionState = ActionState.gameFinished;
    } else if (_engine.turnManager.currentPlayer != 0) {
      actionState = ActionState.opponentTurn;
    } else if (_engine.turnManager.waitingForDraw) {
      actionState = ActionState.waitingToDraw;
    } else {
      actionState = ActionState.waitingToDiscard;
    }
    _table.value = TableViewState(
      forwardCard: _engine.deckManager.forwardCard,
      remainingCards: _engine.deckManager.closedDeckCount,
      myCards: List.of(players[0].hand),
      opponents: opponents,
      actionState: actionState,
      selectedCard: _selectedCard.value,
      hiddenJoker: _engine.state.hiddenJoker,
      openCard: _engine.deckManager.openCard,
    );

    update();
  }

  void selectCard(PlayingCard card) {
    try {
      // if (table.actionState != ActionState.waitingToDiscard) {
      //   return;
      // }

      if (_selectedCard.value == card) {
        _selectedCard.value = null;
      } else {
        _selectedCard.value = card;
      }

      refreshTable();
      log('selected card $_selectedCard');
    } catch (e) {
      refreshTable();
      log('Error Select Card $e');
    }
  }

  void clearSelection() {
    if (_selectedCard.value == null) return;
    _selectedCard.value = null;
    refreshTable();
  }

  Future<void> passSelectedCard() async {
    if (_isDealing ||
        _isAnimating ||
        !table.canDiscard ||
        _selectedCard.value == null) {
      return;
    }
    final session = gameSessionId;
    try {
      final cardToPass = _selectedCard.value!;
      final previousForward = _engine.deckManager.forwardCard;
      final anim = _animController;
      final startOffset = anim?.resolveUserCardCenter(
        cardId: cardToPass.id,
        cards: table.myCards,
        isSelected: true,
      );

      _engine.passCard(playerSeat: 0, card: cardToPass);
      _selectedCard.value = null;

      if (anim != null && anim.hasFlightRunner) {
        anim.fallbackOpenCard = previousForward;
        anim.suppressedOpenCardId.value = cardToPass.id;
        refreshTable();
        try {
          await anim.playFlight(
            OfflineCardFlight(
              type: OfflineFlightType.discard,
              seat: 0,
              card: cardToPass,
              startOffsetOverride: startOffset,
            ),
          );
        } finally {
          if (anim.suppressedOpenCardId.value == cardToPass.id) {
            anim.suppressedOpenCardId.value = null;
            anim.fallbackOpenCard = null;
          }
        }
        if (session != gameSessionId || !_engine.isStarted) return;
        refreshTable();
      } else {
        refreshTable();
      }

      await _playOpponentTurns();
    } catch (e) {
      refreshTable();
      log('Error Pass Selected Card $e');
    }
  }

  Future<void> _playOpponentTurns() async {
    final session = gameSessionId;

    try {
      while (_engine.turnManager.currentPlayer != 0 &&
          !_engine.turnManager.isFinished) {
        if (session != gameSessionId || !_engine.isStarted) {
          return;
        }

        final int currentAiSeat = _engine.turnManager.currentPlayer;
        final PlayerModel aiPlayer = players[currentAiSeat];

        // 1. Tell AI to play its turn and GET the move it made
        final AIMove move;
        try {
          move = await _aiController.playTurn(aiPlayer);
        } catch (e, stackTree) {
          aiPlayer.isThinking = false;
          log('Error AI turn $e $stackTree');
          if (session != gameSessionId || !_engine.isStarted) return;
          if (_engine.deckManager.closedDeckCount == 0 &&
              _engine.deckManager.passedHistoryCount == 0 &&
              _engine.deckManager.forwardCard == null) {
            _processGameOver(null);
            return;
          }
          _engine.timeout();
          refreshTable();
          continue;
        }

        if (session != gameSessionId ||
            !_engine.isStarted ||
            _engine.state.status != GameStatus.playing) {
          return;
        }

        // 2. CHECK FOR WIN
        // Use the 'move' returned by the AI Controller
        if (move.declareWin) {
          _processGameOver(aiPlayer);
          return; // Stop the loop, game is over
        }

        if (move.unlockJoker) {
          final int index = players.indexWhere((e) => e.id == aiPlayer.id);
          if (index != -1) {
            players[index].jokerUnlocked.value = true;
            players[index].fourthCard = List.from(move.fourthCard);
          }
        }

        // Small delay for realism
        await Future.delayed(const Duration(milliseconds: 300));
        if (session != gameSessionId || !_engine.isStarted) {
          return;
        }

        refreshTable();
      }
    } catch (e, stackTree) {
      refreshTable();
      log('Error Opponent Turn $e $stackTree');
    }
  }

  void _processGameOver(PlayerModel? winner) {
    try {
      _winnerId = winner?.id;
      // 2. Set engine to finished
      _engine.endGame(players: players);

      // 3. Calculate scores for EVERYONE
      for (var p in players) {
        final int score = RuleEngine().getScore(
          cards: p.hand,
          joker: table.hiddenJoker!,
          isJokerUnlocked: p.jokerUnlocked.value,
          fourthCards: p.fourthCard,
          isShowCalledPlayer: winner != null && p.id == winner.id,
        );
        p.score = score;

        // Sort hand for display
        p.hand.sort(
          (a, b) => a.rank.value == b.rank.value
              ? a.deckNumber.compareTo(b.deckNumber)
              : a.rank.value.compareTo(b.rank.value),
        );
      }

      // 4. Sort player list by score to show ranking
      winners = List.from(players);
      winners.sort((a, b) => b.score.compareTo(a.score));

      log('Game Over! Winner: ${winner?.name ?? 'Deck Exhausted'}');
      adsController.showInterstitialAd();
      updateUserScore();
      // confettiController.play();
      refreshTable();
      update(); // Trigger UI refresh
    } catch (e) {
      refreshTable();
      log('Error Game over $e');
    }
  }

  Future<void> restart() async {
    clearData();
    await initializeGame();
    refreshTable();
  }

  Future updateUserScore() async {
    if (_injectedSupabase == null && Get.testMode) return;
    try {
      final userID = CommonServices.getUserId();

      final int index = winners.indexWhere((e) => e.id == userID);

      if (index != -1) {
        final resp = await supabase.rpc(
          'update_ai_game_statistics',
          params: {
            'p_player_score': winners[index].score,
            'p_player_rank': index + 1,
          },
        );
        log('user update $resp');
      }
    } catch (e, stackTrace) {
      log('GameController.updateUserScore failed: $e', stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    clearData();
    confettiController.dispose();
    super.onClose();
  }

  void clearData() {
    try {
      gameSessionId = '';
      _winnerId = null;
      confettiController.stop();
      _animController?.reset();

      players = [
        PlayerModel(
          id: CommonServices.getUserId(),
          name: _resolveUserName(),
          seat: 0,
          type: PlayerType.human,
        ),
        PlayerModel(
          id: 'AI_1',
          name: 'Player 1',
          seat: 1,
          type: PlayerType.ai,
          difficulty: AIDifficulty.easy,
        ),
        PlayerModel(
          id: 'AI_2',
          name: 'Player 2',
          seat: 2,
          type: PlayerType.ai,
          difficulty: AIDifficulty.hard,
        ),
        PlayerModel(
          id: 'AI_3',
          name: 'Player 3',
          seat: 3,
          type: PlayerType.ai,
          difficulty: AIDifficulty.hard,
        ),
      ];
      winners.clear();
      _engine.reset();
      _table.refresh();

      _selectedCard.value = null;
      // refreshTable();
      // final opponents = players
      //     .where((e) => e.seat != 0)
      //     .map(
      //       (e) => PlayerStatus(
      //         id: e.id,
      //         seat: e.seat,
      //         name: e.name,
      //         type: e.type,
      //         difficulty: e.difficulty,
      //         cardCount: e.hand.length,
      //         isCurrentTurn: _engine.turnManager.currentPlayer == e.seat,
      //         isThinking: false,
      //         hasWon: false,
      //         score: e.score,
      //         isJokerUnlocked: e.jokerUnlocked.value,
      //       ),
      //     )
      //     .toList();
      // _table.value = TableViewState(
      //   forwardCard: null,
      //   hiddenJoker: null,
      //   openCard: null,
      //   remainingCards: 0,
      //   opponents: [],
      //   myCards: [],
      //   actionState: ActionState.waitingToDraw,
      //   selectedCard: null,
      // );

      _table.refresh();
    } catch (e) {
      // refreshTable();
      log('Clear Data $e');
    }
  }
}
