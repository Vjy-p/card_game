import 'dart:developer';

import 'package:card_game/utils/custom_toast.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class BaseController extends GetxController {
  final RxBool isLoading = false.obs;
  int _loadingCount = 0;

  final RxnString errorMessage = RxnString();

  final RxBool hasError = false.obs;

  Future<T?> execute<T>(
    Future<T> Function() action, {
    bool showLoading = true,
  }) async {
    try {
      if (showLoading) {
        _loadingCount++;
        isLoading.value = true;
      }

      errorMessage.value = null;
      hasError.value = false;

      return await action();
    } catch (e, stackTree) {
      log('error $e, $stackTree');
      hasError.value = true;
      errorMessage.value = e.toString();
      if (e is PostgrestException) {
        customToast(message: '${e.message}!');
      } else {
        customToast(message: 'Something went wrong!');
      }
      return null;
    } finally {
      if (showLoading) {
        _loadingCount = (_loadingCount - 1).clamp(0, 1 << 20);
        isLoading.value = _loadingCount > 0;
      }
    }
  }

  void clearError() {
    hasError.value = false;
    errorMessage.value = null;
  }
}
