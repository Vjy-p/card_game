import 'dart:math' as math;

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/models/player_status.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_avatar.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_card_stack.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_thinking.dart';
import 'package:flutter/material.dart';

class OpponentWidget extends StatelessWidget {
  const OpponentWidget({
    super.key,
    required this.player,
    this.rotation = 0,
    required this.isGameEnded,
  });

  final PlayerStatus player;
  final double rotation;
  final bool isGameEnded;

  static const double _thinkingSlotHeight = 20;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        OpponentAvatar(
          name: player.name,
          isCurrentTurn: player.isCurrentTurn,
          isJokerUnlocked: player.isJokerUnlocked,
          isGameEnded: isGameEnded,
        ),
        const SizedBox(height: AppSpacing.xxs),
        OpponentCardStack(cardCount: player.cardCount),
        const SizedBox(height: AppSpacing.xxs),
        SizedBox(
          height: _thinkingSlotHeight,
          child: Center(
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  alignment: Alignment.center,
                  children: [...previousChildren, ?currentChild],
                );
              },
              child: player.isThinking && !isGameEnded
                  ? const FittedBox(
                      key: ValueKey('thinking'),
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: OpponentThinking(),
                    )
                  : const SizedBox.shrink(key: ValueKey('idle')),
            ),
          ),
        ),
        if (player.hasWon)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xxs),
            child: Icon(Icons.emoji_events, color: AppColors.gold),
          ),
      ],
    );

    const quarterTurn = math.pi / 2;
    final nearestQuarterTurns = (rotation / quarterTurn).round();
    final isQuarterTurn =
        (rotation - nearestQuarterTurns * quarterTurn).abs() < 1e-3;

    // Quarter-turn seats use RotatedBox so layout bounds match visual rotation.
    final rotated = isQuarterTurn
        ? RotatedBox(quarterTurns: nearestQuarterTurns, child: content)
        : Transform.rotate(
            angle: rotation,
            alignment: Alignment.center,
            child: content,
          );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: rotated,
    );
  }
}
