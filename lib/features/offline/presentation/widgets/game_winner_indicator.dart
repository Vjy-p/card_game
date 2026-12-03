import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:flutter/material.dart';

class GameWinnerIndicator extends StatelessWidget {
  const GameWinnerIndicator({super.key, required this.playerName});

  final String playerName;

  @override
  Widget build(BuildContext context) {
    final displayName = playerName.trim().isEmpty ? 'Player' : playerName.trim();

    return SmoothEntrance(
      offset: const Offset(0, 6),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.actionPrimary,
          border: Border.all(color: AppColors.actionBorder, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.actionPrimaryForeground,
              size: 16,
            ),
            Flexible(
              child: Text(
                '$displayName Wins!',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.actionPrimaryForeground,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
