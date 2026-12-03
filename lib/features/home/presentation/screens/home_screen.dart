import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/ads/presentation/widgets/banner_ad_widget.dart';
import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/home/models/home_state.dart';
import 'package:card_game/features/home/presentation/widgets/home_side_panel.dart';
import 'package:card_game/features/home/presentation/widgets/primary_actions.dart';
import 'package:card_game/features/offline/controllers/ai_controller.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_config.dart';
import 'package:card_game/features/offline/engine/game_engine.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/online/create_table/controller/create_table_controller.dart';
import 'package:card_game/features/online/room/controllers/join_table_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final controller = Get.find<HomeController>();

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

    if (action == HomePrimaryAction.createTable) {
      if (!Get.isRegistered<CreateTableController>()) {
        Get.lazyPut<CreateTableController>(() => CreateTableController());
      }
      controller.completeAction();
      AppRoute.createTable.go();
      return;
    }

    if (action == HomePrimaryAction.joinTable) {
      if (!Get.isRegistered<JoinTableController>()) {
        Get.lazyPut<JoinTableController>(() => JoinTableController());
      }
      controller.completeAction();
      AppRoute.joinTable.go();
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
          Get.back();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 840;
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? AppSpacing.xxl : AppSpacing.sm,
                      vertical: AppSpacing.md,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.surfacePrimary,
                                AppColors.backgroundSecondary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Column(
                            spacing: AppSpacing.xs,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                spacing: AppSpacing.xs,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: SmoothEntrance(
                                      offset: const Offset(0, 8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'CARD GAME',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: AppColors
                                                      .actionAccentLight,
                                                  letterSpacing: 1.2,
                                                ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            'Your next game starts here',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleLarge,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton.filledTonal(
                                    tooltip: 'Profile',
                                    iconSize: 32,
                                    onPressed: () => AppRoute.profile.go(),
                                    icon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Play a quick round or invite your table.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Obx(() {
                    if (controller.rejoinableSessions.isEmpty) {
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    }
                    final session = controller.rejoinableSessions.first;
                    final isResuming =
                        controller.resumingRoomId.value == session.roomId;
                    return SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: wide ? AppSpacing.xxl : AppSpacing.sm,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: SmoothEntrance(
                          delayFraction: 0.05,
                          child: AnimatedPressScale(
                            enabled: !isResuming,
                            child: Card(
                              child: ListTile(
                                dense: true,
                                visualDensity: VisualDensity.comfortable,
                                leading: const Icon(
                                  Icons.restore_rounded,
                                  color: AppColors.actionAccentLight,
                                ),
                                title: Text(
                                  session.status == 'playing'
                                      ? 'Resume ${session.tableName}'
                                      : 'Return to ${session.tableName}',
                                ),
                                subtitle: Text(
                                  session.status == 'playing'
                                      ? 'Your active game is waiting.'
                                      : 'Your lobby is still active.',
                                ),
                                trailing: isResuming
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.arrow_forward_rounded),
                                onTap: isResuming
                                    ? null
                                    : () async {
                                        final resumed = await controller
                                            .resumeRoom(session.roomId);
                                        if (!context.mounted) return;
                                        if (!resumed) return;
                                        if (session.status == 'playing') {
                                          final snap =
                                              Get.isRegistered<RoomController>()
                                              ? Get.find<RoomController>()
                                                    .snapshot
                                                    .value
                                              : null;
                                          AppRoute.gameTable.go(
                                            pathParams: {
                                              'gameId': session.roomId,
                                            },
                                            queryParams: snap == null
                                                ? null
                                                : {
                                                    'roomId': snap.roomId,
                                                    'localPlayerId':
                                                        snap.localPlayerId,
                                                    'snapshotString': snap
                                                        .toRawJson(),
                                                  },
                                          );
                                        } else {
                                          session.isHost
                                              ? AppRoute.hostLobby.go(
                                                  pathParams: {
                                                    'roomCode': session.roomId,
                                                  },
                                                )
                                              : AppRoute.guestLobby.go(
                                                  pathParams: {
                                                    'roomCode': session.roomId,
                                                  },
                                                );
                                        }
                                      },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: wide ? AppSpacing.xxl : AppSpacing.sm,
                      ),
                      child: const BannerAdWidget(),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? AppSpacing.xxl : AppSpacing.sm,
                      AppSpacing.md,
                      wide ? AppSpacing.xxl : AppSpacing.sm,
                      AppSpacing.xxl,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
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
                                      flex: 4,
                                      child: HomeSidePanel(),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    PrimaryActions(
                                      controller: controller,
                                      onAction: (action) =>
                                          _handleAction(action),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                    const HomeSidePanel(),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                  // SliverToBoxAdapter(child: const NativeAdWidget()),
                  // SliverToBoxAdapter(
                  //   child: RichText(
                  //     textAlign: TextAlign.center,
                  //     text: TextSpan(
                  //       text: 'View ',
                  //       style: TextStyle(
                  //         fontSize: 12,
                  //         color: AppColors.textMuted,
                  //         letterSpacing: 0.12,
                  //       ),
                  //       children: [
                  //         TextSpan(
                  //           text: 'Terms',
                  //           style: TextStyle(
                  //             fontSize: 12,
                  //             color: AppColors.textSecondary,
                  //             decoration: TextDecoration.underline,
                  //             letterSpacing: 0.12,
                  //           ),
                  //           recognizer: TapGestureRecognizer()
                  //             ..onTap = () {
                  //               AppRoute.terms.go();
                  //             },
                  //         ),
                  //         TextSpan(
                  //           text: ' & ',
                  //           style: TextStyle(
                  //             fontSize: 12,
                  //             color: AppColors.textMuted,
                  //             letterSpacing: 0.12,
                  //           ),
                  //         ),
                  //         TextSpan(
                  //           text: 'Privacy Policy.',
                  //           style: TextStyle(
                  //             fontSize: 12,
                  //             color: AppColors.textSecondary,
                  //             decoration: TextDecoration.underline,
                  //             letterSpacing: 0.12,
                  //           ),
                  //           recognizer: TapGestureRecognizer()
                  //             ..onTap = () {
                  //               AppRoute.privacy.go();
                  //               // AppRoute.delete.go();
                  //             },
                  //         ),
                  //         TextSpan(
                  //           text: ' & ',
                  //           style: TextStyle(
                  //             fontSize: 12,
                  //             color: AppColors.textMuted,
                  //             letterSpacing: 0.12,
                  //           ),
                  //         ),
                  //         TextSpan(
                  //           text: 'Delete',
                  //           style: TextStyle(
                  //             fontSize: 12,
                  //             color: AppColors.textSecondary,
                  //             decoration: TextDecoration.underline,
                  //             letterSpacing: 0.12,
                  //           ),
                  //           recognizer: TapGestureRecognizer()
                  //             ..onTap = () {
                  //               AppRoute.delete.go();
                  //             },
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        '© 2026 Card Game. All rights reserved.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<bool> openExitDialog() async {
    return await Get.dialog(
      Dialog(
        backgroundColor: AppColors.backgroundSecondary,
        insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
  }
}
