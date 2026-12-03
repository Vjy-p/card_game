import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:flutter/material.dart';
import 'package:glass/glass.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.onPressed,
    required this.label,
    required this.icon,
    this.highlighted = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final Widget icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return AnimatedPressScale(
      enabled: enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.45,
        duration: AppMotion.fast,
        child:
            MaterialButton(
              minWidth: 40,
              onPressed: onPressed,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppRadius.sm,
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.comfortable,
              color: highlighted && enabled
                  ? AppColors.actionPrimary
                  : AppColors.surfacePrimary.withValues(alpha: 0.75),
              disabledColor: AppColors.lightTextSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                side: highlighted && enabled
                    ? const BorderSide(
                        color: AppColors.actionBorder,
                        width: 1.2,
                      )
                    : BorderSide.none,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.xxs,
                children: [
                  icon,
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: highlighted && enabled
                          ? AppColors.actionPrimaryForeground
                          : AppColors.textPrimary.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: highlighted && enabled
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ).asGlass(
              blurX: 4,
              blurY: 4,
              tintColor: AppColors.textPrimary,
              clipBorderRadius: BorderRadius.circular(AppRadius.sm),
            ),
      ),
    );
  }
}
