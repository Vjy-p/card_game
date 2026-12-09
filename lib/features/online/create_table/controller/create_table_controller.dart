import 'package:card_game/core/services/common_services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

enum TableVisibility { publicTable, privateTable }

class CreateTableController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final displayNameController = TextEditingController();
  final displayFocus = FocusNode();
  final tableNameController = TextEditingController();
  final tableFocus = FocusNode();
  final maxPlayersFocus = FocusNode();

  final visibility = TableVisibility.privateTable.obs;

  final maxPlayers = 4.obs;
  final List<int> maxPlayersList = [2, 3, 4, 5, 6, 7, 8, 9, 10];

  @override
  void onInit() {
    super.onInit();
    final savedName = CommonServices.getUserName().trim();
    if (savedName.isNotEmpty) {
      displayNameController.text = savedName;
    }
  }

  void changeMaxPlayer(int val) {
    maxPlayers.value = val;
  }

  void changeVisibility(TableVisibility val) {
    visibility.value = val;
  }

  bool validate() {
    return formKey.currentState?.validate() ?? false;
  }

  void nextFocus({
    required FocusNode currentFocus,
    FocusNode? nextFocus,
  }) {
    currentFocus.unfocus();
    if (nextFocus != null) {
      nextFocus.requestFocus();
    }
  }

  @override
  void onClose() {
    displayNameController.dispose();
    tableNameController.dispose();
    displayFocus.dispose();
    tableFocus.dispose();
    maxPlayersFocus.dispose();
    super.onClose();
  }
}
