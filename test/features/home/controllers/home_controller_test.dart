import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/home/models/home_state.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeRoomRepo extends Fake implements SupabaseRoomRepository {
  int discoverCalls = 0;

  @override
  Future<List<RejoinableSession>> discoverRejoinableSessions() async {
    discoverCalls++;
    return const [];
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.delete<HomeController>();
    Get.reset();
  });

  test('tracks and clears the pending home action', () {
    final controller = Get.put(HomeController());

    controller.beginAction(HomePrimaryAction.playOnline);
    expect(controller.pendingAction.value, HomePrimaryAction.playOnline);
    expect(controller.isBusy, true);
    controller.completeAction();
    expect(controller.pendingAction.value, isNull);
  });

  test('defers discoverSessions out of synchronous onInit', () async {
    final repo = _FakeRoomRepo();
    final roomController = Get.put(RoomController(repo));
    Get.put(HomeController());

    // Synchronous onInit must not mutate RoomController.isLoading or call repo yet.
    expect(roomController.isLoading.value, isFalse);
    expect(repo.discoverCalls, 0);

    await Future<void>.delayed(Duration.zero);
    expect(repo.discoverCalls, 1);
  });
}
