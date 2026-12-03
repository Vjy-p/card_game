import 'package:card_game/features/offline/controllers/game_config.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/models/game_status.dart';
import 'package:card_game/features/offline/models/player_model.dart';
import 'package:card_game/features/offline/models/player_type.dart';
import 'package:flutter_test/flutter_test.dart';

List<PlayerModel> _makePlayers(int count) {
  return List.generate(
    count,
    (index) => PlayerModel(
      id: 'p_$index',
      name: 'Player $index',
      seat: index,
      type: index == 0 ? PlayerType.human : PlayerType.ai,
    ),
  );
}

void main() {
  group('GameEngine', () {
    test('startGame validates min and max players', () {
      final engine = GameEngine(config: const GameConfig());

      expect(
        () => engine.startGame(players: _makePlayers(1)),
        throwsStateError,
      );
      expect(
        () => engine.startGame(players: _makePlayers(11)),
        throwsStateError,
      );
    });

    test('startGame deals 13 cards per player and reveals initial state', () {
      final engine = GameEngine(config: const GameConfig());
      final players = _makePlayers(4);

      engine.startGame(players: players);

      expect(engine.isStarted, isTrue);
      expect(engine.state.status, GameStatus.playing);
      expect(engine.state.currentTurn, 0);
      expect(engine.state.forwardCard, isNotNull);
      expect(engine.state.hiddenJoker, isNotNull);
      for (final player in players) {
        expect(player.hand.length, 13);
        expect(player.jokerUnlocked.value, isFalse);
      }
    });

    test('drawFromDeck, passCard, and takeForwardCard enforce turn lifecycle', () {
      final engine = GameEngine(config: const GameConfig());
      final players = _makePlayers(4);
      engine.startGame(players: players);

      // Seat 1 cannot draw on seat 0's turn
      expect(() => engine.drawFromDeck(playerSeat: 1), throwsStateError);

      // Seat 0 draws from deck -> 14 cards
      final drawn = engine.drawFromDeck(playerSeat: 0);
      expect(players[0].hand.length, 14);
      expect(players[0].hand.contains(drawn), isTrue);

      // Cannot draw twice in same turn
      expect(() => engine.drawFromDeck(playerSeat: 0), throwsStateError);

      // Pass a card -> back to 13 cards, becomes forwardCard, turn advances to seat 1
      final cardToPass = players[0].hand.first;
      engine.passCard(playerSeat: 0, card: cardToPass);
      expect(players[0].hand.length, 13);
      expect(engine.state.forwardCard?.id, cardToPass.id);
      expect(engine.state.currentTurn, 1);

      // Seat 1 takes forward card -> 14 cards, forwardCard cleared
      final taken = engine.takeForwardCard(playerSeat: 1);
      expect(taken.id, cardToPass.id);
      expect(players[1].hand.length, 14);
      expect(engine.state.forwardCard, isNull);
    });

    test('endGame marks finished and reset clears started flag', () {
      final engine = GameEngine(config: const GameConfig());
      final players = _makePlayers(4);
      engine.startGame(players: players);

      engine.endGame(players: players);
      expect(engine.state.status, GameStatus.finished);
      expect(engine.state.forwardCard, isNull);

      engine.reset();
      expect(engine.isStarted, isFalse);
      expect(() => engine.drawFromDeck(playerSeat: 0), throwsStateError);
    });
  });
}
