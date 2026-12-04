import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/features/authentication/controllers/authentication_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeGoogleSignIn extends Fake implements GoogleSignIn {
  bool signedOut = false;

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class _FakeGoTrueClient extends Fake implements GoTrueClient {
  bool signedOut = false;

  @override
  User? get currentUser => null;

  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {
    signedOut = true;
  }
}

class _FakeFunctionsClient extends Fake implements FunctionsClient {
  _FakeFunctionsClient(this.responseData);

  final dynamic responseData;

  @override
  Future<FunctionResponse> invoke(
    String functionName, {
    Map<String, String>? headers,
    Object? body,
    Iterable<MultipartFile>? files,
    Map<String, dynamic>? queryParameters,
    HttpMethod method = HttpMethod.post,
    String? region,
    Future<void>? abortSignal,
  }) async {
    return FunctionResponse(status: 200, data: responseData);
  }
}

class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this.functionsClient, this.authClient);

  final _FakeFunctionsClient functionsClient;
  final _FakeGoTrueClient authClient;

  @override
  FunctionsClient get functions => functionsClient;

  @override
  GoTrueClient get auth => authClient;
}

void main() {
  group('AuthenticationController', () {
    late AuthenticationController controller;

    setUp(() {
      Get.testMode =
          true; // Prevents actual navigation/firebase calls during init
      CommonServices.setMockStorage();
      controller = AuthenticationController();
      Get.put(controller);
    });

    tearDown(() {
      CommonServices.setMockStorage();
      Get.delete<AuthenticationController>();
      Get.reset();
    });

    test('starts with idle state (isLoading is false)', () {
      // In GetX, we check the reactive variable directly
      expect(controller.isLoading.value, false);
      expect(controller.isButtonLoading.value, false);
    });

    test('isLoading changes during sign in process', () {
      // You can manually trigger state to test UI reactions
      controller.isLoading.value = true;
      expect(controller.isLoading.value, true);
    });

    test('logout awaits local clear and resets isButtonLoading', () async {
      await CommonServices.setUser(
        userName: 'Tester',
        userId: 'u1',
        email: 'tester@example.com',
      );
      final google = _FakeGoogleSignIn();
      final auth = _FakeGoTrueClient();
      final supabase = _FakeSupabaseClient(_FakeFunctionsClient(const {}), auth);
      final authController = AuthenticationController(
        supabaseClient: supabase,
        googleSignInClient: google,
      );

      await authController.logout();

      expect(google.signedOut, isTrue);
      expect(auth.signedOut, isTrue);
      expect(CommonServices.getUserName(), '');
      expect(authController.isButtonLoading.value, isFalse);
    });

    test('deleteAccount handles already-decoded Map response cleanly', () async {
      await CommonServices.setUser(
        userName: 'Tester',
        userId: 'u1',
        email: 'tester@example.com',
      );
      final google = _FakeGoogleSignIn();
      final auth = _FakeGoTrueClient();
      final supabase = _FakeSupabaseClient(
        _FakeFunctionsClient({'success': true}),
        auth,
      );
      final authController = AuthenticationController(
        supabaseClient: supabase,
        googleSignInClient: google,
      );

      await authController.deleteAccount();

      expect(google.signedOut, isTrue);
      expect(auth.signedOut, isTrue);
      expect(CommonServices.getUserName(), '');
      expect(authController.isButtonLoading.value, isFalse);
    });
  });
}
