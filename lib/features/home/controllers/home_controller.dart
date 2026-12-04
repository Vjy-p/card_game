import 'dart:developer';

import 'package:card_game/features/home/models/home_state.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  final Rxn<HomePrimaryAction> pendingAction = Rxn<HomePrimaryAction>();

  bool get isBusy => pendingAction.value != null;

  RxList<PublicTableSummary> publicTables = <PublicTableSummary>[].obs;

  RxList<RejoinableSession> rejoinableSessions = <RejoinableSession>[].obs;

  // Rxn<PrivateTableInvite> invite;
  // Rxn<RoomLobbySnapshot> lobby;

  RxString error = ''.obs;
  final RxnString resumingRoomId = RxnString();

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<RoomController>()) {
      Future.microtask(() {
        if (!isClosed) {
          discoverSessions();
        }
      });
    }
  }

  Future<void> discoverSessions() async {
    if (!Get.isRegistered<RoomController>()) return;
    try {
      final rooms = Get.find<RoomController>();
      await rooms.discoverSessions();
      rejoinableSessions.assignAll(rooms.rejoinableSessions);
    } catch (e, stackTrace) {
      error.value = e.toString();
      log(
        'HomeController.discoverSessions failed: $e',
        stackTrace: stackTrace,
      );
    }
  }

  void beginAction(HomePrimaryAction action) {
    if (isBusy) return;
    pendingAction.value = action;
  }

  void completeAction() {
    pendingAction.value = null;
  }

  Future<bool> resumeRoom(String id) async {
    if (!Get.isRegistered<RoomController>()) return false;
    if (resumingRoomId.value != null) return false;
    resumingRoomId.value = id;
    try {
      return await Get.find<RoomController>().resumeRoom(id);
    } finally {
      resumingRoomId.value = null;
    }
  }

  @override
  void dispose() {
    pendingAction.value = null;
    rejoinableSessions.clear();
    error.value = '';
    resumingRoomId.value = null;
    super.dispose();
  }
}
