import 'dart:async';
import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashController extends GetxController {
  SplashController({Future<bool> Function()? hasActiveSession})
    : _hasActiveSession = hasActiveSession;

  final Future<bool> Function()? _hasActiveSession;
  RxBool initializing = false.obs;

  Future<bool> _resolveActiveSession() async {
    if (_hasActiveSession != null) {
      return _hasActiveSession();
    }
    if (Get.testMode) {
      return false;
    }
    try {
      final auth = Supabase.instance.client.auth;
      var session = auth.currentSession;
      if (session == null) return false;
      if (session.isExpired) {
        final refreshed = await auth.refreshSession();
        session = refreshed.session;
      }
      return session != null && !session.isExpired;
    } catch (e, stackTrace) {
      log('SplashController session check failed: $e', stackTrace: stackTrace);
      return false;
    }
  }

  Future<void> initialize({
    Duration minimumDisplayDuration = const Duration(milliseconds: 900),
  }) async {
    initializing.value = true;

    try {
      await Future.delayed(minimumDisplayDuration);
      final hasSession = await _resolveActiveSession();
      if (hasSession && CommonServices.getUserName().isNotEmpty) {
        AppRoute.home.offAll();
      } else {
        if (!hasSession && CommonServices.getUserName().isNotEmpty) {
          await CommonServices.clearData();
        }
        final path = Uri.base.path;
        final String queryParams = Uri.base.query;
        log('splash base url $path query $queryParams');

        final route = '$path?$queryParams'.toLowerCase();

        if (route.contains('privacy')) {
          AppRoute.privacy.offAll();
        } else if (route.contains('terms')) {
          AppRoute.terms.offAll();
        } else if (route.contains('delete')) {
          AppRoute.delete.offAll();
        } else {
          AppRoute.onboarding.offAll();
        }
      }
    } finally {
      initializing.value = false;
    }
  }
}
