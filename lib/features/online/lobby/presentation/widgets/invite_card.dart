import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class InviteCard extends GetView<RoomController> {
  const InviteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Obx(() {
        final code = controller.room?.joinCode ?? '';
        return ListTile(
          visualDensity: VisualDensity.comfortable,
          title: RichText(
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              text: 'Name ',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
              children: [
                TextSpan(
                  text:
                      " ${controller.roomName.isNotEmpty ? controller.roomName : 'Lobby'}",
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          subtitle: RichText(
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              text: 'Code  ',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
              children: [
                TextSpan(
                  text: ' $code',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.lightSurface,
                  ),
                ),
              ],
            ),
          ),
          trailing: IconButton(
            visualDensity: VisualDensity.comfortable,
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              customToast(message: 'Room code copied');
            },
          ),
        );
      }),
    );
  }
}
