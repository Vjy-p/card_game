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
          Text(
            'CHOOSE YOUR GAME',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 1.1,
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
              subtitle: 'Quick match, create a table, or join by code.',
              icon: Icons.public_rounded,
              isPending:
                  controller.pendingAction.value ==
                  HomePrimaryAction.playOnline,
              onPressed: controller.isBusy
                  ? null
                  : () => onAction(HomePrimaryAction.playOnline),
            ),
          ),
        ],
      );
    });
  }
}
