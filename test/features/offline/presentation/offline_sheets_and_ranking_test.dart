import 'package:card_game/core/router/app_material_app.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_config.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/models/card_rank.dart';
import 'package:card_game/features/offline/models/card_suit.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:card_game/features/offline/presentation/screens/ranking_screen.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/declare_card_sheet.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/fourth_card_bottom_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAdsController extends AdsController {
  @override
  void loadInterstitialAd() {}

  @override
  void showInterstitialAd() {}
}

List<PlayingCard> _buildWinningHand() => const [
  PlayingCard(id: 'c1', suit: CardSuit.clubs, rank: CardRank.two, deckNumber: 1),
  PlayingCard(id: 'c2', suit: CardSuit.hearts, rank: CardRank.two, deckNumber: 1),
  PlayingCard(id: 'c3', suit: CardSuit.spades, rank: CardRank.two, deckNumber: 1),
  PlayingCard(id: 'c4', suit: CardSuit.clubs, rank: CardRank.five, deckNumber: 1),
  PlayingCard(id: 'c5', suit: CardSuit.hearts, rank: CardRank.five, deckNumber: 1),
  PlayingCard(id: 'c6', suit: CardSuit.spades, rank: CardRank.five, deckNumber: 1),
  PlayingCard(id: 'c7', suit: CardSuit.clubs, rank: CardRank.nine, deckNumber: 1),
  PlayingCard(id: 'c8', suit: CardSuit.hearts, rank: CardRank.nine, deckNumber: 1),
  PlayingCard(id: 'c9', suit: CardSuit.spades, rank: CardRank.nine, deckNumber: 1),
  PlayingCard(id: 'c10', suit: CardSuit.clubs, rank: CardRank.king, deckNumber: 1),
  PlayingCard(id: 'c11', suit: CardSuit.hearts, rank: CardRank.king, deckNumber: 1),
  PlayingCard(id: 'c12', suit: CardSuit.spades, rank: CardRank.king, deckNumber: 1),
  PlayingCard(id: 'c13', suit: CardSuit.diamonds, rank: CardRank.king, deckNumber: 1),
];

void main() {
  setUp(() {
    Get.testMode = true;
    CommonServices.setMockStorage({'userId': 'u1', 'userName': 'Casey'});
    Get.put<AdsController>(_FakeAdsController());
    Get.put<GameAnimationController>(GameAnimationController());
  });

  tearDown(() {
    CommonServices.setMockStorage();
    Get.reset();
  });

  testWidgets('FourthCardBottomSheet supports tap-to-add and unlocks 4-of-a-kind', (
    tester,
  ) async {
    final engine = GameEngine(config: const GameConfig());
    final controller = Get.put(
      GameController(engine: engine, autoInitialize: false),
    );
    engine.startGame(players: controller.players);
    controller.refreshTable();

    final hand = _buildWinningHand();
    await tester.pumpWidget(
      AppMaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: FourthCardBottomSheet(cards: hand)),
      ),
    );
    await tester.pumpAndSettle();

    // Tap the rightmost (un-overlapped) 4 Kings at the end of the pile
    for (var i = 0; i < 4; i++) {
      final target = find.byType(Draggable<PlayingCard>).last;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(find.text('Select 4 cards of the same rank (4/4)'), findsOneWidget);

    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(controller.players.first.jokerUnlocked.value, isTrue);
  });

  testWidgets('DeclareCardSheet assigns 13 cards via tap and declares win', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final engine = GameEngine(config: const GameConfig());
    final controller = Get.put(
      GameController(engine: engine, autoInitialize: false),
    );
    engine.startGame(players: controller.players);
    controller.refreshTable();

    final hand = _buildWinningHand();
    await tester.pumpWidget(
      AppMaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: DeclareCardSheet(cards: hand, fourthCard: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap all 13 cards from right to left (un-overlapped) to assign 4 Kings, 3 Nines, 3 Fives, 3 Twos
    for (var i = 0; i < 13; i++) {
      final target = find.byType(Draggable<PlayingCard>).last;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('13 / 13 cards placed (3 + 3 + 3 + 4)'), findsOneWidget);

    await tester.tap(find.text('Declare'));
    await tester.pumpAndSettle();

    expect(controller.table.actionState, ActionState.gameFinished);
    expect(controller.winners.length, 4);
  });

  testWidgets('RankingScreen renders winners list and expands hand cleanly', (
    tester,
  ) async {
    final engine = GameEngine(config: const GameConfig());
    final controller = Get.put(
      GameController(engine: engine, autoInitialize: false),
    );
    engine.startGame(players: controller.players);
    controller.refreshTable();
    controller.players[0].score = 120;
    controller.players[1].score = 60;
    controller.players[2].score = 40;
    controller.players[3].score = 20;
    controller.winners = List.from(controller.players);

    await tester.pumpWidget(
      AppMaterialApp(
        theme: AppTheme.dark,
        home: const RankingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Casey'), findsOneWidget);
    expect(find.text('120 pts'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
