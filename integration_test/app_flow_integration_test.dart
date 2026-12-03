import 'dart:async';

import 'package:card_game/core/router/app_pages.dart';
import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/ads/controllers/ads_controller.dart';
import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/home/presentation/widgets/home_action_card.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/presentation/widgets/center_table/closed_deck.dart';
import 'package:card_game/features/offline/presentation/widgets/user/user_card_tile.dart';
import 'package:card_game/features/online/lobby/presentation/screens/guest_lobby_screen.dart';
import 'package:card_game/features/online/lobby/presentation/screens/host_lobby_screen.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';

class _FakeAdsController extends AdsController {
  @override
  void loadInterstitialAd() {}

  @override
  void showInterstitialAd() {}
}

class _IntegrationRoomRepository extends Fake
    implements SupabaseRoomRepository {
  final _revisionController = StreamController<int>.broadcast();

  static const _host = RoomLobbyPlayer(
    playerId: 'host_1',
    displayName: 'Morgan',
    seatIndex: 0,
    isHost: true,
    isConnected: true,
    isReady: true,
  );

  static const _guest = RoomLobbyPlayer(
    playerId: 'guest_1',
    displayName: 'Sam',
    seatIndex: 1,
    isHost: false,
    isConnected: true,
    isReady: true,
  );

  @override
  Future<List<RejoinableSession>> discoverRejoinableSessions() async =>
      const [];

  @override
  Future<List<PublicTableSummary>> getPublicTables({int limit = 20}) async =>
      const [];

  @override
  Future<RoomLobbySnapshot> createTable({
    required String displayName,
    required String tableName,
    required int maxPlayers,
    required String visibility,
  }) async {
    return RoomLobbySnapshot(
      roomId: 'room_int_1',
      roomName: tableName,
      joinCode: 'INT777',
      status: 'waiting',
      revision: 1,
      players: [_host, _guest],
      localPlayerId: 'host_1',
      hostPlayer: _host,
      maxPlayers: maxPlayers,
    );
  }

  @override
  Future<RoomLobbySnapshot> joinRoom({
    required String joinCode,
    required String displayName,
  }) async {
    return RoomLobbySnapshot(
      roomId: 'room_int_2',
      roomName: 'Friends Table',
      joinCode: joinCode,
      status: 'waiting',
      revision: 1,
      players: [_host, _guest],
      localPlayerId: 'guest_1',
      hostPlayer: _host,
      maxPlayers: 4,
    );
  }

  @override
  Future<void> leaveLobby({
    required String roomId,
    required int expectedRevision,
  }) async {}

  @override
  Stream<int> watchLobbyRevision({required String roomId}) =>
      _revisionController.stream;

  void dispose() {
    _revisionController.close();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late _IntegrationRoomRepository fakeRepo;

  setUp(() {
    Get.testMode = true;
    CommonServices.setMockStorage({
      'userId': 'user_morgan',
      'userName': 'Morgan',
      'email': 'morgan@example.com',
    });
    fakeRepo = _IntegrationRoomRepository();
    Get.put<AdsController>(_FakeAdsController(), permanent: true);
    Get.put<RoomController>(RoomController(fakeRepo), permanent: true);
    Get.put<HomeController>(HomeController(), permanent: true);
  });

  tearDown(() {
    fakeRepo.dispose();
    CommonServices.setMockStorage();
    Get.reset();
  });

  testWidgets('Onboarding skips cleanly to Authentication screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoute.onboarding.path,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HOW TO PLAY'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('Home -> Play Offline -> Draw -> Select -> Discard flow', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoute.home.path,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Play Offline'));
    await tester.pumpAndSettle();

    // Wait for staggered 13-round card dealing (~55ms * 13) to finish
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));

    final gameController = Get.find<GameController>();
    expect(gameController.table.actionState, ActionState.waitingToDraw);
    expect(gameController.table.myCards.length, 13);
    expect(find.text('Your Turn • Draw a card'), findsOneWidget);

    // Draw from deck
    await tester.tap(find.byType(ClosedDeck));
    await tester.pump(const Duration(milliseconds: 400));

    expect(gameController.table.myCards.length, 14);
    expect(gameController.table.actionState, ActionState.waitingToDiscard);
    expect(find.text('Your Turn • Discard a card'), findsOneWidget);

    // Select the exposed top of the first card and tap Discard
    final firstCardTopLeft = tester.getTopLeft(find.byType(UserCardTile).first);
    await tester.tapAt(firstCardTopLeft + const Offset(16, 12));
    await tester.pump(const Duration(milliseconds: 300));
    expect(gameController.selectedCard, isNotNull);

    await tester.tap(find.text('Discard'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(gameController.table.myCards.length, 13);

    // Drain AI turns cleanly before test finishes
    gameController.clearData();
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Home -> Create Private Table -> Host Lobby -> Leave to Home', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoute.home.path,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Private Table'));
    await tester.tap(find.text('Create Private Table'));
    await tester.pumpAndSettle();

    // Pre-filled display name is Morgan; enter table name
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Table name'),
      'Sapphire Table',
    );
    final createSubmit = find.descendant(
      of: find.byType(Form),
      matching: find.text('Create Table'),
    );
    await tester.ensureVisible(createSubmit);
    await tester.tap(createSubmit);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(HostLobbyScreen),
        matching: find.text('Sapphire Table'),
      ),
      findsOneWidget,
    );
    expect(find.text('INT777'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Leave Room'), findsOneWidget);

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(find.text('Your next game starts here'), findsOneWidget);
  });

  testWidgets('Home -> Join Table -> Guest Lobby -> Leave Room -> Home', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoute.home.path,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    final joinCard = find.ancestor(
      of: find.text('Join Table'),
      matching: find.byType(HomeActionCard),
    );
    await tester.ensureVisible(joinCard);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join Table'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Room code'),
      'SAP123',
    );
    final joinSubmit = find.descendant(
      of: find.byType(Form),
      matching: find.text('Join Table'),
    );
    await tester.ensureVisible(joinSubmit);
    await tester.tap(joinSubmit);
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.descendant(
        of: find.byType(GuestLobbyScreen),
        matching: find.text('Friends Table'),
      ),
      findsOneWidget,
    );
    expect(find.text('Leave Room'), findsOneWidget);

    await tester.tap(find.text('Leave Room'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(find.text('Your next game starts here'), findsOneWidget);
  });
}
