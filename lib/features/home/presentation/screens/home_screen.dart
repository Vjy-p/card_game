import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/ads/presentation/widgets/banner_ad_widget.dart';
import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/home/models/home_state.dart';
import 'package:card_game/features/home/presentation/widgets/home_app_bar_widget.dart';
import 'package:card_game/features/home/presentation/widgets/home_footer_widget.dart';
import 'package:card_game/features/home/presentation/widgets/home_rejoin_widget.dart';
import 'package:card_game/features/home/presentation/widgets/how_to_play_widget.dart';
import 'package:card_game/features/home/presentation/widgets/primary_actions.dart';
import 'package:card_game/features/offline/controllers/ai_controller.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_config.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/online/room/controllers/join_table_controller.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  void _handleAction(HomePrimaryAction action) {
    if (controller.isBusy) return;
    controller.beginAction(action);
    if (!Get.isRegistered<GameAnimationController>()) {
      Get.lazyPut(() => GameAnimationController());
    }
    if (!Get.isRegistered<AIController>()) {
      Get.lazyPut(
        () => AIController(engine: GameEngine(config: const GameConfig())),
      );
    }

    if (action == HomePrimaryAction.playOffline) {
      controller.completeAction();
      AppRoute.offline.go();
      return;
    }

    if (action == HomePrimaryAction.playOnline) {
      if (!Get.isRegistered<JoinTableController>()) {
        Get.lazyPut<JoinTableController>(() => JoinTableController());
      }
      controller.completeAction();
      AppRoute.publicMatchmaking.go();
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bool isExit = await openExitDialog();
        if (isExit) {
          await SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 840;
                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    HomeAppBarWidget(wide: wide),
                    HomeRejoinWidget(wide: wide),
                    SliverToBoxAdapter(
                      child: BannerAdWidget(
                        horizontalPadding: wide
                            ? AppSpacing.xxl
                            : AppSpacing.sm,
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        wide ? AppSpacing.xxl : AppSpacing.sm,
                        wide ? AppRadius.xl : AppSpacing.md,
                        wide ? AppSpacing.xxl : AppSpacing.sm,
                        wide ? AppSpacing.xxxl * 4 : AppSpacing.xxl,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: PrimaryActions(
                                      controller: controller,
                                      onAction: (action) =>
                                          _handleAction(action),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xl),
                                  const Expanded(
                                    flex: 5,
                                    child: HowToPlayWidget(),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  PrimaryActions(
                                    controller: controller,
                                    onAction: (action) => _handleAction(action),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  const HowToPlayWidget(),
                                ],
                              ),
                      ),
                    ),
                    const HomeFooterWidget(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> openExitDialog() async {
    final result = await Get.dialog<bool>(
      Dialog(
        backgroundColor: AppColors.backgroundSecondary,
        insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        constraints: AppTheme.dialogConstraints(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xxxl,
            children: [
              const Text(
                'Are you sure to exit?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Row(
                spacing: AppSpacing.sm,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ActionButton(
                      onPressed: () {
                        Get.back(result: false);
                      },
                      label: 'Cancel',
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      onPressed: () async {
                        Get.back(result: true);
                      },
                      label: 'Exit',
                      icon: const Icon(Icons.restart_alt, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }
}
