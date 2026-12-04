import 'package:card_game/features/offline/ai/ai_decision_factors.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/engine/rule_engine.dart';
import 'package:card_game/features/offline/models/card_rank.dart';
import 'package:card_game/features/offline/models/player_model.dart';
import 'package:card_game/features/offline/models/playing_card.dart';

/// Central AI Turn Decision Engine that analyzes game state and provides strategic decisions
class AITurnDecisionEngine {
  const AITurnDecisionEngine();

  List<List<PlayingCard>>? _buildWinningSets13({
    required List<PlayingCard> cards13,
    required PlayingCard joker,
    required bool isJokerUnlocked,
  }) {
    if (cards13.length != 13) return null;

    final List<PlayingCard> jokers = isJokerUnlocked
        ? cards13.where((c) => c.rank == joker.rank).toList()
        : const <PlayingCard>[];
    final List<PlayingCard> naturals = isJokerUnlocked
        ? cards13.where((c) => c.rank != joker.rank).toList()
        : List<PlayingCard>.from(cards13);

    final Map<CardRank, List<PlayingCard>> groups = {};
    for (final card in naturals) {
      groups.putIfAbsent(card.rank, () => []).add(card);
    }

    // Break large natural rank groups (> 4, possible with 2+ decks) into 3/4-sized chunks.
    final List<List<PlayingCard>> sets = [];
    final List<List<PlayingCard>> incomplete = [];
    for (final group in groups.values) {
      var remaining = group.length;
      var offset = 0;
      while (remaining >= 6) {
        sets.add(group.sublist(offset, offset + 3));
        offset += 3;
        remaining -= 3;
      }
      if (remaining == 5) {
        sets.add(group.sublist(offset, offset + 3));
        incomplete.add(group.sublist(offset + 3, offset + 5));
      } else if (remaining == 3 || remaining == 4) {
        sets.add(group.sublist(offset, offset + remaining));
      } else if (remaining > 0) {
        incomplete.add(group.sublist(offset, offset + remaining));
      }
    }

    var jokerIndex = 0;
    for (final partial in incomplete) {
      final needed = 3 - partial.length;
      if (jokerIndex + needed > jokers.length) return null;
      sets.add([...partial, ...jokers.sublist(jokerIndex, jokerIndex + needed)]);
      jokerIndex += needed;
    }

    // Use remaining jokers to expand a 3-card set to 4 or form a pure joker set.
    var jokersLeft = jokers.length - jokerIndex;
    while (jokersLeft >= 3 && sets.length < 4) {
      final take = (jokersLeft == 4 && !sets.any((s) => s.length == 4)) ? 4 : 3;
      sets.add(jokers.sublist(jokerIndex, jokerIndex + take));
      jokerIndex += take;
      jokersLeft -= take;
    }

    if (jokersLeft == 1) {
      final idx3 = sets.indexWhere((s) => s.length == 3);
      if (idx3 == -1) return null;
      sets[idx3] = [...sets[idx3], jokers[jokerIndex]];
      jokerIndex++;
      jokersLeft = 0;
    }

    if (jokersLeft != 0 || sets.length != 4) return null;
    return RuleEngine().validateGame(
          sets: sets,
          joker: joker,
          isJokerUnlocked: isJokerUnlocked,
        )
        ? sets
        : null;
  }

  PlayingCard? findWinningDiscard({
    required List<PlayingCard> hand,
    required PlayingCard? joker,
    required bool isJokerUnlocked,
  }) {
    if (joker == null || hand.length != 14) return null;
    for (int i = 0; i < hand.length; i++) {
      final candidate = hand[i];
      final remaining = [...hand.sublist(0, i), ...hand.sublist(i + 1)];
      if (_buildWinningSets13(
            cards13: remaining,
            joker: joker,
            isJokerUnlocked: isJokerUnlocked,
          ) !=
          null) {
        return candidate;
      }
    }
    return null;
  }

  bool canDeclareWin({
    required List<PlayingCard> hand,
    required PlayingCard? joker,
    required bool isJokerUnlocked,
  }) {
    if (hand.isEmpty || joker == null) return false;
    if (hand.length == 13) {
      return _buildWinningSets13(
            cards13: hand,
            joker: joker,
            isJokerUnlocked: isJokerUnlocked,
          ) !=
          null;
    }
    if (hand.length == 14) {
      return findWinningDiscard(
            hand: hand,
            joker: joker,
            isJokerUnlocked: isJokerUnlocked,
          ) !=
          null;
    }
    return false;
  }

