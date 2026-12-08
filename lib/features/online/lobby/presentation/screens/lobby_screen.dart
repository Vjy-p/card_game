import 'package:card_game/core/responsive/get_device.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/invite_card.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/leave_room_button.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/lobby_footer.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/lobby_seat.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

class LobbyScreen extends GetView<RoomController> {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await confirmAndLeaveLobby(controller);
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: SafeArea(
          child: Obx(() {
            final players = controller.players;

            return Align(
              alignment: Alignment.topCenter,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: GetDevice.isMobile(context)
                      ? Get.width
                      : GetDevice.isTablet(context)
                      ? Get.width * 0.9
                      : Get.width / 2,
                ),
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    _buildTopBar(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: players.length,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        itemBuilder: (context, index) {
                          return LobbySeat(
                            player: players[index],
                            isHost: players[index].isHost,
                          ).animate().fadeIn();
                        },
                      ),
                    ),
                    const SmoothEntrance(
                      offset: Offset(0, 10),
                      child: InviteCard(),
                    ),
                    const LobbyFooter(),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CustomBackButton(onTap: () => confirmAndLeaveLobby(controller)),
          Expanded(
            child: Text(
              controller.roomName.isNotEmpty ? controller.roomName : 'Lobby',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.lightSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}
