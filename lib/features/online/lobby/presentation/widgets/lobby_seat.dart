import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:material_ui/material_ui.dart';

class LobbySeat extends StatelessWidget {
  const LobbySeat({super.key, this.player, this.isHost = false});

  final RoomLobbyPlayer? player;
  final bool isHost;

  @override
  Widget build(BuildContext context) {
    final occupied = player != null;
    final trimmed = player?.displayName.trim() ?? '';
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          spacing: AppSpacing.md,
          key: ValueKey(player?.playerId ?? 'empty'),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppMotion.standard,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: occupied
                    ? [
                        BoxShadow(
                          color: AppColors.actionPrimary.withValues(alpha: 0.3),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: occupied
                    ? AppColors.actionPrimary
                    : AppColors.surfaceElevated,
                child: occupied
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.actionPrimaryForeground,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline,
                        color: AppColors.textMuted,
                      ),
              ),
            ),
            Expanded(
              child: Text(
                occupied ? player!.displayName : 'Waiting...',
                style: TextStyle(
                  color: occupied ? AppColors.textPrimary : AppColors.textMuted,
                  fontWeight: occupied ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isHost)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Chip(
                  label: Text('HOST'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
