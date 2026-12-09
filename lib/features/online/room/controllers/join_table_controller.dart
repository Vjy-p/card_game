import 'package:card_game/core/services/common_services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class JoinTableController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final codeController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final savedName = CommonServices.getUserName().trim();
    if (savedName.isNotEmpty) {
      nameController.text = savedName;
    }
  }

  bool validate() {
    return formKey.currentState?.validate() ?? false;
  }

  @override
  void onClose() {
    nameController.dispose();
    codeController.dispose();
    super.onClose();
  }

  String get displayName => nameController.text.trim();

  String get roomCode => codeController.text.trim().toUpperCase();
}
