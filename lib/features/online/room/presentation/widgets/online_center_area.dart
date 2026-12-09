import 'dart:developer';

import 'package:card_game/core/responsive/get_device.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:card_game/features/offline/presentation/widgets/table/center_table/discard_stack_placeholder.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_closed_deck.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_joker_tile.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_open_card.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class OnlineTableCenterArea extends GetView<OnlineGameController> {
  const OnlineTableCenterArea({super.key, required this.constraints});
  final BoxConstraints constraints;
  @override
  Widget build(BuildContext context) {
    final isMobile = GetDevice.isMobile(context);
    final isTablet = GetDevice.isTablet(context);

    final double cardHeight = CardDimensions.height(context);

    return SizedBox(
      width: constraints.maxWidth / 2,
      child: RepaintBoundary(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              Container(
                constraints: kIsWeb
                    ? BoxConstraints(maxWidth: Get.width / 2)
                    : null,
                padding: const EdgeInsets.all(AppSpacing.lg),
                // decoration: BoxDecoration(
                //   color: AppColors.backgroundSecondary,
                //   gradient: LinearGradient(
                //     begin: Alignment.topLeft,
                //     end: Alignment.bottomRight,
                //     colors: [
                //       AppColors.surfacePrimary.withValues(alpha: 0.8),
                //       AppColors.surfaceElevated.withValues(alpha: 0.6),
                //     ],
                //   ),
                //   border: Border.all(
                //     color: AppColors.lightGreen.withValues(alpha: 0.4),
                //     width: 1.5,
                //   ),
                //   borderRadius: BorderRadius.circular(AppRadius.lg),
                //   boxShadow: const [
                //     BoxShadow(
                //       color: AppColors.scrimStrong,
                //       blurRadius: 12,
                //       offset: Offset(0, 4),
                //     ),
                //   ],
                // ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.lg,
                  children: [
                    if (isMobile)
                      _buildMobileLayout(cardHeight)
                    else if (isTablet)
                      _buildTabletLayout(cardHeight)
                    else
                      _buildDesktopLayout(cardHeight),
                  ],
                ),
              ),
              Obx(() {
                final isMyTurn = controller.isMyTurn;
                final label = controller.gameEnded
                    ? 'Game Finished'
                    : isMyTurn
                    ? 'Your Turn • ${controller.turnPhase == 'must_draw' ? 'Draw a card' : 'Discard a card'}'
                    : controller.phaseInstructions;

                return AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.standardCurve,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: isMyTurn && !controller.gameEnded
                        ? AppColors.actionPrimary
                        : AppColors.scrimDark,
                    border: Border.all(
                      color: isMyTurn && !controller.gameEnded
                          ? AppColors.actionBorder
                          : AppColors.textMuted,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    child: Row(
                      key: ValueKey(label),
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.xs,
                      children: [
                        if (isMyTurn && !controller.gameEnded)
                          const Icon(
                            Icons.circle,
                            color: AppColors.actionPrimaryForeground,
                            size: 8,
                          ),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: isMyTurn && !controller.gameEnded
                                      ? AppColors.actionPrimaryForeground
                                      : AppColors.textMuted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(double cardHeight) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.md,
      children: [
        _buildDeckSection(),
        IntrinsicHeight(
          child: Row(
            spacing: AppSpacing.sm,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Obx(() {
                      return OnlineJokerTile(
                        card: controller.joker.value,
                        enabled: controller.jokerUnlocked.value,
                        onTap: () {
                          log('on joker tap ${controller.jokerUnlocked.value}');
                          if (!controller.jokerUnlocked.value) {
                            customToast(message: 'Need a 4th card set');
                          }
                        },
                      );
                    }),
                  ],
                ),
              ),
              Expanded(child: _buildDiscardSection()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(double cardHeight) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        _buildDeckSection(),
        IntrinsicHeight(
          child: Row(
            spacing: AppSpacing.lg,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: Obx(() {
                  return OnlineJokerTile(
                    card: controller.joker.value,
                    enabled: controller.jokerUnlocked.value,
                    onTap: () {
                      log('on joker tap ${controller.jokerUnlocked.value}');
                      if (!controller.jokerUnlocked.value) {
                        customToast(message: 'Need a 4th card set');
                      }
                    },
                  );
                }),
              ),
              Expanded(child: _buildDiscardSection()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(double cardHeight) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: cardHeight),
      child: Row(
        spacing: AppSpacing.xxl,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: _buildDeckSection()),
          Expanded(
            child: Row(
              children: [
                Obx(() {
                  return OnlineJokerTile(
                    card: controller.joker.value,
                    enabled: controller.jokerUnlocked.value,
                    onTap: () {
                      log('on joker tap ${controller.jokerUnlocked.value}');
                      if (!controller.jokerUnlocked.value) {
                        customToast(message: 'Need a 4th card set');
                      }
                    },
                  );
                }),
              ],
            ),
          ),
          Expanded(child: _buildDiscardSection()),
        ],
      ),
    );
  }

  Widget _buildDeckSection() {
    return Obx(() {
      return Container(
        key: controller.deckKey,
        child: OnlineClosedDeck(
          remainingCards: controller.drawPileCount.value,
          enabled: controller.canDraw,
          onTap: () => controller.drawFromDeck(),
        ),
      );
    });
  }

  Widget _buildDiscardSection() {
    return Container(
      key: controller.openCardKey,
      child: Obx(() {
        final currentOpen = controller.openCard.value;
        final suppressedId = controller.suppressedOpenCardId.value;
        final displayCard =
            currentOpen != null && suppressedId == currentOpen.id
            ? controller.fallbackOpenCard
            : currentOpen;
        final isEnabled =
            displayCard != null &&
            suppressedId != currentOpen?.id &&
            controller.canDraw;

        return displayCard != null
            ? OnlineOpenCard(
                card: displayCard,
                enabled: isEnabled,
                onTap: () {
                  controller.pickOpenCard(card: displayCard);
                },
              )
            : const DiscardStackPlaceholder(isVisible: true);
      }),
    );
  }
}
