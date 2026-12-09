import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/features/online/room/presentation/widgets/turn_glow_widget.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class PlayerWidget extends GetView<OnlineGameController> {
  const PlayerWidget({super.key, this.player, this.isHost = false});

  final RoomLobbyPlayer? player;
  final bool isHost;

  @override
  Widget build(BuildContext context) {
    final occupied = player != null;

    if (!occupied) {
      return const SizedBox(width: 20);
    }

    final trimmed = player!.displayName.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'P';

    return Obx(() {
      final bool isCurrentTurn =
          player?.playerId == controller.currentPlayerInternalId;

      return SizedBox(
        width: 90,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TurnGlow(
              active: isCurrentTurn,
              child: CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.warning,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 22,
                    color: AppColors.actionPrimaryForeground,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              player!.displayName,
              style: const TextStyle(color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
            if (isHost)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Chip(label: Text('HOST')),
              ),
          ],
        ),
      );
    });
  }
}