  List<PlayingCard> hasFourOfAKind(List<PlayingCard> hand) {
    final Map<CardRank, List<PlayingCard>> groups = {};

    for (var card in hand) {
      groups.putIfAbsent(card.rank, () => []).add(card);
    }

    for (var set in groups.values) {
      if (set.length >= 4) {
        final candidate = set.sublist(0, 4);
        if (RuleEngine().validate4thCard(cards: candidate)) {
          return candidate;
        }
      }
    }
    return [];
  }

  /// Builds complete turn decision context from game state
  TurnDecisionContext buildTurnContext({
    required GameEngine engine,
    required PlayerModel player,
    required List<PlayingCard> hand,
  }) {
    // Build hand analysis
    final handAnalysis = _analyzeHand(hand, engine);

    // Build board state analysis
    final boardState = _analyzeBoardState(engine, player);

    // Build opponent analyses
    final opponents = engine.state.players
        .where((p) => p.seat != player.seat)
        .map((p) => _analyzeOpponent(p, engine))
        .toList();

    return TurnDecisionContext(
      handAnalysis: handAnalysis,
      boardState: boardState,
      opponentAnalyses: opponents,
      jokerRank: player.jokerUnlocked.value
          ? (engine.state.hiddenJoker?.rank.toString() ?? 'unknown')
          : 'unknown',
      jokerUnlocked: player.jokerUnlocked.value,
      visibleCards: [
        if (engine.deckManager.forwardCard != null)
          engine.deckManager.forwardCard!,
      ],
    );
  }

  /// Analyzes player's hand for patterns and potential
  HandAnalysis _analyzeHand(List<PlayingCard> hand, GameEngine engine) {
    final rankFrequency = <String, int>{};
    final pairedCards = <String, int>{};

    for (final card in hand) {
      final rankStr = card.rank.toString();
      rankFrequency[rankStr] = (rankFrequency[rankStr] ?? 0) + 1;
    }

    for (final entry in rankFrequency.entries) {
      if (entry.value >= 2) {
        pairedCards[entry.key] = entry.value;
      }
    }

    return HandAnalysis(
      handSize: hand.length,
      rankFrequency: rankFrequency,
      pairedCards: pairedCards,
      singleCards: rankFrequency.values.where((count) => count == 1).length,
      sequencePotential: _calculateSequencePotential(hand),
      setPotential: pairedCards.values.fold(0, (sum, count) => sum + count),
    );
  }

  /// Analyzes current board state
  BoardStateAnalysis _analyzeBoardState(GameEngine engine, PlayerModel player) {
    final players = engine.state.players;
    final playerHandSizes = <int, int>{};

    for (final p in players) {
      playerHandSizes[p.seat] = p.hand.length;
    }

    return BoardStateAnalysis(
      deckSize: engine.deckManager.closedDeckCount,
      openPileSize: engine.deckManager.passedHistoryCount,
      openCard: engine.deckManager.forwardCard,
      playerCount: players.length,
      turnNumber: engine.turnManager.turnNumber,
      playerHandSizes: playerHandSizes,
    );
  }

  /// Analyzes opponent characteristics and threat level
  OpponentAnalysis _analyzeOpponent(PlayerModel opponent, GameEngine engine) {
    final threatLevel = _calculateThreatLevel(opponent, engine);

    return OpponentAnalysis(
      seat: opponent.seat,
      name: opponent.name,
      estimatedHandSize: opponent.hand.length,
      discardedCards: [], // Would be populated from AIMemory
      estimatedCards: [], // Cards likely in opponent's hand
      threatLevel: threatLevel,
    );
  }

  /// Calculates threat level for an opponent (0.0 to 1.0)
  /// Considers hand size relative to average and opponent seat position
  double _calculateThreatLevel(PlayerModel opponent, GameEngine engine) {
    final handSize = opponent.hand.length;
    final totalHands = engine.state.players.length;
    if (totalHands < 2) return 0.5;
    final avgHandSize =
        engine.state.players.fold<int>(0, (sum, p) => sum + p.hand.length) ~/
        totalHands;

    double threatScore = 0.5; // Base threat level

    // Hand size factor: being ahead increases threat
    if (handSize < avgHandSize) {
      threatScore += 0.3; // Opponent is ahead - significantly higher threat
    } else if (handSize > avgHandSize) {
      threatScore -= 0.3; // Opponent is behind - lower threat
    }

    // Seat position factor: closer to current turn = more immediate threat
    final currentPlayerSeat = engine.state.currentTurn;
    final seatDistance = (opponent.seat - currentPlayerSeat).abs();
    final halfPlayers = (totalHands ~/ 2).clamp(1, totalHands);
    final minDistance = seatDistance.clamp(1, halfPlayers);
    final normalizedDistance = minDistance / halfPlayers;

    // Closer opponents are more threatening (less time to prepare)
    threatScore += (1.0 - normalizedDistance) * 0.2;

    return threatScore.clamp(0.0, 1.0);
  }

