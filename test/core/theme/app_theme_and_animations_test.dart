import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/offline/models/card_rank.dart';
import 'package:card_game/features/offline/models/card_suit.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_face.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/offline/presentation/widgets/user/user_card_tile.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/presentation/widgets/user/online_user_card_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme & AppColors', () {
    test('dark theme derives core surfaces and accents from AppColors', () {
      final theme = AppTheme.dark;

      expect(theme.scaffoldBackgroundColor, AppColors.backgroundPrimary);
      expect(theme.cardTheme.color, AppColors.surfacePrimary);
      expect(theme.appBarTheme.backgroundColor, AppColors.backgroundPrimary);
      expect(theme.bottomAppBarTheme.color, AppColors.backgroundPrimary);
      expect(
        theme.progressIndicatorTheme.color,
        AppColors.actionPrimary,
      );
    });

    test('AppMotion exposes ordered durations', () {
      expect(AppMotion.instant < AppMotion.fast, isTrue);
      expect(AppMotion.fast < AppMotion.standard, isTrue);
      expect(AppMotion.standard < AppMotion.emphasized, isTrue);
    });

    test('AppTheme.dialogConstraints caps dialog width at 700 on web', () {
      expect(
        AppTheme.dialogConstraints(isWeb: true),
        const BoxConstraints(maxWidth: 700),
      );
      expect(AppTheme.dialogConstraints(isWeb: false), isNull);
    });
  });

  group('SmoothAnimations & Card Widgets', () {
    testWidgets('SmoothEntrance settles cleanly to full opacity', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SmoothEntrance(
              delayFraction: 0.25,
              child: Text('Royal Table'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final opacityWidget = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacityWidget.opacity, 1.0);
      expect(find.text('Royal Table'), findsOneWidget);
    });

    testWidgets('SmoothEntrance completes immediately when animations disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: SmoothEntrance(
                delayFraction: 0.4,
                child: Text('Instant Table'),
              ),
            ),
          ),
        ),
      );

      final opacityWidget = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacityWidget.opacity, 1.0);
    });

    testWidgets('UserCardTile lifts selected card and renders CardFace', (
      tester,
    ) async {
      const card = PlayingCard(
        id: 'card_ace_spades',
        suit: CardSuit.spades,
        rank: CardRank.ace,
        deckNumber: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                UserCardTile(
                  index: 0,
                  card: card,
                  isLocked: false,
                  isSelected: true,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(positioned.top, -40);
      expect(find.byType(CardFace), findsOneWidget);
    });

    testWidgets(
      'UserCardTile and OnlineUserCardTile support isSuppressed inside Stack without ParentData errors',
      (tester) async {
        const offlineCard = PlayingCard(
          id: 'card_ace_spades',
          suit: CardSuit.spades,
          rank: CardRank.ace,
          deckNumber: 1,
        );
        final onlineCard = CardModel(
          id: '5232',
          suit: Suit.hearts,
          rank: 5,
          zone: 'player_hand',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  UserCardTile(
                    index: 0,
                    card: offlineCard,
                    isLocked: false,
                    isSelected: false,
                    isSuppressed: true,
                    onTap: () {},
                  ),
                  OnlineUserCardTile(
                    index: 1,
                    card: onlineCard,
                    isLocked: false,
                    isSelected: false,
                    isSuppressed: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final opacities = tester.widgetList<Opacity>(find.byType(Opacity));
        expect(opacities.every((o) => o.opacity == 0.0), isTrue);
      },
    );

    testWidgets('ActionButton renders enabled and disabled states cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Row(
              children: [
                ActionButton(
                  onPressed: () {},
                  label: 'Sort',
                  icon: const Icon(Icons.sort_by_alpha),
                ),
                const ActionButton(
                  onPressed: null,
                  label: 'Discard',
                  icon: Icon(Icons.transform),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final buttons = tester
          .widgetList<MaterialButton>(find.byType(MaterialButton))
          .toList();
      expect(buttons[0].enabled, isTrue);
      expect(buttons[1].enabled, isFalse);
    });
  });
}
