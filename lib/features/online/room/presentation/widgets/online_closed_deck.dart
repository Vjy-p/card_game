import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:flutter/material.dart';

class OnlineClosedDeck extends StatefulWidget {
  const OnlineClosedDeck({
    super.key,
    required this.remainingCards,
    required this.enabled,
    required this.onTap,
  });

  final int remainingCards;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<OnlineClosedDeck> createState() => _OnlineClosedDeckState();
}

class _OnlineClosedDeckState extends State<OnlineClosedDeck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: AppMotion.fast, vsync: this);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.emphasizedCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.enabled || widget.remainingCards <= 0) return;
    _controller.forward().then((_) {
      if (mounted) _controller.reverse();
    });
    widget.onTap();
  }

  void _setHovered(bool value) {
    if (!widget.enabled && value) return;
    setState(() => _isHovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = CardDimensions.width(context);
    final cardHeight = CardDimensions.height(context);
    const stackCount = 8;
    const stackOffset = 3.5;
    final visibleCards = widget.remainingCards >= stackCount
        ? stackCount
        : widget.remainingCards;

    return SmoothEntrance(
      offset: const Offset(0, -10),
      duration: AppMotion.standard,
      child: Tooltip(
        message: widget.enabled
            ? 'Draw a card (${widget.remainingCards})'
            : '${widget.remainingCards} cards left',
        child: MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          cursor: widget.enabled
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: GestureDetector(
            onTap: _handleTap,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: child,
                );
              },
              child: AnimatedOpacity(
                opacity: widget.enabled ? 1.0 : 0.55,
                duration: AppMotion.fast,
                child: AnimatedScale(
                  scale: _isHovered && widget.enabled ? 1.04 : 1.0,
                  duration: AppMotion.fast,
                  curve: AppMotion.standardCurve,
                  child: SizedBox(
                    width: cardWidth + (stackOffset * (stackCount - 1)),
                    height: cardHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      children: List.generate(visibleCards, (index) {
                        final isTop = index == visibleCards - 1;
                        return Positioned(
                          left: index * stackOffset,
                          child: Container(
                            width: cardWidth,
                            height: cardHeight,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackBase,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isTop && widget.enabled
                                    ? AppColors.actionBorder
                                    : AppColors.cardBackBorder,
                                width: isTop && widget.enabled ? 1.5 : 1.0,
                              ),
                              boxShadow: isTop
                                  ? [
                                      BoxShadow(
                                        color: widget.enabled
                                            ? AppColors.actionPrimary
                                                  .withValues(alpha: 0.35)
                                            : AppColors.cardShadow,
                                        blurRadius: widget.enabled ? 12 : 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: const CardBack(),
                          ),
                        );
                      }),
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
