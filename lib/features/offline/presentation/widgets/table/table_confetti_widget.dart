import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class TableConfettiWidget extends StatelessWidget {
  const TableConfettiWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GameController>(
      builder: (controller) {
        return Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            child: ConfettiWidget(
              confettiController: controller.confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: true,
              numberOfParticles: 30,
              gravity: 0.1,
              colors: AppColors.colorsList,
            ),
          ),
        );
      },
    );
  }
}
