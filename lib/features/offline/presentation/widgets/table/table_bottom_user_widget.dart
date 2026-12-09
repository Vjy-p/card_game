import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/presentation/widgets/user/user_widget.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class TableBottomUserWidget extends GetView<GameController> {
  const TableBottomUserWidget({super.key, required this.constraints});
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentGeometry.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: RepaintBoundary(
          child: Obx(() {
            final table = controller.table;
            final animController = Get.isRegistered<GameAnimationController>()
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
                jokerUnlocked: controller.players.first.jokerUnlocked.value,
              ),
            );
          }),
        ),
      ),
    );
  }
}
