import 'dart:math' as math;

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/presentation/widgets/offline_animation_overlay.dart';
import 'package:card_game/features/offline/presentation/widgets/opponent/opponent_widget.dart';
import 'package:card_game/features/offline/presentation/widgets/table/table_bottom_user_widget.dart';
import 'package:card_game/features/offline/presentation/widgets/table/table_center_widget.dart';
import 'package:card_game/features/offline/presentation/widgets/table/table_confetti_widget.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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
      alignment: Alignment.center,
      child: SafeArea(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1120),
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
                  tableBgWidget(constraints: constraints),
                  TableCenterWidget(constraints: constraints),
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
                  TableBottomUserWidget(constraints: constraints),
                  const TableConfettiWidget(),
                  const OfflineAnimationOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget tableBgWidget({required BoxConstraints constraints}) {
    return Container(
      width: constraints.maxWidth * 0.8,
      height: constraints.maxHeight / 1.5,
      margin: const EdgeInsets.only(bottom: 20),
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
        border: Border.all(color: AppColors.borderSubtle, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.scrimStrong,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
    );
  }
}
