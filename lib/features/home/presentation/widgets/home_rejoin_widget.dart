import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/home/controllers/home_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeRejoinWidget extends GetView<HomeController> {
  const HomeRejoinWidget({super.key, required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.rejoinableSessions.isEmpty) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }
      final session = controller.rejoinableSessions.first;
      final isResuming = controller.resumingRoomId.value == session.roomId;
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
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.arrow_forward_rounded),
                  onTap: isResuming
                      ? null
                      : () async {
                          final resumed = await controller.resumeRoom(
                            session.roomId,
                          );
                          if (!context.mounted) return;
                          if (!resumed) return;
                          if (session.status == 'playing') {
                            final snap = Get.isRegistered<RoomController>()
                                ? Get.find<RoomController>().snapshot.value
                                : null;
                            if (snap == null) return;
                            AppRoute.gameTable.go(
                              pathParams: {'gameId': session.roomId},
                              queryParams: {
                                'roomId': snap.roomId,
                                'localPlayerId': snap.localPlayerId,
                                'snapshotString': snap.toRawJson(),
                              },
                            );
                          } else {
                            AppRoute.lobby.go(
                              pathParams: {'roomCode': session.roomId},
                            );
                          }
                        },
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
