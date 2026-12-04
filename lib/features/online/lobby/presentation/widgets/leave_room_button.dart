import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Prompts the user to confirm leaving the lobby and cleans up room state.
Future<void> confirmAndLeaveLobby(RoomController controller) async {
  final leave = await Get.dialog<bool>(
    AlertDialog(
      title: const Text('Leave Room'),
      content: const Text('Are you sure you want to leave this room?'),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Get.back(result: true),
          child: const Text('Leave'),
        ),
      ],
    ),
  );

  if (leave != true) return;

  final left = await controller.leaveLobby();
  if (left) {
    AppRoute.home.offAll();
  }
}

class LeaveRoomButton extends GetView<RoomController> {
  const LeaveRoomButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      child: OutlinedButton.icon(
        onPressed: () => confirmAndLeaveLobby(controller),
        icon: const Icon(Icons.logout),
        label: const Text('Leave Room'),
      ),
    );
  }
}
