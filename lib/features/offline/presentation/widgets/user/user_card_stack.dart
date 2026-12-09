import 'package:card_game/core/responsive/get_device.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/presentation/widgets/user/user_card_tile.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class UserCardStack extends StatelessWidget {
  const UserCardStack({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GameController>();
    final anim = Get.isRegistered<GameAnimationController>()
        ? Get.find<GameAnimationController>()
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = GetDevice.isMobile(context);
        final isTablet = GetDevice.isTablet(context);
        final maxStep = isMobile ? 26.0 : isTablet ? 34.0 : 48.0;
        const cardWidth = 65.0;

        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final availableHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : CardDimensions.height(context);

        return Obx(() {
          final myCards = controller.table.myCards;
          final selectedCardId = controller.selectedCard?.id;
          final suppressedId = anim?.suppressedHandCardId.value;
          final lockedCardIds = controller.players.first.fourthCard
              .map((c) => c.id)
              .toSet();
          final count = myCards.length;
          final availableSpan = (availableWidth - cardWidth - 8).clamp(
            0.0,
            double.infinity,
          );
          final step = count <= 1
              ? 0.0
              : (availableSpan / (count - 1)).clamp(12.0, maxStep);
          final totalWidth = count == 0 ? 0.0 : cardWidth + step * (count - 1);
          final startLeft = ((availableWidth - totalWidth) / 2).clamp(
            0.0,
            double.infinity,
          );

          return SizedBox(
            key: anim?.handKey,
            width: availableWidth,
            height: availableHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: List.generate(count, (index) {
                final card = myCards[index];
                return UserCardTile(
                  key: ValueKey(card.id),
                  index: index,
                  leftOffset: startLeft + index * step,
                  card: card,
                  isLocked: lockedCardIds.contains(card.id),
                  isSelected: selectedCardId == card.id,
                  isSuppressed: suppressedId == card.id,
                  onTap: () => controller.selectCard(card),
                );
              }),
            ),
          );
        });
      },
    );
  }
}
