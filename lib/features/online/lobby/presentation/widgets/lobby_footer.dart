import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/leave_room_button.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/start_game_button.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class LobbyFooter extends GetView<RoomController> {
  const LobbyFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final statusText = controller.gameStarted
          ? 'Starting game...'
          : controller.isHost
          ? (controller.canStart
                ? 'Ready to start!'
                : 'Waiting for more players...')
          : (controller.playerCount >= 2
                ? 'Waiting for host to start...'
                : 'Waiting for more players...');

      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        child: Column(
          children: [
            Text(
              'Players: ${controller.playerCount}/${controller.maxPlayers}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            Text(
              statusText,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (controller.isHost)
              const StartGameButton()
            else
              const LeaveRoomButton(),
          ],
        ),
      );
    });
  }
}
