import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/authentication/controllers/authentication_controller.dart';
import 'package:card_game/features/profile/controllers/profile_controller.dart';
import 'package:card_game/features/profile/presentation/widgets/profile_row_widget.dart';
import 'package:card_game/features/profile/presentation/widgets/profile_widget.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:card_game/utils/custom_loading.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            leading: const CustomBackButton(),
            title: const Text('Profile'),
            actions: [
              IconButton(
                tooltip: 'Logout',
                onPressed: openLogOutAlertBox,
                icon: const Icon(Icons.logout, size: 20),
              ),
              IconButton(
                tooltip: 'Delete account',
                onPressed: openDeleteAlertBox,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ],
          ),
          body: controller.isLoading
              ? const Center(child: CustomLoading())
              : controller.error
              ? Center(
                  child: Column(
                    spacing: AppSpacing.lg,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Something went wrong'),
                      FilledButton.icon(
                        onPressed: controller.getUserDetails,
                        label: const Text('Retry'),
                        icon: const Icon(Icons.restore),
                      ),
                    ],
                  ),
                )
              : Align(
                  alignment: AlignmentGeometry.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    physics: const BouncingScrollPhysics(),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Column(
                        spacing: AppSpacing.md,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SmoothEntrance(
                            offset: const Offset(0, 10),
                            child: ProfileWidget(
                              name: controller.userDetails?.displayName ?? '',
                              profilePath:
                                  controller.userDetails?.photoUrl ?? '',
                            ),
                          ),
                          ProfileRowWidget(
                            label: 'Email',
                            value: controller.userDetails?.email ?? '',
                          ),
                          ProfileRowWidget(
                            label: 'Played',
                            value:
                                controller.userDetails?.gamesPlayed
                                    ?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'Won',
                            value:
                                controller.userDetails?.gamesWon?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'First Place',
                            value:
                                controller.userDetails?.firstPlace
                                    ?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'Second Place',
                            value:
                                controller.userDetails?.secondPlace
                                    ?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'Third Place',
                            value:
                                controller.userDetails?.thirdPlace
                                    ?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'Total Score',
                            value:
                                controller.userDetails?.totalScore
                                    ?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'Win Streak',
                            value:
                                controller.userDetails?.currentWinStreak
                                    ?.toString() ??
                                '',
                          ),
                          ProfileRowWidget(
                            label: 'Longest Win Streak',
                            value:
                                controller.userDetails?.longestWinStreak
                                    ?.toString() ??
                                '',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Future openLogOutAlertBox() {
    final AuthenticationController authenticationController =
        Get.isRegistered<AuthenticationController>()
        ? Get.find<AuthenticationController>()
        : Get.put(AuthenticationController());
    return Get.dialog(
      Dialog(
        backgroundColor: AppColors.backgroundSecondary,
        insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        constraints: AppTheme.dialogConstraints(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Obx(() {
              final loading = authenticationController.isButtonLoading.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xl,
                children: [
                  const Text(
                    'Are you sure you want to logout?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: loading ? null : () => Get.back(),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Cancel'),
                        ),
                      ),
                      Expanded(
                        child: FilledButton.icon(
                          iconAlignment: IconAlignment.end,
                          onPressed: loading
                              ? null
                              : authenticationController.logout,
                          icon: const Icon(Icons.logout),
                          label: loading
                              ? const CustomLoading(dimension: 18)
                              : const Text('Logout'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Future openDeleteAlertBox() {
    final AuthenticationController authenticationController =
        Get.isRegistered<AuthenticationController>()
        ? Get.find<AuthenticationController>()
        : Get.put(AuthenticationController());
    return Get.dialog(
      Dialog(
        backgroundColor: AppColors.backgroundSecondary,
        insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        constraints: AppTheme.dialogConstraints(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Obx(() {
              final loading = authenticationController.isButtonLoading.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xl,
                children: [
                  const Text(
                    'Delete Account?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: loading ? null : () => Get.back(),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Cancel'),
                        ),
                      ),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: loading
                              ? null
                              : authenticationController.deleteAccount,
                          icon: const Icon(Icons.delete),
                          label: loading
                              ? const CustomLoading(dimension: 18)
                              : const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
