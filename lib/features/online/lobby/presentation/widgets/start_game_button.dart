import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/utils/custom_loading.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StartGameButton extends GetView<RoomController> {
  const StartGameButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = controller.isLoading.value;
      final canStart = controller.canStart && !loading;

      return SizedBox(
        width: 250,
        child: AnimatedPressScale(
          enabled: canStart,
          child: FilledButton.icon(
            onPressed: canStart ? controller.startGame : null,
            icon: loading
                ? const CustomLoading(dimension: 18, strokeWidth: 2)
                : const Icon(Icons.play_arrow_rounded),
            label: Text(loading ? 'STARTING…' : 'START GAME'),
          ),
        ),
      );
    });
  }
}
