import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/online_player_view_data.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_player_card_widget.dart';
import 'package:flutter/material.dart';

class OnlineOpenCard extends StatefulWidget {
  const OnlineOpenCard({
    super.key,
    required this.card,
    required this.enabled,
    required this.onTap,
  });

  final CardModel? card;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<OnlineOpenCard> createState() => _OnlineOpenCardState();
}

class _OnlineOpenCardState extends State<OnlineOpenCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.card == null) {
      return SizedBox(
        height: CardDimensions.height(context),
        width: CardDimensions.width(context),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: AppColors.textMuted.withValues(alpha: 0.3),
              width: 2,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
          child: Center(
            child: Text(
              'Empty',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                fontSize: 10,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: CardDimensions.height(context),
      child: Tooltip(
        message: widget.enabled ? 'Take open card' : 'Cannot take card',
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          cursor: widget.enabled
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: AnimatedPressScale(
            enabled: widget.enabled,
            child: GestureDetector(
              onTap: widget.enabled ? widget.onTap : null,
              child: AnimatedOpacity(
                opacity: widget.enabled ? 1.0 : 0.5,
                duration: AppMotion.fast,
                child: AnimatedScale(
                  scale: _isHovered && widget.enabled ? 1.06 : 1.0,
                  duration: AppMotion.fast,
                  curve: AppMotion.standardCurve,
                  child: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    switchInCurve: AppMotion.standardCurve,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.88,
                          end: 1.0,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Container(
                      key: ValueKey(widget.card!.id),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        boxShadow: [
                          BoxShadow(
                            color: widget.enabled
                                ? AppColors.actionPrimary.withValues(alpha: 0.4)
                                : AppColors.cardShadow,
                            blurRadius: _isHovered && widget.enabled ? 12 : 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: OnlinePlayerCardWidget(
                        data: OnlinePlayerViewData(
                          card: widget.card!,
                          selected: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
