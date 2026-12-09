import 'dart:math' as math;

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:material_ui/material_ui.dart';

class OpponentCardStack extends StatelessWidget {
  final int cardCount;
  const OpponentCardStack({super.key, required this.cardCount});

  static const double _cardWidth = 24;
  static const double _cardHeight = 34;
  static const double _overlapStep = 3.5;

  @override
  Widget build(BuildContext context) {
    final stackWidth = cardCount <= 0
        ? 0.0
        : _cardWidth + (cardCount - 1) * _overlapStep;

    return SizedBox(
      width: math.max(80, stackWidth),
      height: 36,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.center,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        child: cardCount <= 0
            ? const SizedBox.shrink(key: ValueKey(0))
            : SizedBox(
                key: ValueKey(cardCount),
                width: stackWidth,
                height: _cardHeight,
                child: Stack(
                  children: List.generate(cardCount, (index) {
                    return Positioned(
                      left: index * _overlapStep,
                      top: 0,
                      child: Container(
                        width: _cardWidth,
                        height: _cardHeight,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackBase,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColors.cardBackBorder,
                            width: 0.5,
                          ),
                        ),
                        child: const CardBack(),
                      ),
                    );
                  }),
                ),
              ),
      ),
    );
  }
}
