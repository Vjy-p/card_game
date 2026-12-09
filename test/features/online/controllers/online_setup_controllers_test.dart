import 'package:card_game/core/router/app_material_app.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/online/create_table/controller/create_table_controller.dart';
import 'package:card_game/features/online/create_table/presentation/screens/create_table_screen.dart';
import 'package:card_game/features/online/join_table/presentation/screens/join_table_screen.dart';
import 'package:card_game/features/online/room/controllers/join_table_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class _FakeRoomRepository extends Fake implements SupabaseRoomRepository {
  int joinCallCount = 0;
  int createCallCount = 0;

  @override
  Future<RoomLobbySnapshot> joinRoom({
    required String joinCode,
    required String displayName,
  }) async {
    joinCallCount++;
    throw UnimplementedError();
  }

  @override
  Future<RoomLobbySnapshot> createTable({
    required String displayName,
    required String tableName,
    required int maxPlayers,
    required String visibility,
  }) async {
    createCallCount++;
    throw UnimplementedError();
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
    CommonServices.setMockStorage({'userName': 'Alex'});
  });

  tearDown(() {
    CommonServices.setMockStorage();
    Get.reset();
  });

  test('CreateTableController pre-fills saved user name and updates options', () {
    final controller = Get.put(CreateTableController());
    expect(controller.displayNameController.text, 'Alex');

    controller.changeMaxPlayer(6);
    expect(controller.maxPlayers.value, 6);

    controller.changeVisibility(TableVisibility.publicTable);
    expect(controller.visibility.value, TableVisibility.publicTable);
  });

  test('JoinTableController pre-fills saved user name and formats code', () {
    final controller = Get.put(JoinTableController());
    expect(controller.nameController.text, 'Alex');

    controller.codeController.text = ' ab12cd ';
    expect(controller.roomCode, 'AB12CD');
  });

  testWidgets('JoinTableScreen validates before calling RoomController.joinRoom', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    CommonServices.setMockStorage();
    final repo = _FakeRoomRepository();
    Get.put(RoomController(repo));
    Get.put(JoinTableController());

    await tester.pumpWidget(
      AppMaterialApp(
        theme: AppTheme.dark,
        home: const JoinTableScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(Form),
        matching: find.text('Join Table'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter your display name.'), findsOneWidget);
    expect(find.text('Enter the character room code.'), findsOneWidget);
    expect(repo.joinCallCount, 0);
  });

  testWidgets('CreateTableScreen validates table name and switches visibility', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _FakeRoomRepository();
    Get.put(RoomController(repo));
    final formController = Get.put(CreateTableController());

    await tester.pumpWidget(
      AppMaterialApp(
        theme: AppTheme.dark,
        home: const CreateTableScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Public'));
    await tester.pumpAndSettle();
    expect(formController.visibility.value, TableVisibility.publicTable);

    await tester.tap(
      find.descendant(
        of: find.byType(Form),
        matching: find.text('Create Table'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Table name is required.'), findsOneWidget);
    expect(repo.createCallCount, 0);
  });
}
