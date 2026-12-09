import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/presentation/widgets/user/online_declare_bottomsheet.dart';
import 'package:card_game/features/online/room/presentation/widgets/user/online_fourth_card_bottomsheet.dart';
import 'package:get/get.dart';
import 'package:glass/glass.dart';
import 'package:material_ui/material_ui.dart';

class OnlineActionBar extends GetView<OnlineGameController> {
  const OnlineActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canDiscard = controller.canDiscard;
      final jokerUnlocked = controller.jokerUnlocked.value;
      final canUnlockFourth = !jokerUnlocked && controller.isMyTurn;

      return Container(
        key: controller.actionBarKey,
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            width: 1.5,
            color: AppColors.lightSurface.withValues(alpha: 0.1),
          ),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: AnimatedSwitcher(
          duration: AppMotion.standard,
          switchInCurve: AppMotion.standardCurve,
          child: controller.gameEnded
              ? Row(
                  key: const ValueKey('online_ended_bar'),
                  spacing: AppSpacing.lg,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: ActionButton(
                        onPressed: () {
                          controller.clearData();
                          AppRoute.home.offAll();
                        },
                        label: 'Home',
                        icon: Icon(
                          Icons.home,
                          size: 20,
                          color: AppColors.lightBackground.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ActionButton(
                        highlighted: true,
                        onPressed: () {
                          AppRoute.onlineRanking.go();
                        },
                        label: 'Winners',
                        icon: const Icon(
                          Icons.grade,
                          size: 20,
                          color: AppColors.actionPrimaryForeground,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  key: const ValueKey('online_active_bar'),
                  spacing: AppSpacing.lg,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: ActionButton(
                        highlighted: canDiscard,
                        onPressed: canDiscard
                            ? () {
                                controller.discardCard(
                                  cardId: controller.selectedCard.value!.id,
                                );
                              }
                            : null,
                        label: 'Discard',
                        icon: Icon(
                          Icons.transform,
                          size: 20,
                          color: canDiscard
                              ? AppColors.actionPrimaryForeground
                              : AppColors.lightBackground.withValues(
                                  alpha: 0.7,
                                ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ActionButton(
                        onPressed: controller.myHand.isNotEmpty
                            ? () => controller.sort()
                            : null,
                        label: 'Sort',
                        icon: Icon(
                          Icons.sort_by_alpha,
                          size: 20,
                          color: AppColors.lightBackground.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ActionButton(
                        onPressed: controller.isMyTurn
                            ? () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: AppColors.transparent,
                                  builder: (context) =>
                                      OnlineDeclareBottomsheet(
                                        cards: controller.myHand,
                                        fourthCard: controller.fourthCard,
                                      ),
                                );
                              }
                            : null,
                        label: 'Group',
                        icon: Icon(
                          Icons.category,
                          size: 20,
                          color: AppColors.lightBackground.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ActionButton(
                        onPressed: canUnlockFourth
                            ? () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: AppColors.transparent,
                                  builder: (context) =>
                                      OnlineFourthCardBottomsheet(
                                        cards: controller.myHand,
                                      ),
                                );
                              }
                            : null,
                        label: jokerUnlocked ? 'Unlocked' : '4th card',
                        icon: Icon(
                          jokerUnlocked
                              ? Icons.verified_rounded
                              : Icons.check_circle,
                          size: 20,
                          color: jokerUnlocked
                              ? AppColors.actionAccentLight
                              : AppColors.lightBackground.withValues(
                                  alpha: 0.7,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ).asGlass(
        blurX: 4,
        blurY: 4,
        tintColor: AppColors.backgroundSecondary,
        clipBorderRadius: BorderRadius.circular(AppRadius.sm),
      );
    });
  }
}
