import 'package:card_game/core/theme/app_colors.dart';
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
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Obx(() {
        final code = controller.room?.joinCode ?? '';
        return ListTile(
          title: const Text('Room Code'),
          subtitle: Text(
            code,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          trailing: IconButton(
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
