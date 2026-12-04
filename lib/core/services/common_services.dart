import 'dart:developer';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

class CommonServices {
  static GetStorage box = GetStorage();
  static final Map<String, dynamic> _mockStorage = <String, dynamic>{};

  static void setMockStorage([Map<String, dynamic>? initialValues]) {
    _mockStorage.clear();
    if (initialValues != null) {
      _mockStorage.addAll(initialValues);
    }
  }

  static dynamic _read(String key) {
    try {
      if (Get.testMode) {
        return _mockStorage[key];
      }
      return box.read(key);
    } catch (e, stackTrace) {
      log('CommonServices._read($key) failed: $e', stackTrace: stackTrace);
      return null;
    }
  }

  static Future<void> _write(String key, dynamic value) async {
    try {
      if (Get.testMode) {
        _mockStorage[key] = value;
        return;
      }
      await box.write(key, value);
    } catch (e, stackTrace) {
      log('CommonServices._write($key) failed: $e', stackTrace: stackTrace);
    }
  }

  static Future<void> setUser({
    required String userName,
    required String userId,
    required String email,
  }) async {
    try {
      await _write('userName', userName);
      await _write('userId', userId);
      await _write('email', email);
      log('set user');
    } catch (e, stackTrace) {
      log('CommonServices.setUser failed: $e', stackTrace: stackTrace);
    }
  }

  static String getUserName() {
    try {
      final String userName = (_read('userName') ?? '').toString();
      log('get user $userName');
      return userName;
    } catch (e, stackTrace) {
      log('CommonServices.getUserName failed: $e', stackTrace: stackTrace);
      return '';
    }
  }

  static String getUserId() {
    try {
      final String userId = (_read('userId') ?? '').toString();
      log('get user id $userId');
      return userId;
    } catch (e, stackTrace) {
      log('CommonServices.getUserId failed: $e', stackTrace: stackTrace);
      return '';
    }
  }

  static String getEmail() {
    try {
      final String email = (_read('email') ?? '').toString();
      log('get user email $email');
      return email;
    } catch (e, stackTrace) {
      log('CommonServices.getEmail failed: $e', stackTrace: stackTrace);
      return '';
    }
  }

  static Future<void> clearData() async {
    try {
      if (Get.testMode) {
        _mockStorage.clear();
        return;
      }
      await box.erase();
      log('user clear data');
    } catch (e, stackTrace) {
      log('CommonServices.clearData failed: $e', stackTrace: stackTrace);
    }
  }

  String? encodeQueryParameters(Map<String, String> params) {
    try {
      return params.entries
          .map(
            (MapEntry<String, String> e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
          )
          .join('&');
    } catch (e, stackTrace) {
      log(
        'CommonServices.encodeQueryParameters failed: $e',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> launchEmail() async {
    try {
      final Uri emailLaunchUri = Uri(
        scheme: 'mailto',
        path: 'card.game.support@gmail.com',
        query: encodeQueryParameters(<String, String>{
          'subject': 'Card Game - Account Deletion Request',
          'body':
              'Hello,\n\nI request deletion of my Card Game account and associated data.\n\nAccount email: ',
        }),
      );
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      }
    } catch (e, stackTrace) {
      log('CommonServices.launchEmail failed: $e', stackTrace: stackTrace);
    }
  }
}
