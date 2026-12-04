import 'dart:math' as math;

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/presentation/widgets/center_table/center_area.dart';
import 'package:card_game/features/offline/presentation/widgets/game_turn_indicator.dart';
import 'package:card_game/features/offline/presentation/widgets/game_winner_indicator.dart';
import 'package:card_game/features/offline/presentation/widgets/offline_animation_overlay.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_widget.dart';
import 'package:card_game/features/offline/presentation/widgets/user/user_widget.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableWidget extends StatelessWidget {
  const TableWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GameController>();
    final animController = Get.isRegistered<GameAnimationController>()
        ? Get.find<GameAnimationController>()
        : null;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.tableDark,
            AppColors.darkBlue,
            AppColors.tableDark,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxs,
            AppSpacing.lg,
            AppSpacing.xxs,
            AppSpacing.md,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Container(
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.tableDark,
                            AppColors.darkBlue,
                            AppColors.tableDark,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: constraints.maxWidth * 0.8,
                    height: constraints.maxHeight / 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.surfacePrimary.withValues(alpha: 0.8),
                          AppColors.surfaceElevated.withValues(alpha: 0.6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(150),
                      border: Border.all(
                        color: AppColors.borderSubtle,
                        width: 3,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.scrimStrong,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: constraints.maxWidth / 2,
                    child: RepaintBoundary(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: AppSpacing.md,
                          children: [
                            // Center area (deck and open pile)
                            Obx(() {
                              final table = controller.table;
                              return CenterArea(
                                remainingCards: table.remainingCards,
                                forwardCard: table.forwardCard,
                                canDraw: table.canDraw,
                                canTakeOpen: table.canTakeForward,
                                onDraw: controller.drawCard,
                                onTakeOpen: controller.takeForwardCard,
                                hiddenJoker: table.hiddenJoker,
                                openCard: table.openCard,
                              );
                            }),

                            // Turn indicator
                            Obx(() {
                              final table = controller.table;
                              final currentPlayer = table.opponents
                                  .firstWhereOrNull((p) => p.isCurrentTurn);
                              return table.actionState !=
                                      ActionState.gameFinished
                                  ? GameTurnIndicator(
                                      playerName: currentPlayer?.name ?? 'You',
                                      isPlayerTurn: !table.isOpponentTurn,
                                      actionState: table.actionState,
                                    )
                                  : GameWinnerIndicator(
                                      playerName: controller.winners.isNotEmpty
                                          ? controller.winners.first.name
                                          : '',
                                    );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentGeometry.topCenter,
                    child: Obx(() {
                      final players = controller.table.opponents;
                      if (players.length < 2) {
                        return const SizedBox.shrink();
                      }
                      return RepaintBoundary(
                        child: OpponentWidget(
                          player: players[1],
                          cardStackKey:
                              animController?.seatKeys[players[1].seat],
                          isGameEnded:
                              controller.table.actionState ==
                              ActionState.gameFinished,
                        ),
                      );
                    }),
                  ),
                  // Left opponent
                  Obx(() {
                    final players = controller.table.opponents;
                    if (players.length < 3) {
                      return const SizedBox.shrink();
                    }
                    return Align(
                      alignment: AlignmentGeometry.centerLeft,
                      child: RepaintBoundary(
                        child: OpponentWidget(
                          player: players[2],
                          cardStackKey:
                              animController?.seatKeys[players[2].seat],
                          rotation: -math.pi / 2,
                          isGameEnded:
                              controller.table.actionState ==
                              ActionState.gameFinished,
                        ),
                      ),
                    );
                  }),
                  // Right opponent
                  Obx(() {
                    final players = controller.table.opponents;
                    if (players.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Align(
                      alignment: AlignmentGeometry.centerRight,
                      child: RepaintBoundary(
                        child: OpponentWidget(
                          player: players[0],
                          cardStackKey:
                              animController?.seatKeys[players[0].seat],
                          rotation: math.pi / 2,
                          isGameEnded:
                              controller.table.actionState ==
                              ActionState.gameFinished,
                        ),
                      ),
                    );
                  }),
                  Align(
                    alignment: AlignmentGeometry.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: RepaintBoundary(
                        child: Obx(() {
                          final table = controller.table;
                          final animController =
                              Get.isRegistered<GameAnimationController>()
                              ? Get.find<GameAnimationController>()
                              : null;
                          final isBlocked =
                              (animController?.isAnimating.value ?? false) ||
                              (animController?.isDealing.value ?? false);
                          return IgnorePointer(
                            ignoring: isBlocked,
                            child: UserWidget(
                              state: table.actionState,
                              selectedCard: table.selectedCard,
                              onDraw: controller.drawCard,
                              onTakeOpen: controller.takeForwardCard,
                              onDiscard: controller.passSelectedCard,
                              onPlayAgain: controller.restart,
                              onExit: () {
                                controller.clearData();
                                Get.back();
                              },
                              onSort: controller.sortCards,
                              cards: controller.table.myCards,
                              canDeclare: !table.isOpponentTurn,
                              fourthCard: controller.players.first.fourthCard,
                              jokerUnlocked:
                                  controller.players.first.jokerUnlocked.value,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  GetBuilder<GameController>(
                    builder: (controller) {
                      return Align(
                        alignment: Alignment.topCenter,
                        child: RepaintBoundary(
                          child: ConfettiWidget(
                            confettiController: controller.confettiController,
                            blastDirectionality: BlastDirectionality.explosive,
                            shouldLoop: true,
                            numberOfParticles: 30,
                            gravity: 0.1,
                            colors: AppColors.colorsList,
                          ),
                        ),
                      );
                    },
                  ),
                  const OfflineAnimationOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
