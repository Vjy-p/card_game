import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_config.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/models/card_rank.dart';
import 'package:card_game/features/offline/models/card_suit.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAdsController extends AdsController {
  int shownCount = 0;

  @override
  void loadInterstitialAd() {}

  @override
  void showInterstitialAd() {
    shownCount++;
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
    CommonServices.setMockStorage({'userId': 'u_1', 'userName': 'Taylor'});
    Get.put<AdsController>(_FakeAdsController());
    Get.put<GameAnimationController>(GameAnimationController());
  });

  tearDown(() {
    CommonServices.setMockStorage();
    Get.reset();
  });

  test('initializeGame deals 13 cards to all players and stops dealing', () async {
    final controller = GameController(engine: GameEngine(config: const GameConfig()));
    await controller.initializeGame();

    expect(controller.table.actionState, ActionState.waitingToDraw);
    expect(controller.table.myCards.length, 13);
    expect(controller.players[0].name, 'Taylor');
    expect(Get.find<GameAnimationController>().isDealing.value, isFalse);
  });

  test('drawCard transitions to waitingToDiscard and guards passSelectedCard', () async {
    final controller = GameController(engine: GameEngine(config: const GameConfig()));
    await controller.initializeGame();

    final firstCard = controller.table.myCards.first;
    controller.selectCard(firstCard);
    expect(controller.selectedCard?.id, firstCard.id);

    // Cannot pass before drawing
    await controller.passSelectedCard();
    expect(controller.table.myCards.length, 13);
    expect(controller.table.actionState, ActionState.waitingToDraw);

    // Draw clears selection and moves to waitingToDiscard
    controller.drawCard();
    expect(controller.table.myCards.length, 14);
    expect(controller.table.actionState, ActionState.waitingToDiscard);
    expect(controller.selectedCard, isNull);

    // Selecting again toggles off on second tap
    final card = controller.table.myCards.first;
    controller.selectCard(card);
    expect(controller.selectedCard?.id, card.id);
    controller.selectCard(card);
    expect(controller.selectedCard, isNull);
  });

  test('validate4thCards unlocks joker only for 4 matching ranks', () async {
    final controller = GameController(engine: GameEngine(config: const GameConfig()));
    await controller.initializeGame();

    const invalid = [
      PlayingCard(id: '1', suit: CardSuit.clubs, rank: CardRank.two, deckNumber: 1),
      PlayingCard(id: '2', suit: CardSuit.hearts, rank: CardRank.three, deckNumber: 1),
      PlayingCard(id: '3', suit: CardSuit.spades, rank: CardRank.four, deckNumber: 1),
      PlayingCard(id: '4', suit: CardSuit.diamonds, rank: CardRank.five, deckNumber: 1),
    ];
    expect(controller.validate4thCards(cards: invalid), isFalse);
    expect(controller.players.first.jokerUnlocked.value, isFalse);

    const valid = [
      PlayingCard(id: 'a1', suit: CardSuit.clubs, rank: CardRank.king, deckNumber: 1),
      PlayingCard(id: 'a2', suit: CardSuit.hearts, rank: CardRank.king, deckNumber: 1),
      PlayingCard(id: 'a3', suit: CardSuit.spades, rank: CardRank.king, deckNumber: 1),
      PlayingCard(id: 'a4', suit: CardSuit.diamonds, rank: CardRank.king, deckNumber: 1),
    ];
    expect(controller.validate4thCards(cards: valid), isTrue);
    expect(controller.players.first.jokerUnlocked.value, isTrue);
    expect(controller.players.first.fourthCard.length, 4);
  });

  test('validateEndGame populates sorted winners and finishes game', () async {
    final controller = GameController(engine: GameEngine(config: const GameConfig()));
    await controller.initializeGame();

    final validSets = [
      const [
        PlayingCard(id: 's1_1', suit: CardSuit.clubs, rank: CardRank.two, deckNumber: 1),
        PlayingCard(id: 's1_2', suit: CardSuit.hearts, rank: CardRank.two, deckNumber: 1),
        PlayingCard(id: 's1_3', suit: CardSuit.spades, rank: CardRank.two, deckNumber: 1),
      ],
      const [
        PlayingCard(id: 's2_1', suit: CardSuit.clubs, rank: CardRank.five, deckNumber: 1),
        PlayingCard(id: 's2_2', suit: CardSuit.hearts, rank: CardRank.five, deckNumber: 1),
        PlayingCard(id: 's2_3', suit: CardSuit.spades, rank: CardRank.five, deckNumber: 1),
      ],
      const [
        PlayingCard(id: 's3_1', suit: CardSuit.clubs, rank: CardRank.nine, deckNumber: 1),
        PlayingCard(id: 's3_2', suit: CardSuit.hearts, rank: CardRank.nine, deckNumber: 1),
        PlayingCard(id: 's3_3', suit: CardSuit.spades, rank: CardRank.nine, deckNumber: 1),
      ],
      const [
        PlayingCard(id: 's4_1', suit: CardSuit.clubs, rank: CardRank.queen, deckNumber: 1),
        PlayingCard(id: 's4_2', suit: CardSuit.hearts, rank: CardRank.queen, deckNumber: 1),
        PlayingCard(id: 's4_3', suit: CardSuit.spades, rank: CardRank.queen, deckNumber: 1),
        PlayingCard(id: 's4_4', suit: CardSuit.diamonds, rank: CardRank.queen, deckNumber: 1),
      ],
    ];

    final won = controller.validateEndGame(sets: validSets);
    expect(won, isTrue);
    expect(controller.table.actionState, ActionState.gameFinished);
    expect(controller.winners.length, 4);
    expect(
      controller.winners.first.score >= controller.winners.last.score,
      isTrue,
    );
  });

  test(
    'records local draw, open-pick, discard and AI opponent pick/discard flights',
    () async {
      final anim = Get.find<GameAnimationController>();
      final flights = <OfflineCardFlight>[];
      Future<void> runner(OfflineCardFlight flight) async {
        flights.add(flight);
      }
      anim.attachFlightRunner(runner);

      final controller = Get.put(
        GameController(
          engine: GameEngine(config: const GameConfig()),
          autoInitialize: false,
        ),
      );
      await controller.initializeGame();

      // Local draw from deck.
      controller.drawCard();
      await Future<void>.delayed(Duration.zero);
      expect(flights.length, 1);
      expect(flights.last.type, OfflineFlightType.drawFromDeck);
      expect(flights.last.seat, 0);

      // Local discard triggers user discard flight + AI opponent flights.
      controller.selectCard(controller.table.myCards.first);
      await controller.passSelectedCard();

      // Discard flight for seat 0 + draw & discard flights for AI seats 1, 2, 3.
      final userDiscard = flights.where(
        (f) => f.seat == 0 && f.type == OfflineFlightType.discard,
      );
      expect(userDiscard.length, 1);

      for (final seat in [1, 2, 3]) {
        final seatDraws = flights.where(
          (f) =>
              f.seat == seat &&
              (f.type == OfflineFlightType.drawFromDeck ||
                  f.type == OfflineFlightType.drawFromOpen),
        );
        final seatDiscards = flights.where(
          (f) => f.seat == seat && f.type == OfflineFlightType.discard,
        );
        expect(seatDraws.length, 1);
        expect(seatDiscards.length, 1);
      }

      // Next turn: local user picks from open pile.
      controller.takeForwardCard();
      expect(flights.last.type, OfflineFlightType.drawFromOpen);
      expect(flights.last.seat, 0);

      anim.detachFlightRunner(runner);
    },
  );
}
