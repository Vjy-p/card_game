import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/presentation/widgets/game_turn_indicator.dart';
import 'package:card_game/features/offline/presentation/widgets/game_winner_indicator.dart';
import 'package:card_game/features/offline/presentation/widgets/table/center_table/center_area.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class TableCenterWidget extends GetView<GameController> {
  const TableCenterWidget({super.key, required this.constraints});
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: constraints.maxWidth / 2,
      child: RepaintBoundary(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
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
                final currentPlayer = table.opponents.firstWhereOrNull(
                  (p) => p.isCurrentTurn,
                );
                return table.actionState != ActionState.gameFinished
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
    );
  }
}
