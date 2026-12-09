import 'package:card_game/core/responsive/get_device.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_card_face.dart';
import 'package:material_ui/material_ui.dart';

class OnlineUserCardTile extends StatelessWidget {
  const OnlineUserCardTile({
    super.key,
    required this.index,
    required this.card,
    required this.isLocked,
    required this.isSelected,
    required this.onTap,
    this.isSuppressed = false,
    this.leftOffset,
  });

  final int index;
  final CardModel card;
  final bool isLocked;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSuppressed;
  final double? leftOffset;

  @override
  Widget build(BuildContext context) {
    final isMobile = GetDevice.isMobile(context);
    final isTablet = GetDevice.isTablet(context);
    final resolvedLeft = leftOffset ??
        (isMobile
            ? index * 24.0
            : isTablet
            ? index * 32.0
            : index * 48.0);

    return AnimatedPositioned(
      top: isSelected ? -40 : 0,
      left: resolvedLeft,
      duration: AppMotion.fast,
      curve: AppMotion.standardCurve,
      child: IgnorePointer(
        ignoring: isSuppressed,
        child: Opacity(
          opacity: isSuppressed ? 0.0 : 1.0,
          child: SizedBox(
            width: 65,
            child: GestureDetector(
              onTap: isLocked ? null : onTap,
              child: AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: AppMotion.fast,
                curve: AppMotion.standardCurve,
                child: AspectRatio(
                  aspectRatio: 0.656,
                  child: OnlineCardFace(
                    card: card,
                    isLocked: isLocked,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
