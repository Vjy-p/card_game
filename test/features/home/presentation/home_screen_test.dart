import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/home/presentation/screens/home_screen.dart';
import 'package:card_game/features/legal/presentation/screens/privacy_policy_screen.dart';
import 'package:card_game/features/legal/presentation/screens/terms_conditions_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(HomeController());
  });

  tearDown(() {
    Get.delete<HomeController>();
    Get.reset();
  });

  testWidgets('shows the two primary game entry actions', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: HomeScreen()));
    expect(find.text('Play Offline'), findsOneWidget);
    expect(find.text('Play Online'), findsOneWidget);
    expect(find.text('Create Private Table'), findsNothing);
    expect(find.text('Join Table'), findsNothing);
  });

  testWidgets('navigates to matchmaking when Play Online is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoute.home.path,
        getPages: [
          GetPage(
            name: AppRoute.home.path,
            page: () => const HomeScreen(),
          ),
          GetPage(
            name: AppRoute.publicMatchmaking.path,
            page: () =>
                const Scaffold(body: Text('Matchmaking destination')),
          ),
        ],
      ),
    );
    await tester.tap(find.text('Play Online'));
    await tester.pumpAndSettle();
    expect(find.text('Matchmaking destination'), findsOneWidget);
  });

  testWidgets('fits a small phone without horizontal overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const GetMaterialApp(home: HomeScreen()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows Privacy Policy and Terms & Conditions links and navigates', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoute.home.path,
        getPages: [
          GetPage(
            name: AppRoute.home.path,
            page: () => const HomeScreen(),
          ),
          GetPage(
            name: AppRoute.privacy.path,
            page: () => const PrivacyPolicyScreen(),
          ),
          GetPage(
            name: AppRoute.terms.path,
            page: () => const TermsConditionsScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final privacyFinder = find.text('Privacy Policy');
    final termsFinder = find.text('Terms & Conditions');
    await tester.scrollUntilVisible(
      privacyFinder,
      300,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(privacyFinder);
    expect(privacyFinder, findsOneWidget);
    expect(termsFinder, findsOneWidget);

    await tester.tap(privacyFinder);
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text('Your Privacy Matters'), findsOneWidget);

    Get.back();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      termsFinder,
      300,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(termsFinder);
    await tester.tap(termsFinder);
    await tester.pumpAndSettle();
    expect(find.byType(TermsConditionsScreen), findsOneWidget);
    expect(find.text('Terms of Use'), findsOneWidget);
  });

  testWidgets('openExitDialog returns false cleanly on barrier dismissal', (
    tester,
  ) async {
    const screen = HomeScreen();
    await tester.pumpWidget(const GetMaterialApp(home: screen));
    await tester.pumpAndSettle();

    final future = screen.openExitDialog();
    await tester.pumpAndSettle();
    expect(find.text('Are you sure to exit?'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(await future, isFalse);
    expect(tester.takeException(), isNull);
  });
}
