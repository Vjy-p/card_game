import 'dart:developer';

import 'package:card_game/features/profile/models/user_model.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileController extends GetxController {
  ProfileController({SupabaseClient? supabaseClient})
    : _injectedSupabase = supabaseClient;

  final SupabaseClient? _injectedSupabase;
  SupabaseClient get _supabase => _injectedSupabase ?? Supabase.instance.client;

  bool isLoading = false;
  bool error = false;

  User? get user => _supabase.auth.currentUser;

  UserModel? userDetails;

  @override
  void onInit() {
    getUserDetails();
    super.onInit();
  }

  Future<void> getUserDetails() async {
    try {
      final currentUser = user;
      log('user id ${currentUser?.id}');
      if (currentUser == null) {
        isLoading = false;
        error = true;
        update();
        return;
      }

      isLoading = true;
      error = false;
      update();
      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', currentUser.id)
          .maybeSingle();

      if (profile != null) {
        userDetails = UserModel.fromJson(profile);
        isLoading = false;
        error = false;
        update();
      } else {
        isLoading = false;
        error = true;
        update();
      }

      log('profile ${userDetails?.gamesPlayed}');
    } on PostgrestException catch (e, stackTree) {
      log('error profile $e $stackTree');
      customToast(message: e.message);
      isLoading = false;
      error = true;
      update();
    } catch (e, stackTree) {
      log('error profile $e $stackTree');
      isLoading = false;
      error = true;
      update();
    }
  }
}
