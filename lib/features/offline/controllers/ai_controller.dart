// features/offline/controllers/ai_controller.dart
import 'dart:math';

import 'package:card_game/features/offline/ai/ai_move.dart';
import 'package:card_game/features/offline/ai/ai_turn_decision_engine.dart';
import 'package:card_game/features/offline/ai/easy_ai_strategy.dart';
import 'package:card_game/features/offline/ai/hard_ai_strategy.dart';
import 'package:card_game/features/offline/ai/medium_ai_strategy.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/engine/ai_engine.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/models/ai_difficulty.dart';
import 'package:card_game/features/offline/models/card_rank.dart';
import 'package:card_game/features/offline/models/card_suit.dart';
import 'package:card_game/features/offline/models/player_model.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:get/get.dart';

class AIController extends GetxController {
  AIController({required GameEngine engine}) : _engine = engine;

  final GameEngine _engine;

  // Map strategies to engines
  final Map<AIDifficulty, AIEngine> _aiEngines = {
    AIDifficulty.easy: AIEngine(EasyAIStrategy()),
    AIDifficulty.medium: AIEngine(MediumAIStrategy()),
    AIDifficulty.hard: AIEngine(HardAIStrategy()),
  };

  final decisionEngine = const AITurnDecisionEngine();

  // Helper to refresh the UI via the GameController
  void _triggerRefresh() {
    if (Get.isRegistered<GameController>()) {
      Get.find<GameController>().refreshTable();
    }
  }

  Future<AIMove> playTurn(PlayerModel player) async {
    final difficulty = player.difficulty ?? AIDifficulty.medium;
    final aiEngine = _aiEngines[difficulty]!;
    final initialSessionId = Get.isRegistered<GameController>()
        ? Get.find<GameController>().gameSessionId
        : null;

    bool isStaleSession() =>
        !_engine.isStarted ||
        (initialSessionId != null &&
            Get.isRegistered<GameController>() &&
            Get.find<GameController>().gameSessionId != initialSessionId);

    // 1. Thinking Phase
    player.isThinking = true;
    _triggerRefresh();
    await Future.delayed(_thinkingDelay(difficulty));
    if (isStaleSession()) {
      player.isThinking = false;
      return AIMove(takeOpenCard: false, discardCard: moveFallback(player));
    }

    // 2. Decision Phase
    AIMove move = await aiEngine.playTurn(engine: _engine, player: player);
    if (isStaleSession()) {
      player.isThinking = false;
      return move;
    }

    // 3. Execution Phase: Draw
    final anim = Get.isRegistered<GameAnimationController>()
        ? Get.find<GameAnimationController>()
        : null;

    if (move.takeOpenCard) {
      final takenCard = _engine.takeForwardCard(playerSeat: player.seat);
      _triggerRefresh();
      if (anim != null && anim.hasFlightRunner) {
        await anim.playFlight(
          OfflineCardFlight(
            type: OfflineFlightType.drawFromOpen,
            seat: player.seat,
            card: takenCard,
          ),
        );
      }
    } else {
      _engine.drawFromDeck(playerSeat: player.seat);
      _triggerRefresh();
      if (anim != null && anim.hasFlightRunner) {
        await anim.playFlight(
          OfflineCardFlight(
            type: OfflineFlightType.drawFromDeck,
            seat: player.seat,
          ),
        );
      }

      if (isStaleSession()) {
        player.isThinking = false;
        return move;
      }

      final winningDiscard = decisionEngine.findWinningDiscard(
        hand: player.hand,
        joker: _engine.deckManager.hiddenJoker,
        isJokerUnlocked: player.jokerUnlocked.value,
      );
      final bool winAfterDeckDraw = winningDiscard != null;

      final List<PlayingCard> fourthCard = player.jokerUnlocked.value
          ? const []
          : decisionEngine.hasFourOfAKind(player.hand);

      final bool completesFour = fourthCard.isNotEmpty;

      if (winAfterDeckDraw) {
        move = AIMove(
          takeOpenCard: move.takeOpenCard,
          discardCard: winningDiscard,
          unlockJoker: move.unlockJoker || completesFour,
          declareWin: true,
          fourthCard: move.fourthCard.isNotEmpty ? move.fourthCard : fourthCard,
        );
      } else if (completesFour) {
        move = AIMove(
          takeOpenCard: move.takeOpenCard,
          discardCard: move.discardCard,
          unlockJoker: completesFour,
          declareWin: false,
          fourthCard: fourthCard,
        );
      }
    }

    _triggerRefresh();
    // Brief pause so human can see what card was drawn/taken
    await Future.delayed(
      Duration(milliseconds: anim != null && anim.hasFlightRunner ? 350 : 800),
    );
    if (isStaleSession()) {
      player.isThinking = false;
      return move;
    }

    // 4. Execution Phase: Pass
    final previousForward = _engine.deckManager.forwardCard;
    _engine.passCard(playerSeat: player.seat, card: move.discardCard);
    if (anim != null && anim.hasFlightRunner) {
      anim.fallbackOpenCard = previousForward;
      anim.suppressedOpenCardId.value = move.discardCard.id;
      _triggerRefresh();
      try {
        await anim.playFlight(
          OfflineCardFlight(
            type: OfflineFlightType.discard,
            seat: player.seat,
            card: move.discardCard,
          ),
        );
      } finally {
        if (anim.suppressedOpenCardId.value == move.discardCard.id) {
          anim.suppressedOpenCardId.value = null;
          anim.fallbackOpenCard = null;
        }
      }
    }

    player.isThinking = false;
    _triggerRefresh();
    return move;
  }

  PlayingCard moveFallback(PlayerModel player) => player.hand.isNotEmpty
      ? player.hand.first
      : const PlayingCard(
          id: 'fallback',
          suit: CardSuit.spades,
          rank: CardRank.ace,
          deckNumber: 1,
        );

  Duration _thinkingDelay(AIDifficulty difficulty) {
    final random = Random().nextInt(500);
    switch (difficulty) {
      case AIDifficulty.easy:
        return Duration(milliseconds: 1500 + random);
      case AIDifficulty.medium:
        return Duration(milliseconds: 1000 + random);
      case AIDifficulty.hard:
        return Duration(milliseconds: 500 + random);
    }
  }
}
