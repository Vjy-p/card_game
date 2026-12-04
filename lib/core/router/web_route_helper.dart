import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:flutter/foundation.dart';

class WebRouteHelper {
  static String getInitialRoute() {
    if (!kIsWeb) {
      return '/';
    }

    final path = Uri.base.path;
    final String queryParams = Uri.base.query;
    log('web base url $path query $queryParams');

    final target = '$path?$queryParams'.toLowerCase();

    if (target.contains('privacy')) {
      return AppRoute.privacy.path;
    } else if (target.contains('terms')) {
      return AppRoute.terms.path;
    } else if (target.contains('delete')) {
      return AppRoute.delete.path;
    } else {
      return AppRoute.splash.path;
    }
  }
}
