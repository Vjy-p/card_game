import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class CanGoBack {
  static void go() {
    final context = Get.context;
    final canPop = context != null && Navigator.canPop(context);
    log(
      'can go back $canPop ${Get.previousRoute} ${Get.previousRoute.isNotEmpty} ',
    );
    if (canPop) {
      Get.back();
    } else {
      if (CommonServices.getUserId().isNotEmpty) {
        AppRoute.home.offAll();
      } else {
        AppRoute.splash.offAll();
      }
    }
  }
}
