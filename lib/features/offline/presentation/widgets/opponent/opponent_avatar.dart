import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/features/online/room/presentation/widgets/turn_glow_widget.dart';
import 'package:glass/glass.dart';
import 'package:material_ui/material_ui.dart';

class OpponentAvatar extends StatelessWidget {
  const OpponentAvatar({
    super.key,
    required this.name,
    required this.isCurrentTurn,
    required this.isJokerUnlocked,
    required this.isGameEnded,
  });

  final String name;
  final bool isCurrentTurn;
  final bool isJokerUnlocked;
  final bool isGameEnded;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'P';

    return Stack(
      alignment: Alignment.center,
      children: [
        TurnGlow(
          active: isCurrentTurn && !isGameEnded,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: isCurrentTurn && !isGameEnded
                  ? AppColors.warning
                  : AppColors.tableDark,
              child: isCurrentTurn && !isGameEnded
                  ? Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.actionPrimaryForeground,
                      ),
                    )
                  : const Icon(Icons.person_outline),
            ),
          ),
        ),
        if (isJokerUnlocked)
          Positioned(
            top: 0,
            right: 0,
            child: Icon(
              Icons.visibility,
              color: AppColors.actionPrimary.withValues(alpha: 0.8),
              size: 18,
            ).asGlass(
              clipBorderRadius: BorderRadius.circular(12),
              tintColor: AppColors.accent,
            ),
          ),
      ],
    );
  }
}
