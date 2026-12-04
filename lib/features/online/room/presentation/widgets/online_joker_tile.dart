import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/online_player_view_data.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_player_card_widget.dart';
import 'package:flutter/material.dart';

class OnlineJokerTile extends StatefulWidget {
  const OnlineJokerTile({
    super.key,
    required this.card,
    required this.enabled,
    required this.onTap,
  });

  final CardModel? card;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<OnlineJokerTile> createState() => _OnlineJokerTileState();
}

class _OnlineJokerTileState extends State<OnlineJokerTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.card == null && widget.enabled) {
      return SizedBox(
        width: CardDimensions.width(context),
        height: CardDimensions.height(context),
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

    return SmoothEntrance(
      delayFraction: 0.15,
      offset: const Offset(0, -8),
      child: Tooltip(
        message: widget.enabled
            ? 'Hidden Joker unlocked'
            : 'Unlock with a 4-of-a-kind set',
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedPressScale(
            child: GestureDetector(
              onTap: widget.onTap,
              child: AnimatedOpacity(
                opacity: widget.enabled ? 1.0 : 0.65,
                duration: AppMotion.fast,
                child: AnimatedScale(
                  scale: _isHovered && widget.enabled ? 1.06 : 1.0,
                  duration: AppMotion.fast,
                  curve: AppMotion.standardCurve,
                  child: AnimatedSwitcher(
                    duration: AppMotion.standard,
                    switchInCurve: Curves.easeOutBack,
                    child: Container(
                      key: ValueKey(
                        '${widget.card?.id ?? 'hidden_joker'}_${widget.enabled}',
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        boxShadow: [
                          BoxShadow(
                            color: widget.enabled
                                ? AppColors.actionPrimary.withValues(alpha: 0.45)
                                : AppColors.cardShadow,
                            blurRadius: widget.enabled ? 12 : 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: OnlinePlayerCardWidget(
                        data: OnlinePlayerViewData(
                          card: widget.card,
                          selected: false,
                          faceUp: widget.enabled && widget.card != null,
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
