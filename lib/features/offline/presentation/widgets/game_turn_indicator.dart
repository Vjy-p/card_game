import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:material_ui/material_ui.dart';

class GameTurnIndicator extends StatelessWidget {
  const GameTurnIndicator({
    super.key,
    required this.playerName,
    required this.isPlayerTurn,
    this.actionState,
  });

  final String playerName;
  final bool isPlayerTurn;
  final ActionState? actionState;

  String get _label {
    if (!isPlayerTurn) return '$playerName\'s Turn';
    return switch (actionState) {
      ActionState.waitingToDraw => 'Your Turn • Draw a card',
      ActionState.waitingToDiscard => 'Your Turn • Discard a card',
      _ => '$playerName\'s Turn',
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = _label;

    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.standardCurve,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isPlayerTurn
            ? AppColors.actionPrimary
            : AppColors.scrimDark,
        border: Border.all(
          color: isPlayerTurn ? AppColors.actionBorder : AppColors.textMuted,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AnimatedSwitcher(
        duration: AppMotion.fast,
        switchInCurve: AppMotion.standardCurve,
        child: Row(
          key: ValueKey(text),
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            if (isPlayerTurn)
              const Icon(
                Icons.circle,
                color: AppColors.actionPrimaryForeground,
                size: 8,
              ),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isPlayerTurn
                      ? AppColors.actionPrimaryForeground
                      : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
