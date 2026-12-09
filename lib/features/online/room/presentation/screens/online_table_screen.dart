import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/features/ads/presentation/widgets/banner_ad_widget.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/models/seat_player.dart';
import 'package:card_game/features/online/room/presentation/widgets/animations/card_animation_overlay.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_center_area.dart';
import 'package:card_game/features/online/room/presentation/widgets/player_widget.dart';
import 'package:card_game/features/online/room/presentation/widgets/user/online_user_widget.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class OnlineTableWidget extends GetView<OnlineGameController> {
  const OnlineTableWidget({super.key});

  // final gameAnimationsController = Get.put(GameAnimationController());

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bool isExit = await openExitDialog();
        if (isExit) {
          await controller.leaveGame();
          AppRoute.home.offAll();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.tableDark,
          surfaceTintColor: AppColors.tableDark,
          toolbarHeight: 40,
          title: const BannerAdWidget(),
          leading: CustomBackButton(
            onTap: () async {
              final bool isExit = await openExitDialog();
              if (isExit) {
                await controller.leaveGame();
                AppRoute.home.offAll();
              }
            },
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.tableDark,
                AppColors.darkBlue,
                AppColors.tableDark,
              ],
            ),
          ),
          alignment: Alignment.center,
          child: SafeArea(
            // top: false,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1120),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxs,
                AppSpacing.lg,
                AppSpacing.xxs,
                AppSpacing.md,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      tableBgWidget(constraints: constraints),
                      OnlineTableCenterArea(constraints: constraints),
                      Align(
                        alignment: Alignment.topCenter,
                        child: RepaintBoundary(
                          child: KeyedSubtree(
                            key: controller.seatKeys[SeatPosition.top],
                            child: Obx(() {
                              final seats = controller.seatPlayers;
                              return PlayerWidget(player: seats[2]?.player);
                            }),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: RepaintBoundary(
                          child: KeyedSubtree(
                            key: controller.seatKeys[SeatPosition.left],
                            child: Obx(() {
                              final seats = controller.seatPlayers;
                              return PlayerWidget(player: seats[1]?.player);
                            }),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: RepaintBoundary(
                          child: KeyedSubtree(
                            key: controller.seatKeys[SeatPosition.right],
                            child: Obx(() {
                              final seats = controller.seatPlayers;
                              return PlayerWidget(player: seats[3]?.player);
                            }),
                          ),
                        ),
                      ),
                      const Align(
                        alignment: Alignment.bottomCenter,
                        child: RepaintBoundary(child: OnlineUserWidget()),
                      ),
                      const RepaintBoundary(child: CardAnimationOverlay()),
                      GetBuilder<OnlineGameController>(
                        builder: (gameController) {
                          return Align(
                            alignment: Alignment.topCenter,
                            child: RepaintBoundary(
                              child: ConfettiWidget(
                                confettiController:
                                    gameController.confettiController,
                                blastDirectionality:
                                    BlastDirectionality.explosive,
                                shouldLoop: true,
                                numberOfParticles: 30,
                                gravity: 0.1,
                                colors: AppColors.colorsList,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget tableBgWidget({required BoxConstraints constraints}) {
    return Container(
      width: constraints.maxWidth * 0.8,
      height: constraints.maxHeight / 1.5,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfacePrimary.withValues(alpha: 0.8),
            AppColors.surfaceElevated.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(150),
        border: Border.all(color: AppColors.borderSubtle, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.scrimStrong,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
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
                      onPressed: () {
                        Get.back(result: true);
                      },
                      label: 'Exit',
                      icon: const Icon(Icons.exit_to_app_rounded, size: 18),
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
