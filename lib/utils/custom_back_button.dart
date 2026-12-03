import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      child: IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        onPressed:
            onTap ??
            () {
              Get.back();
            },
      ),
    );
  }
}
