import 'dart:async';

import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/core/widgets/smooth_animations.dart';
import 'package:card_game/features/online/create_table/controller/create_table_controller.dart';
import 'package:card_game/features/online/room/controllers/join_table_controller.dart';
import 'package:card_game/features/online/room/controllers/room_controller.dart';
import 'package:card_game/features/online/room/models/online_table_entities.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:card_game/utils/custom_loading.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnlineHomeScreen extends StatefulWidget {
  const OnlineHomeScreen({super.key});

  @override
  State<OnlineHomeScreen> createState() => _OnlineHomeScreenState();
}

class _OnlineHomeScreenState extends State<OnlineHomeScreen> {
  final _nameController = TextEditingController();
  final _roomController = Get.find<RoomController>();
  int _maxPlayers = 4;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    final savedName = CommonServices.getUserName().trim();
    if (savedName.isNotEmpty) {
      _nameController.text = savedName;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _roomController.getPublicRooms();
      }
    });
    if (!Get.testMode) {
      _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted) return;
        final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
        if (isCurrent && !_roomController.isLoading.value) {
          _roomController.getPublicRooms(showLoading: false);
        }
      });
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  bool _validateName() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty && name.length <= 24) return true;
    customToast(message: 'Enter a display name of 1–24 characters.');
    return false;
  }

  Future<void> _quickMatch() async {
    if (!_validateName()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await _roomController.joinMatchmaking(
      displayName: _nameController.text.trim(),
      maxPlayers: _maxPlayers,
    );
  }

  void _openCreateTable() {
    if (!Get.isRegistered<CreateTableController>()) {
      Get.lazyPut<CreateTableController>(() => CreateTableController());
    }
    AppRoute.createTable.go();
  }

  void _openJoinTable() {
    if (!Get.isRegistered<JoinTableController>()) {
      Get.lazyPut<JoinTableController>(() => JoinTableController());
    }
    AppRoute.joinTable.go();
  }

  Future<void> _join(PublicTableSummary table) async {
    if (!_validateName()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await _roomController.joinPublicTable(
      roomId: table.roomId,
      displayName: _nameController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CustomBackButton(),
        title: const Text('Play Online'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () => _roomController.getPublicRooms(),
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? AppSpacing.lg : AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SmoothEntrance(
                          offset: const Offset(0, 10),
                          child: Column(
                            children: [
                              Text(
                                'Find a table',
                                textAlign: TextAlign.center,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineLarge,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Jump into a quick match, create a table, or join by code.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SmoothEntrance(
                          delayFraction: 0.08,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Obx(() {
                                final loading = _roomController.isLoading.value;
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    TextField(
                                      controller: _nameController,
                                      enabled: !loading,
                                      maxLength: 24,
                                      decoration: const InputDecoration(
                                        labelText: 'Display name',
                                        prefixIcon: Icon(
                                          Icons.person_outline_rounded,
                                        ),
                                        counterText: '',
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final tableSizeField =
                                            DropdownButtonFormField<int>(
                                              initialValue: _maxPlayers,
                                              isExpanded: true,
                                              decoration: const InputDecoration(
                                                labelText: 'Table size',
                                                prefixIcon: Icon(
                                                  Icons.groups_rounded,
                                                ),
                                              ),
                                              items: [2, 3, 4, 5, 6]
                                                  .map(
                                                    (value) => DropdownMenuItem(
                                                      value: value,
                                                      child: Text(
                                                        '$value players',
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                              onChanged: loading
                                                  ? null
                                                  : (value) => setState(
                                                      () => _maxPlayers =
                                                          value ?? 4,
                                                    ),
                                            );
                                        final quickMatchButton =
                                            AnimatedPressScale(
                                              enabled: !loading,
                                              child: FilledButton.icon(
                                                style: const ButtonStyle(
                                                  padding:
                                                      WidgetStatePropertyAll(
                                                        EdgeInsets.symmetric(
                                                          vertical:
                                                              AppSpacing.md,
                                                          horizontal:
                                                              AppSpacing.sm,
                                                        ),
                                                      ),
                                                ),
                                                onPressed: loading
                                                    ? null
                                                    : _quickMatch,
                                                icon: loading
                                                    ? const CustomLoading(
                                                        dimension: 18,
                                                        strokeWidth: 2,
                                                      )
                                                    : const Icon(
                                                        Icons.bolt_rounded,
                                                      ),
                                                label: const Text(
                                                  'Quick Match',
                                                ),
                                              ),
                                            );
                                        if (constraints.maxWidth >= 280) {
                                          return Row(
                                            spacing: AppSpacing.xxs,
                                            children: [
                                              Expanded(child: tableSizeField),
                                              quickMatchButton,
                                            ],
                                          );
                                        }
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          spacing: AppSpacing.sm,
                                          children: [
                                            tableSizeField,
                                            quickMatchButton,
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SmoothEntrance(
                          delayFraction: 0.14,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final createCard = _OnlineActionCard(
                                title: 'Create Table',
                                subtitle: 'Host a private or public table',
                                icon: Icons.add_circle_outline_rounded,
                                onTap: _openCreateTable,
                              );
                              final joinCard = _OnlineActionCard(
                                title: 'Join Table',
                                subtitle: 'Enter a room code',
                                icon: Icons.login_rounded,
                                onTap: _openJoinTable,
                              );
                              if (constraints.maxWidth >= 520) {
                                return Row(
                                  children: [
                                    Expanded(child: createCard),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(child: joinCard),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  createCard,
                                  const SizedBox(height: AppSpacing.sm),
                                  joinCard,
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Open public tables',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.copyWith(fontSize: 18),
                              ),
                            ),
                            IconButton(
                              style: const ButtonStyle(
                                visualDensity: VisualDensity.compact,
                                padding: WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                ),
                              ),
                              tooltip: 'Refresh tables',
                              onPressed: () => _roomController.getPublicRooms(),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Obx(() {
                          final loading = _roomController.isLoading.value;
                          final hasError = _roomController.hasError.value;
                          final tables = _roomController.publicTables;

                          Widget content;
                          if (loading && tables.isEmpty) {
                            content = const Center(
                              key: ValueKey('loading'),
                              child: Padding(
                                padding: EdgeInsets.all(AppSpacing.xl),
                                child: CustomLoading(),
                              ),
                            );
                          } else if (hasError && tables.isEmpty) {
                            content = _MessageCard(
                              key: const ValueKey('error'),
                              message: 'Could not load public tables.',
                              actionLabel: 'Retry',
                              onAction: () => _roomController.getPublicRooms(),
                            );
                          } else if (tables.isEmpty) {
                            content = _MessageCard(
                              key: const ValueKey('empty'),
                              message:
                                  'No open public tables right now. Host one or use Quick Match!',
                              actionLabel: 'Create Public Table',
                              onAction: _openCreateTable,
                            );
                          } else {
                            content = ListView.separated(
                              key: ValueKey('list_${tables.length}'),
                              shrinkWrap: true,
                              itemCount: tables.length,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                final table = tables[index];
                                return SmoothEntrance(
                                  delayFraction: (index * 0.08).clamp(0.0, 0.4),
                                  offset: const Offset(0, 10),
                                  child: AnimatedPressScale(
                                    enabled: !loading,
                                    child: Card(
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(Icons.public_rounded),
                                        ),
                                        title: Text(table.tableName),
                                        subtitle: Text(
                                          '${table.playerCount} / ${table.maxPlayers} players',
                                        ),
                                        trailing: FilledButton.tonal(
                                          onPressed: loading
                                              ? null
                                              : () => _join(table),
                                          child: const Text('Join'),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return const SizedBox(height: AppSpacing.sm);
                              },
                            );
                          }

                          return AnimatedSwitcher(
                            duration: AppMotion.standard,
                            switchInCurve: AppMotion.standardCurve,
                            switchOutCurve: AppMotion.standardCurve,
                            child: content,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OnlineActionCard extends StatelessWidget {
  const _OnlineActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: AppColors.surfaceElevated,
            child: Icon(icon, color: AppColors.actionAccentLight),
          ),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.arrow_forward_rounded),
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
          if (onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel ?? 'Retry'),
            ),
          ],
        ],
      ),
    ),
  );
}