  /// Calculates potential for sequences in hand
  int _calculateSequencePotential(List<PlayingCard> hand) {
    if (hand.isEmpty) return 0;

    final ranks = hand.map((card) => card.rank.value).toList()..sort();
    int maxSequence = 1;
    int currentSequence = 1;

    for (int i = 1; i < ranks.length; i++) {
      if (ranks[i] == ranks[i - 1] + 1) {
        currentSequence++;
        if (currentSequence > maxSequence) {
          maxSequence = currentSequence;
        }
      } else if (ranks[i] != ranks[i - 1]) {
        currentSequence = 1;
      }
    }

    return maxSequence;
  }

  /// Evaluates draw action based on context
  DrawDecisionFactors evaluateDrawAction({
    required TurnDecisionContext context,
    required bool isDifficult,
  }) {
    if (context.boardState.openCard == null) {
      return const DrawDecisionFactors(
        shouldTakeOpen: false,
        confidence: 0.9,
        reason: 'No open card available',
      );
    }

    final openCard = context.boardState.openCard!;
    final jokerRank = context.jokerRank;

    // Check if it's a joker
    final isJoker = openCard.rank.toString() == jokerRank;
    if (isJoker) {
      return const DrawDecisionFactors(
        shouldTakeOpen: true,
        confidence: 1.0,
        reason: 'Open card is joker',
        riskLevel: 0.0,
      );
    }

    // Check if it forms a pair/set (avoid taking a 5th copy of an already-full 4-of-a-kind)
    final matchingCards =
        context.handAnalysis.rankFrequency[openCard.rank.toString()] ?? 0;
    final formsSet = matchingCards > 0 && matchingCards < 4;

    if (formsSet) {
      final confidence =
          (matchingCards / 4) * 0.9 + 0.1; // Scale by how many matches
      return DrawDecisionFactors(
        shouldTakeOpen: true,
        confidence: confidence,
        reason: 'Card forms pair ($matchingCards matches)',
        riskLevel: 0.1,
      );
    }

    // Default to draw from deck
    return const DrawDecisionFactors(
      shouldTakeOpen: false,
      confidence: 0.8,
      reason: 'No strategic benefit to open card',
      riskLevel: 0.2,
    );
  }

  /// Scores a card for discard action
  double scoreCardForDiscard({
    required PlayingCard card,
    required TurnDecisionContext context,
  }) {
    // Never discard jokers
    if (context.jokerUnlocked && card.rank.toString() == context.jokerRank) {
      return 1000.0; // Highest score = keep
    }

    final rankStr = card.rank.toString();
    final frequency = context.handAnalysis.rankFrequency[rankStr] ?? 0;

    // Score based on how many of this rank we have
    switch (frequency) {
      case 4:
        return 100.0; // Keep - full set
      case 3:
        return 90.0; // Keep - close to full set
      case 2:
        return 70.0; // Keep - pair
      default:
        return 10.0; // Low priority - single card
    }
  }

  List<PlayingCard> getLockedCards(
    List<PlayingCard> hand,
    TurnDecisionContext context,
  ) {
    final List<PlayingCard> locked = [];

    // 1. Identify 4-of-a-kind sets
    final Map<String, List<PlayingCard>> groups = {};
    for (var card in hand) {
      final rankStr = card.rank.toString();
      groups.putIfAbsent(rankStr, () => []).add(card);
    }

    for (var group in groups.values) {
      if (group.length >= 4) {
        final candidate = group.sublist(0, 4);
        if (RuleEngine().validate4thCard(cards: candidate)) {
          locked.addAll(candidate);
        }
      }
    }

    // 2. Identify the Joker
    for (var card in hand) {
      if (context.jokerUnlocked && card.rank.toString() == context.jokerRank) {
        locked.add(card);
      }
    }

    return locked;
  }

  /// Recommends best discard from hand
  PlayingCard recommendDiscard({
    required List<PlayingCard> hand,
    required TurnDecisionContext context,
  }) {
    final lockedCards = getLockedCards(hand, context);
    final eligibleCandidates = hand
        .where((card) => !lockedCards.contains(card))
        .toList();

    final activeList = eligibleCandidates.isEmpty ? hand : eligibleCandidates;

    PlayingCard? bestDiscard;
    var lowestScore = 999999.0;

    for (final card in activeList) {
      final score = scoreCardForDiscard(card: card, context: context);

      if (score < lowestScore) {
        lowestScore = score;
        bestDiscard = card;
      }
    }

    return bestDiscard ?? hand.first;
  }
}
