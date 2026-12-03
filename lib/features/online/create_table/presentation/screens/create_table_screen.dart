import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/create_table/controller/create_table_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:card_game/utils/custom_loading.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateTableScreen extends GetView<RoomController> {
  const CreateTableScreen({super.key});

  Future<void> _submit(CreateTableController form) async {
    if (!form.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await controller.createTable(
      displayName: form.displayNameController.text.trim(),
      tableName: form.tableNameController.text.trim(),
      maxPlayers: form.maxPlayers.value,
      visibility: form.visibility.value == TableVisibility.publicTable
          ? 'public'
          : 'private',
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = Get.find<CreateTableController>();

    return Scaffold(
      appBar: AppBar(
        leading: const CustomBackButton(),
        title: const Text('Create Table'),
      ),
      body: SafeArea(
        child: Obx(() {
          final loading = controller.isLoading.value;
          final error = controller.errorMessage.value;

          return Center(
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
                      key: form.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.table_restaurant_rounded,
                            size: 48,
                            color: AppColors.actionAccentLight,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Host a new table',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Choose your table name, seats, and whether friends need a room code.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          TextFormField(
                            controller: form.displayNameController,
                            focusNode: form.displayFocus,
                            enabled: !loading,
                            maxLength: 24,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) => form.nextFocus(
                              currentFocus: form.displayFocus,
                              nextFocus: form.tableFocus,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Display name',
                              hintText: 'Your table name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                              counterText: '',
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
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: form.tableNameController,
                            focusNode: form.tableFocus,
                            enabled: !loading,
                            maxLength: 40,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) => form.nextFocus(
                              currentFocus: form.tableFocus,
                              nextFocus: form.maxPlayersFocus,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Table name',
                              hintText: 'Royal Table',
                              prefixIcon: Icon(Icons.style_outlined),
                              counterText: '',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Table name is required.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<int>(
                            focusNode: form.maxPlayersFocus,
                            initialValue: form.maxPlayers.value,
                            items: form.maxPlayersList
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text('$e players'),
                                  ),
                                )
                                .toList(),
                            onChanged: loading
                                ? null
                                : (v) {
                                    if (v != null) {
                                      form.changeMaxPlayer(v);
                                    }
                                    form.nextFocus(
                                      currentFocus: form.maxPlayersFocus,
                                    );
                                  },
                            decoration: const InputDecoration(
                              labelText: 'Maximum players',
                              prefixIcon: Icon(Icons.groups_rounded),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Table privacy',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SegmentedButton<TableVisibility>(
                            segments: const [
                              ButtonSegment(
                                value: TableVisibility.privateTable,
                                icon: Icon(Icons.lock_outline_rounded),
                                label: Text('Private'),
                              ),
                              ButtonSegment(
                                value: TableVisibility.publicTable,
                                icon: Icon(Icons.public_rounded),
                                label: Text('Public'),
                              ),
                            ],
                            selected: {form.visibility.value},
                            onSelectionChanged: loading
                                ? null
                                : (selected) {
                                    if (selected.isNotEmpty) {
                                      form.changeVisibility(selected.first);
                                    }
                                  },
                          ),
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
                                      'Could not create table. Please try again.',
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
                              onPressed: loading ? null : () => _submit(form),
                              icon: loading
                                  ? const CustomLoading(
                                      dimension: 18,
                                      strokeWidth: 2,
                                    )
                                  : const Icon(Icons.add_circle_outline_rounded),
                              label: Text(
                                loading ? 'Creating table…' : 'Create Table',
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
          );
        }),
      ),
    );
  }
}
