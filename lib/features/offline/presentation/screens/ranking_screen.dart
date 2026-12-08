import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_face.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RankingScreen extends GetView<GameController> {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CustomBackButton(),
        title: const Text('Winners'),
      ),
      body: Align(
        alignment: AlignmentGeometry.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView.separated(
            itemCount: controller.winners.length,
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            itemBuilder: (context, index) {
              final player = controller.winners[index];
              final isFirst = index == 0;
              final handWidth = player.hand.isEmpty
                  ? 65.0
                  : 65.0 + (player.hand.length - 1) * 26.0;

              return SmoothEntrance(
                delayFraction: (index * 0.08).clamp(0.0, 0.35),
                child: ExpansionTile(
                  initiallyExpanded: isFirst,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: isFirst
                          ? AppColors.actionPrimary.withValues(alpha: 0.6)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: isFirst
                          ? AppColors.actionPrimary.withValues(alpha: 0.5)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  dense: true,
                  backgroundColor: AppColors.surfaceElevated,
                  collapsedBackgroundColor: AppColors.surfacePrimary,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: isFirst
                        ? AppColors.gold
                        : AppColors.backgroundSecondary,
                    child: isFirst
                        ? const Icon(
                            Icons.emoji_events_rounded,
                            color: AppColors.cardSurface,
                            size: 18,
                          )
                        : Text(
                            '#${index + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                  ),
                  title: Text(
                    player.name,
                    style: TextStyle(
                      fontSize: 16,
                      color: isFirst ? AppColors.gold : AppColors.textSecondary,
                      fontWeight: isFirst ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  trailing: Text(
                    '${player.score} pts',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isFirst
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: SizedBox(
                        width: handWidth,
                        height: 105,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: List.generate(player.hand.length, (i) {
                            return Positioned(
                              top: 0,
                              left: i * 26.0,
                              child: SizedBox(
                                width: 65,
                                child: AspectRatio(
                                  aspectRatio: 0.656,
                                  child: CardFace(card: player.hand[i]),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            separatorBuilder: (context, index) {
              return const SizedBox(height: AppSpacing.sm);
            },
          ),
        ),
      ),
      bottomNavigationBar: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: BottomAppBar(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ActionButton(
                      onPressed: () {
                        controller.clearData();
                        AppRoute.home.offAll();
                      },
                      label: 'Home',
                      icon: const Icon(Icons.home_rounded, size: 18),
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      highlighted: true,
                      onPressed: () async {
                        Get.back();
                        await controller.restart();
                      },
                      label: 'Play again',
                      icon: const Icon(
                        Icons.restart_alt,
                        size: 18,
                        color: AppColors.actionPrimaryForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
