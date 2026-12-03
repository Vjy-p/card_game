import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/home/models/home_state.dart';
import 'package:card_game/features/home/presentation/widgets/home_action_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrimaryActions extends StatelessWidget {
  const PrimaryActions({
    super.key,
    required this.controller,
    required this.onAction,
  });

  final HomeController controller;
  final ValueChanged<HomePrimaryAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        spacing: AppSpacing.md,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              'CHOOSE YOUR GAME',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SmoothEntrance(
            delayFraction: 0,
            child: HomeActionCard(
              title: 'Play Offline',
              subtitle: 'Practice against AI.',
              icon: Icons.smart_toy_outlined,
              isPrimary: true,
              isPending:
                  controller.pendingAction.value ==
                  HomePrimaryAction.playOffline,
              onPressed: controller.isBusy
                  ? null
                  : () => onAction(HomePrimaryAction.playOffline),
            ),
          ),
          SmoothEntrance(
            delayFraction: 0.12,
            child: HomeActionCard(
              title: 'Play Online',
              subtitle: 'Find three players and start automatically.',
              icon: Icons.public_rounded,
              // isPrimary: true,
              isPending:
                  controller.pendingAction.value ==
                  HomePrimaryAction.playOnline,
              onPressed: controller.isBusy
                  ? null
                  : () => onAction(HomePrimaryAction.playOnline),
            ),
          ),
          SmoothEntrance(
            delayFraction: 0.24,
            child: HomeActionCard(
              title: 'Create Private Table',
              subtitle: 'Choose the table size and invite friends.',
              icon: Icons.add_circle_outline_rounded,
              isPending:
                  controller.pendingAction.value ==
                  HomePrimaryAction.createTable,
              onPressed: controller.isBusy
                  ? null
                  : () => onAction(HomePrimaryAction.createTable),
            ),
          ),
          SmoothEntrance(
            delayFraction: 0.36,
            child: HomeActionCard(
              title: 'Join Table',
              subtitle: 'Enter room code.',
              icon: Icons.login_rounded,
              isPending:
                  controller.pendingAction.value == HomePrimaryAction.joinTable,
              onPressed: controller.isBusy
                  ? null
                  : () => onAction(HomePrimaryAction.joinTable),
            ),
          ),
        ],
      );
    });
  }
}
