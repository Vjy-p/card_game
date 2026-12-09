import 'dart:math' as math;

import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/models/card_rank.dart';
import 'package:card_game/features/offline/models/card_suit.dart';
import 'package:card_game/features/offline/models/player_status.dart';
import 'package:card_game/features/offline/models/player_type.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:card_game/features/offline/presentation/widgets/game_turn_indicator.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_avatar.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_card_stack.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_widget.dart';
import 'package:card_game/features/offline/presentation/widgets/table/center_table/closed_deck.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const sampleCard = PlayingCard(
    id: 'spades_ace_1',
    suit: CardSuit.spades,
    rank: CardRank.ace,
    deckNumber: 1,
  );

  group('Offline ActionBar state guards', () {
    testWidgets(
      'disables Discard during waitingToDraw even with a selected card',
      (tester) async {
        var discardCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              body: ActionBar(
                state: ActionState.waitingToDraw,
                selectedCard: sampleCard,
                onDraw: () {},
                onTakeOpen: () {},
                onDiscard: () => discardCalls++,
                onPlayAgain: () {},
                onExit: () {},
                onSort: () {},
                cards: const [sampleCard],
                canDeclare: true,
                fourthCard: const [],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final discardBtn = tester.widget<MaterialButton>(
          find.ancestor(
            of: find.text('Discard'),
            matching: find.byType(MaterialButton),
          ),
        );
        expect(discardBtn.enabled, isFalse);

        await tester.tap(find.text('Discard'));
        expect(discardCalls, 0);
      },
    );

    testWidgets(
      'enables Discard during waitingToDiscard and marks 4th card unlocked',
      (tester) async {
        var discardCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              body: ActionBar(
                state: ActionState.waitingToDiscard,
                selectedCard: sampleCard,
                onDraw: () {},
                onTakeOpen: () {},
                onDiscard: () => discardCalls++,
                onPlayAgain: () {},
                onExit: () {},
                onSort: () {},
                cards: const [sampleCard],
                canDeclare: true,
                fourthCard: const [],
                jokerUnlocked: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final discardBtn = tester.widget<MaterialButton>(
          find.ancestor(
            of: find.text('Discard'),
            matching: find.byType(MaterialButton),
          ),
        );
        expect(discardBtn.enabled, isTrue);

        await tester.tap(find.text('Discard'));
        expect(discardCalls, 1);

        expect(find.text('Unlocked'), findsOneWidget);
        final unlockedBtn = tester.widget<MaterialButton>(
          find.ancestor(
            of: find.text('Unlocked'),
            matching: find.byType(MaterialButton),
          ),
        );
        expect(unlockedBtn.enabled, isFalse);
      },
    );
  });

  testWidgets('GameTurnIndicator displays phase-aware prompt', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Column(
            children: [
              GameTurnIndicator(
                playerName: 'You',
                isPlayerTurn: true,
                actionState: ActionState.waitingToDraw,
              ),
              GameTurnIndicator(
                playerName: 'You',
                isPlayerTurn: true,
                actionState: ActionState.waitingToDiscard,
              ),
              GameTurnIndicator(
                playerName: 'Player 2',
                isPlayerTurn: false,
                actionState: ActionState.opponentTurn,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Turn • Draw a card'), findsOneWidget);
    expect(find.text('Your Turn • Discard a card'), findsOneWidget);
    expect(find.text("Player 2's Turn"), findsOneWidget);
  });

  testWidgets('ClosedDeck responds to tap immediately and disposes cleanly', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ClosedDeck(
            remainingCards: 20,
            enabled: true,
            onTap: () => tapped++,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byType(ClosedDeck));
    await tester.pumpAndSettle();

    expect(tapped, 1);
  });

  testWidgets(
    'OpponentWidget fits constrained 118.4px height without overflow',
    (tester) async {
      const player = PlayerStatus(
        id: 'ai_1',
        seat: 1,
        name: 'Player 1',
        type: PlayerType.ai,
        cardCount: 13,
        isCurrentTurn: true,
        isThinking: true,
        hasWon: false,
        score: 0,
        isJokerUnlocked: false,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 358,
                height: 118.4,
                child: OpponentWidget(player: player, isGameEnded: false),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'OpponentWidget aligns avatar, card stack, and switcher center at top/left/right angles',
    (tester) async {
      const player = PlayerStatus(
        id: 'ai_1',
        seat: 1,
        name: 'Bot',
        type: PlayerType.ai,
        cardCount: 1,
        isCurrentTurn: true,
        isThinking: true,
        hasWon: false,
        score: 0,
        isJokerUnlocked: false,
      );

      // Top seat (0 rad): all children align along horizontal center (dx).
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: OpponentWidget(
                player: player,
                rotation: 0,
                isGameEnded: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final topRect = tester.getRect(find.byType(OpponentWidget));
      final widgetCenterTop = topRect.center;
      final avatarCenterTop = tester.getCenter(find.byType(OpponentAvatar));
      final stackCenterTop = tester.getCenter(find.byType(OpponentCardStack));
      final cardCenterTop = tester.getCenter(
        find
            .descendant(
              of: find.byType(OpponentCardStack),
              matching: find.byType(CardBack),
            )
            .first,
      );
      // final thinkingCenterTop =
      //     tester.getCenter(find.byType(OpponentThinking));

      expect(
        avatarCenterTop.dx,
        moreOrLessEquals(widgetCenterTop.dx, epsilon: 0.5),
      );
      expect(
        stackCenterTop.dx,
        moreOrLessEquals(widgetCenterTop.dx, epsilon: 0.5),
      );
      expect(
        cardCenterTop.dx,
        moreOrLessEquals(widgetCenterTop.dx, epsilon: 0.5),
      );
      // expect(
      //   thinkingCenterTop.dx,
      //   moreOrLessEquals(widgetCenterTop.dx, epsilon: 0.5),
      // );

      // Left seat (-pi/2) & Right seat (+pi/2): align along vertical center (dy),
      // place OpponentAvatar on the outer edge, and stay within bounds.
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 400,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OpponentWidget(
                      player: player,
                      rotation: -math.pi / 2,
                      isGameEnded: false,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OpponentWidget(
                      player: player,
                      rotation: math.pi / 2,
                      isGameEnded: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final opponents = find.byType(OpponentWidget);
      final leftRect = tester.getRect(opponents.at(0));
      final rightRect = tester.getRect(opponents.at(1));
      expect(leftRect.width, moreOrLessEquals(topRect.height, epsilon: 0.5));
      expect(leftRect.height, moreOrLessEquals(topRect.width, epsilon: 0.5));
      expect(leftRect.left, moreOrLessEquals(0, epsilon: 0.5));
      expect(rightRect.width, moreOrLessEquals(topRect.height, epsilon: 0.5));
      expect(rightRect.height, moreOrLessEquals(topRect.width, epsilon: 0.5));
      expect(rightRect.right, moreOrLessEquals(360, epsilon: 0.5));

      final leftAvatars = find.byType(OpponentAvatar);
      final leftStacks = find.byType(OpponentCardStack);
      // final leftThinking = find.byType(OpponentThinking);

      expect(
        tester.getCenter(leftAvatars.at(0)).dy,
        moreOrLessEquals(leftRect.center.dy, epsilon: 0.5),
      );
      expect(
        tester.getCenter(leftStacks.at(0)).dy,
        moreOrLessEquals(leftRect.center.dy, epsilon: 0.5),
      );
      // expect(
      //   tester.getCenter(leftThinking.at(0)).dy,
      //   moreOrLessEquals(leftRect.center.dy, epsilon: 0.5),
      // );
      expect(
        tester.getCenter(leftAvatars.at(0)).dx,
        lessThan(tester.getCenter(leftStacks.at(0)).dx),
      );

      expect(
        tester.getCenter(leftAvatars.at(1)).dy,
        moreOrLessEquals(rightRect.center.dy, epsilon: 0.5),
      );
      expect(
        tester.getCenter(leftStacks.at(1)).dy,
        moreOrLessEquals(rightRect.center.dy, epsilon: 0.5),
      );
      // expect(
      //   tester.getCenter(leftThinking.at(1)).dy,
      //   moreOrLessEquals(rightRect.center.dy, epsilon: 0.5),
      // );
      expect(
        tester.getCenter(leftAvatars.at(1)).dx,
        greaterThan(tester.getCenter(leftStacks.at(1)).dx),
      );
    },
  );

  testWidgets(
    'OpponentWidget keeps avatar and card stack stationary when thinking toggles',
    (tester) async {
      Widget buildAtThinking(bool isThinking) {
        return MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.centerLeft,
              child: OpponentWidget(
                player: PlayerStatus(
                  id: 'ai_1',
                  seat: 1,
                  name: 'Bot',
                  type: PlayerType.ai,
                  cardCount: 5,
                  isCurrentTurn: true,
                  isThinking: isThinking,
                  hasWon: false,
                  score: 0,
                  isJokerUnlocked: false,
                ),
                rotation: math.pi / 2,
                isGameEnded: false,
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildAtThinking(false));
      await tester.pump();
      final avatarBefore = tester.getCenter(find.byType(OpponentAvatar));
      final stackBefore = tester.getCenter(find.byType(OpponentCardStack));

      await tester.pumpWidget(buildAtThinking(true));
      await tester.pump(const Duration(milliseconds: 300));
      final avatarAfter = tester.getCenter(find.byType(OpponentAvatar));
      final stackAfter = tester.getCenter(find.byType(OpponentCardStack));

      expect(avatarAfter.dx, moreOrLessEquals(avatarBefore.dx, epsilon: 0.5));
      expect(avatarAfter.dy, moreOrLessEquals(avatarBefore.dy, epsilon: 0.5));
      expect(stackAfter.dx, moreOrLessEquals(stackBefore.dx, epsilon: 0.5));
      expect(stackAfter.dy, moreOrLessEquals(stackBefore.dy, epsilon: 0.5));
    },
  );
}
