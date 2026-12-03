import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/room/controllers/join_table_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:card_game/utils/custom_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class JoinTableScreen extends GetView<RoomController> {
  const JoinTableScreen({super.key, this.inviteToken});

  final String? inviteToken;

  Future<void> _submit(JoinTableController formController) async {
    if (!formController.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (inviteToken != null && inviteToken!.isNotEmpty) {
      await controller.joinPrivateInvite(
        inviteToken: inviteToken!,
        displayName: formController.displayName,
      );
      return;
    }
    await controller.joinRoom(
      joinCode: formController.roomCode,
      displayName: formController.displayName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final formController = Get.find<JoinTableController>();

    return Obx(() {
      final loading = controller.isLoading.value;
      final error = controller.errorMessage.value;

      return Scaffold(
        appBar: AppBar(
          leading: const CustomBackButton(),
          title: const Text('Join Table'),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SmoothEntrance(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.surfacePrimary,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Form(
                      key: formController.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.login_rounded,
                            size: 52,
                            color: AppColors.actionAccentLight,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            inviteToken == null
                                ? 'Join a private table'
                                : 'Accept private invitation',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            inviteToken == null
                                ? 'Enter the character room code shared by the host.'
                                : 'Enter your display name to join this invited table.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          TextFormField(
                            controller: formController.nameController,
                            enabled: !loading,
                            autofocus: formController.nameController.text.isEmpty,
                            maxLength: 24,
                            textInputAction: inviteToken == null
                                ? TextInputAction.next
                                : TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Display name',
                              counterText: '',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (value) {
                              final name = value?.trim() ?? '';
                              if (name.isEmpty) {
                                return 'Enter your display name.';
                              }
                              if (name.length > 24) {
                                return 'Use 24 characters or fewer.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) {
                              if (inviteToken != null && !loading) {
                                _submit(formController);
                              }
                            },
                          ),
                          if (inviteToken == null) ...[
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: formController.codeController,
                              enabled: !loading,
                              autofocus:
                                  formController.nameController.text.isNotEmpty,
                              maxLength: 10,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp('[a-zA-Z0-9]'),
                                ),
                                LengthLimitingTextInputFormatter(10),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Room code',
                                hintText: 'ABC123',
                                prefixIcon: Icon(Icons.key_rounded),
                                counterText: '',
                              ),
                              validator: (value) {
                                if ((value?.trim().length ?? 0) == 0) {
                                  return 'Enter the character room code.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) {
                                if (!loading) {
                                  _submit(formController);
                                }
                              },
                            ),
                          ],
                          AnimatedSize(
                            duration: AppMotion.fast,
                            curve: AppMotion.standardCurve,
                            child: error == null || error.isEmpty
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.md,
                                    ),
                                    child: Text(
                                      'Could not join table. Check the code and try again.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AnimatedPressScale(
                            enabled: !loading,
                            child: FilledButton.icon(
                              onPressed: loading
                                  ? null
                                  : () => _submit(formController),
                              icon: loading
                                  ? const CustomLoading(
                                      dimension: 18,
                                      strokeWidth: 2,
                                    )
                                  : const Icon(Icons.login_rounded),
                              label: Text(
                                loading ? 'Joining table…' : 'Join Table',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
