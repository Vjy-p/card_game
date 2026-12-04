import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthenticationController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isButtonLoading = false.obs;

  final SupabaseClient? _injectedSupabase;
  final GoogleSignIn? _injectedGoogleSignIn;

  AuthenticationController({
    SupabaseClient? supabaseClient,
    GoogleSignIn? googleSignInClient,
  })  : _injectedSupabase = supabaseClient,
        _injectedGoogleSignIn = googleSignInClient;

  SupabaseClient get _supabase => _injectedSupabase ?? Supabase.instance.client;
  GoogleSignIn get _googleSignIn =>
      _injectedGoogleSignIn ?? GoogleSignIn.instance;
  StreamSubscription<GoogleSignInAuthenticationEvent>? googleAuthSubscription;

  @override
  void onInit() {
    super.onInit();

    if (kIsWeb && !Get.testMode) {
      initializeGoogleWebListener();
    }
  }

  @override
  void onClose() {
    googleAuthSubscription?.cancel();
    super.onClose();
  }

  Future<void> initializeGoogleWebListener() async {
    log('initial');
    try {
      googleAuthSubscription = _googleSignIn.authenticationEvents.listen(
        (GoogleSignInAuthenticationEvent event) async {
          log('event $event');
          if (event is GoogleSignInAuthenticationEventSignIn) {
            await signInWithGoogleWeb(event.user);
          } else if (event is GoogleSignInAuthenticationEventSignOut) {
            log('Google Web user signed out');
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          log(
            'Google Web authentication error: $error',
            stackTrace: stackTrace,
          );

          isLoading.value = false;
        },
      );
      update();
    } catch (e, satckTree) {
      log('error $e $satckTree');
    }
  }

  Future<void> _subscribeToTopicSafe(String userId) async {
    if (kIsWeb || Get.testMode) return;
    try {
      await FirebaseMessaging.instance.subscribeToTopic(userId);
    } catch (e, stackTrace) {
      log('subscribeToTopic failed: $e', stackTrace: stackTrace);
    }
  }

  Future<void> _unsubscribeFromTopicSafe(String userId) async {
    if (kIsWeb || Get.testMode) return;
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(userId);
    } catch (e, stackTrace) {
      log('unsubscribeFromTopic failed: $e', stackTrace: stackTrace);
    }
  }

  Future<void> signInWithGoogleWeb(GoogleSignInAccount googleUser) async {
    try {
      log('sign in web ${googleUser.email}');
      isLoading.value = true;

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      log('auth 1 ${googleUser.email} $googleAuth');

      final String? idToken = googleAuth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google Web ID token is null or empty');
      }

      log('Google Web ID token received');

      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      final User? user = response.user ?? _supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Supabase user is null after Google sign-in');
      }

      log(
        'Supabase Web user: '
        '${user.id} ${user.email}',
      );

      await createProfile(
        displayName: googleUser.displayName ?? '',
        email: googleUser.email,
        photoUrl: googleUser.photoUrl,
      );

      await CommonServices.setUser(
        userName: googleUser.displayName ?? '',
        userId: user.id,
        email: googleUser.email,
      );

      await _subscribeToTopicSafe(user.id);
      AppRoute.home.offAll();
    } catch (e, stackTree) {
      log('google signin Error -> $e $stackTree');
      customToast(message: 'Google sign-in failed. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogleMobile() async {
    try {
      isLoading.value = true;

      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      log('auth 1 ${googleUser.email} ${googleUser.authentication}');

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google ID token is null or empty');
      }

      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      final User? user = response.user ?? _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Supabase user is null after Google sign-in');
      }

      log('auth response ${user.email} ${response.session}');

      await createProfile(
        displayName: googleUser.displayName ?? '',
        email: googleUser.email,
        photoUrl: googleUser.photoUrl,
      );

      await CommonServices.setUser(
        userName: googleUser.displayName ?? '',
        userId: user.id,
        email: googleUser.email,
      );

      await _subscribeToTopicSafe(user.id);
      AppRoute.home.offAll();
    } catch (e, stackTree) {
      log('google signin Error -> $e $stackTree');
      customToast(message: 'Google sign-in failed. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createProfile({
    required String displayName,
    required String email,
    String? photoUrl,
  }) async {
    try {
      final response = await _supabase.rpc(
        'get_or_create_profile',
        params: {
          'p_display_name': displayName,
          'p_email': email,
          'p_photo_url': photoUrl,
        },
      );

      log('profile response: $response');
    } catch (e, stackTrace) {
      log(
        'AuthenticationController.createProfile failed: $e',
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      isButtonLoading.value = true;
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        log('Google signOut skipped/failed: $e');
      }
      await _supabase.auth.signOut();
      await CommonServices.clearData();
      AppRoute.splash.offAll();
    } catch (e) {
      log('error log out user account ${e.toString()}');
      customToast(message: 'Something went wrong!');
    } finally {
      isButtonLoading.value = false;
    }
  }

  Future<void> deleteAccount() async {
    try {
      isButtonLoading.value = true;

      final FunctionResponse response = await _supabase.functions.invoke(
        'delete-account',
      );
      log('delete ${response.data}');

      final raw = response.data;
      final Map<String, dynamic> body = raw is Map
          ? Map<String, dynamic>.from(raw)
          : raw is String && raw.isNotEmpty
          ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
          : const <String, dynamic>{};

      if (body['success'] == true) {
        final userId = _supabase.auth.currentUser?.id;
        if (userId != null) {
          await _unsubscribeFromTopicSafe(userId);
        }

        try {
          await _googleSignIn.signOut();
        } catch (e) {
          log('Google signOut skipped/failed: $e');
        }
        await _supabase.auth.signOut();
        await CommonServices.clearData();

        AppRoute.splash.offAll();
      } else {
        customToast(
          message: body['message']?.toString() ?? 'Failed to delete account',
        );
      }
    } catch (e) {
      log('error delete user account ${e.toString()}');
      customToast(message: 'Something went wrong!');
    } finally {
      isButtonLoading.value = false;
    }
  }
}
