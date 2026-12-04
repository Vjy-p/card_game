import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/invite_card.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/leave_room_button.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/lobby_footer.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/lobby_seat.dart';
import 'package:card_game/features/online/lobby/presentation/widgets/start_game_button.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/room_lobby_snapshot.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HostLobbyScreen extends GetView<RoomController> {
  const HostLobbyScreen({super.key});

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
            final hostPlayer =
                players.firstWhereOrNull((p) => p.isHost) ??
                (players.isNotEmpty ? players.first : null);
            final otherPlayers = hostPlayer == null
                ? const <RoomLobbyPlayer>[]
                : players
                      .where((p) => p.playerId != hostPlayer.playerId)
                      .toList(growable: false);
            final List<RoomLobbyPlayer> extraPlayers = otherPlayers.length > 3
                ? otherPlayers.sublist(3)
                : const <RoomLobbyPlayer>[];

            return Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Stack(
                    children: [
                      Center(
                        child: Container(
                          width: 300,
                          height: 360,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.backgroundSecondary,
                                AppColors.surfacePrimary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(150),
                            border: Border.all(
                              color: AppColors.borderSubtle,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: LobbySeat(
                            player: otherPlayers.isNotEmpty
                                ? otherPlayers[0]
                                : null,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.xs),
                          child: LobbySeat(
                            player: otherPlayers.length > 1
                                ? otherPlayers[1]
                                : null,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: LobbySeat(
                            player: otherPlayers.length > 2
                                ? otherPlayers[2]
                                : null,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: LobbySeat(
                            player: hostPlayer,
                            isHost: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (extraPlayers.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final player in extraPlayers)
                          Chip(
                            avatar: const Icon(Icons.person, size: 16),
                            label: Text(player.displayName),
                          ),
                      ],
                    ),
                  ),
                const SmoothEntrance(
                  offset: Offset(0, 10),
                  child: InviteCard(),
                ),
                const LobbyFooter(),
                const SizedBox(height: AppSpacing.sm),
                const StartGameButton(),
                const SizedBox(height: AppSpacing.lg),
              ],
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
          CustomBackButton(
            onTap: () => confirmAndLeaveLobby(controller),
          ),
          const Spacer(),
          Text(
            controller.roomName.isNotEmpty ? controller.roomName : 'Host Lobby',
            style: const TextStyle(
              color: AppColors.lightSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}
