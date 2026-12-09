import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
      onPressed:
          onTap ??
          () {
            Get.back();
          },
    );
  }
}
