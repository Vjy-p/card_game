import 'package:card_game/core/router/app_material_app.dart';
import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/online/lobby/presentation/screens/lobby_screen.dart';
import 'package:card_game/features/online/online_home/presentation/screens/online_home_screen.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class _FakeLobbyRepo extends Fake implements SupabaseRoomRepository {
  List<PublicTableSummary> tablesToReturn = const [];
  bool throwOnPublicTables = false;

  @override
  Future<List<PublicTableSummary>> getPublicTables({int limit = 20}) async {
    if (throwOnPublicTables) throw Exception('network error');
    return tablesToReturn;
  }

  @override
  Future<void> leaveLobby({
    required String roomId,
    required int expectedRevision,
  }) async {}
}

RoomLobbySnapshot _sampleLobby({int playerCount = 2, bool asHost = true}) {
  final players = List.generate(
    playerCount,
    (i) => RoomLobbyPlayer(
      playerId: 'p_${i + 1}',
      displayName: 'Player ${i + 1}',
      seatIndex: i,
      isHost: i == 0,
      isConnected: true,
      isReady: true,
    ),
  );
  return RoomLobbySnapshot(
    roomId: 'room_1',
    roomName: 'Sapphire Lounge',
    joinCode: 'XYZ789',
    status: 'waiting',
    revision: 1,
    players: players,
    localPlayerId: asHost ? 'p_1' : 'p_2',
    hostPlayer: players.first,
    maxPlayers: playerCount > 4 ? playerCount : 4,
  );
}

void main() {
  late _FakeLobbyRepo repo;

  setUp(() {
    Get.testMode = true;
    CommonServices.setMockStorage({'userName': 'Jordan'});
    repo = _FakeLobbyRepo();
  });

  tearDown(() {
    CommonServices.setMockStorage();
    Get.reset();
  });

  testWidgets('OnlineHomeScreen shows empty card then loaded tables', (
    tester,
  ) async {
    Get.put(RoomController(repo));

    await tester.pumpWidget(
      AppMaterialApp(theme: AppTheme.dark, home: const OnlineHomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jordan'), findsOneWidget);
    expect(
      find.text(
        'No open public tables right now. Host one or use Quick Match!',
      ),
      findsOneWidget,
    );

    repo.tablesToReturn = const [
      PublicTableSummary(
        roomId: 'r1',
        tableName: 'VIP Table',
        playerCount: 2,
        maxPlayers: 4,
        createdAt: null,
      ),
    ];
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pumpAndSettle();

    expect(find.text('VIP Table'), findsOneWidget);
    expect(find.text('2 / 4 players'), findsOneWidget);
  });

  testWidgets('OnlineHomeScreen shows retry card when fetch fails', (
    tester,
  ) async {
    repo.throwOnPublicTables = true;
    Get.put(RoomController(repo));

    await tester.pumpWidget(
      AppMaterialApp(theme: AppTheme.dark, home: const OnlineHomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load public tables.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets(
    'OnlineHomeScreen exposes Create Table and Join Table navigation',
    (tester) async {
      Get.put(RoomController(repo));

      await tester.pumpWidget(
        AppMaterialApp(
          theme: AppTheme.dark,
          initialRoute: AppRoute.publicMatchmaking.path,
          getPages: [
            GetPage(
              name: AppRoute.publicMatchmaking.path,
              page: () => const OnlineHomeScreen(),
            ),
            GetPage(
              name: AppRoute.createTable.path,
              page: () =>
                  const Scaffold(body: Text('Create table destination')),
            ),
            GetPage(
              name: AppRoute.joinTable.path,
              page: () => const Scaffold(body: Text('Join table destination')),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create Table'), findsOneWidget);
      expect(find.text('Join Table'), findsOneWidget);

      await tester.tap(find.text('Create Table'));
      await tester.pumpAndSettle();
      expect(find.text('Create table destination'), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Join Table'));
      await tester.pumpAndSettle();
      expect(find.text('Join table destination'), findsOneWidget);
    },
  );

  testWidgets('OnlineHomeScreen fits a small phone without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.put(RoomController(repo));

    await tester.pumpWidget(
      AppMaterialApp(theme: AppTheme.dark, home: const OnlineHomeScreen()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'LobbyScreen as host renders join code, 5th player chip, and enabled START GAME',
    (tester) async {
      final controller = Get.put(RoomController(repo));
      controller.snapshot.value = _sampleLobby(playerCount: 5, asHost: true);

      await tester.pumpWidget(
        AppMaterialApp(theme: AppTheme.dark, home: const LobbyScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sapphire Lounge'), findsOneWidget);
      expect(find.text('XYZ789'), findsOneWidget);
      expect(find.text('Player 5'), findsOneWidget);
      expect(find.text('Players: 5/5'), findsOneWidget);

      final startButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('START GAME'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(startButton.enabled, isTrue);
    },
  );

  testWidgets(
    'LobbyScreen as guest shows players and prompts confirmation on Leave Room',
    (tester) async {
      final controller = Get.put(RoomController(repo));
      controller.snapshot.value = _sampleLobby(playerCount: 2, asHost: false);

      await tester.pumpWidget(
        AppMaterialApp(theme: AppTheme.dark, home: const LobbyScreen()),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Sapphire Lounge'), findsOneWidget);
      expect(find.text('Player 1'), findsOneWidget);
      expect(find.text('Player 2'), findsOneWidget);

      await tester.tap(find.text('Leave Room'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.text('Are you sure you want to leave this room?'),
        findsOneWidget,
      );
    },
  );
}
