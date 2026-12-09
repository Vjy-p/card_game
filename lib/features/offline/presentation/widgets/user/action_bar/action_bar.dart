import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/models/action_state.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/declare_card_sheet.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/fourth_card_bottom_sheet.dart';
import 'package:get/get.dart';
import 'package:glass/glass.dart';
import 'package:material_ui/material_ui.dart';

class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    required this.state,
    required this.selectedCard,
    required this.onDraw,
    required this.onTakeOpen,
    required this.onDiscard,
    required this.onPlayAgain,
    required this.onExit,
    required this.onSort,
    required this.cards,
    required this.canDeclare,
    required this.fourthCard,
    this.jokerUnlocked = false,
  });

  final ActionState state;
  final PlayingCard? selectedCard;

  final VoidCallback onDraw;
  final VoidCallback onTakeOpen;
  final VoidCallback onDiscard;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;
  final VoidCallback onSort;
  final List<PlayingCard> cards;
  final List<PlayingCard> fourthCard;
  final bool canDeclare;
  final bool jokerUnlocked;

  @override
  Widget build(BuildContext context) {
    final canDiscard =
        state == ActionState.waitingToDiscard && selectedCard != null;
    final canUnlockFourth =
        !jokerUnlocked &&
        state != ActionState.opponentTurn &&
        state != ActionState.gameFinished;

    final anim = Get.isRegistered<GameAnimationController>()
        ? Get.find<GameAnimationController>()
        : null;

    return Container(
      key: anim?.actionBarKey,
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
        child: (state != ActionState.gameFinished)
            ? Row(
                key: const ValueKey('active_bar'),
                spacing: AppSpacing.md,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: ActionButton(
                      highlighted: canDiscard,
                      onPressed: canDiscard ? onDiscard : null,
                      label: 'Discard',
                      icon: Icon(
                        Icons.transform,
                        size: 20,
                        color: canDiscard
                            ? AppColors.actionPrimaryForeground
                            : AppColors.lightBackground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      onPressed: cards.isNotEmpty ? onSort : null,
                      label: 'Sort',
                      icon: Icon(
                        Icons.sort_by_alpha,
                        size: 20,
                        color: AppColors.lightBackground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      onPressed: canDeclare
                          ? () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: AppColors.transparent,
                                builder: (context) => DeclareCardSheet(
                                  cards: cards,
                                  fourthCard: fourthCard,
                                ),
                              );
                            }
                          : null,
                      label: 'Group',
                      icon: Icon(
                        Icons.category,
                        size: 20,
                        color: AppColors.lightBackground.withValues(alpha: 0.7),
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
                                    FourthCardBottomSheet(cards: cards),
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
                            : AppColors.lightBackground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                key: const ValueKey('finished_bar'),
                spacing: AppSpacing.lg,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: ActionButton(
                      onPressed: onExit,
                      label: 'Home',
                      icon: Icon(
                        Icons.home,
                        size: 20,
                        color: AppColors.lightBackground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      onPressed: () {
                        AppRoute.offlineRanking.go();
                      },
                      label: 'Winners',
                      icon: Icon(
                        Icons.grade,
                        size: 20,
                        color: AppColors.lightBackground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      highlighted: true,
                      onPressed: onPlayAgain,
                      label: 'Play again',
                      icon: const Icon(
                        Icons.refresh,
                        size: 20,
                        color: AppColors.actionPrimaryForeground,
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
  }
}
