import 'package:card_game/core/widgets/card_flight_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CardFlightOverlay & CardFlightGeometry', () {
    testWidgets('plays queued flights sequentially and settles cleanly', (
      tester,
    ) async {
      Future<void> Function(CardFlightSpec spec)? enqueue;
      var started = 0;
      var finished = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                CardFlightOverlay(
                  onRegister: (fn) => enqueue = fn,
                  onUnregister: () => enqueue = null,
                ),
              ],
            ),
          ),
        ),
      );

      expect(enqueue, isNotNull);

      final firstFuture = enqueue!(
        CardFlightSpec(
          resolveStart: () => const Offset(100, 100),
          resolveEnd: () => const Offset(260, 420),
          flipToFront: true,
          startFaceUp: false,
          duration: const Duration(milliseconds: 300),
          frontBuilder: (_) => const SizedBox(key: ValueKey('front_1')),
          backBuilder: (_) => const SizedBox(key: ValueKey('back_1')),
          onStart: () => started++,
          onFinish: () => finished++,
        ),
      );

      final secondFuture = enqueue!(
        CardFlightSpec(
          resolveStart: () => const Offset(260, 420),
          resolveEnd: () => const Offset(180, 160),
          startFaceUp: true,
          duration: const Duration(milliseconds: 300),
          frontBuilder: (_) => const SizedBox(key: ValueKey('front_2')),
          backBuilder: (_) => const SizedBox(key: ValueKey('back_2')),
          onStart: () => started++,
          onFinish: () => finished++,
        ),
      );

      await tester.pump();
      expect(started, 1);
      expect(finished, 0);
      expect(find.byKey(const ValueKey('back_1')), findsOneWidget);

      // Mid-flight after flip completes -> front_1 is visible.
      await tester.pump(const Duration(milliseconds: 240));
      expect(find.byKey(const ValueKey('front_1')), findsOneWidget);

      // Complete first flight -> second flight starts.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(finished, 1);
      expect(started, 2);
      expect(find.byKey(const ValueKey('front_2')), findsOneWidget);

      await tester.pumpAndSettle();
      await Future.wait([firstFuture, secondFuture]);
      expect(finished, 2);
      expect(find.byKey(const ValueKey('front_2')), findsNothing);
    });

    testWidgets('completes immediately when animations are disabled', (
      tester,
    ) async {
      Future<void> Function(CardFlightSpec spec)? enqueue;
      var finished = false;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: CardFlightOverlay(
                onRegister: (fn) => enqueue = fn,
                onUnregister: () => enqueue = null,
              ),
            ),
          ),
        ),
      );

      final future = enqueue!(
        CardFlightSpec(
          resolveStart: () => const Offset(50, 50),
          resolveEnd: () => const Offset(200, 200),
          frontBuilder: (_) => const SizedBox(),
          backBuilder: (_) => const SizedBox(),
          onFinish: () => finished = true,
        ),
      );

      await tester.pump();
      await future;
      expect(finished, isTrue);
    });

    testWidgets('geometry helpers resolve right-hand target and card center', (
      tester,
    ) async {
      final handKey = GlobalKey();
      final actionBarKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 360,
                height: 110,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    SizedBox(key: handKey, width: 360, height: 110),
                    SizedBox(key: actionBarKey, width: 360, height: 60),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final rightTarget = CardFlightGeometry.userHandRightTarget(
        handKey: handKey,
        actionBarKey: actionBarKey,
        cardCount: 13,
      );
      final leftCard = CardFlightGeometry.userHandCardCenter(
        handKey: handKey,
        actionBarKey: actionBarKey,
        index: 0,
        cardCount: 13,
      );
      final rightCard = CardFlightGeometry.userHandCardCenter(
        handKey: handKey,
        actionBarKey: actionBarKey,
        index: 12,
        cardCount: 13,
      );

      expect(rightTarget, isNotNull);
      expect(leftCard, isNotNull);
      expect(rightCard, isNotNull);
      expect(rightTarget!.dx, greaterThan(leftCard!.dx));
      expect(rightTarget.dx, moreOrLessEquals(rightCard!.dx, epsilon: 1.0));
    });
  });
}
