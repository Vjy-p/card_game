import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:flutter/material.dart';

class HowToPlayWidget extends StatelessWidget {
  const HowToPlayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'HOW TO WIN',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1.1,
          ),
        ),
        SmoothEntrance(
          delayFraction: 0.25,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.style_rounded,
                    color: AppColors.actionAccentLight,
                    size: 32,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Build 3 + 3 + 3 + 4',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        if (i > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            child: Text(
                              '+',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  i == 3 ? '4' : '3',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: AppColors.actionAccentLight,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                Text(
                                  'cards',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Match cards by rank. Reveal a natural four-of-a-kind to unlock your hidden joker advantage.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // OutlinedButton.icon(
                  //   onPressed: null,
                  //   icon: const Icon(Icons.menu_book_outlined),
                  //   label: const Text('How to Play'),
                  // ),
                ],
              ),
            ),
          ),
        ),
        // const SizedBox(height: AppSpacing.lg),
        // Card(
        //   child: ListTile(
        //     leading: const Icon(
        //       Icons.history_rounded,
        //       color: AppColors.actionPrimary,
        //     ),
        //     title: const Text('Recent games'),
        //     subtitle: const Text('Your game history will appear here.'),
        //   ),
        // ),
      ],
    );
  }
}
