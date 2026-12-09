import 'package:card_game/core/responsive/get_device.dart';
import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_radius.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_card_face.dart';
import 'package:card_game/utils/custom_back_button.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class OnlineRankingScreen extends StatefulWidget {
  const OnlineRankingScreen({super.key});

  @override
  State<OnlineRankingScreen> createState() => _OnlineRankingScreenState();
}

class _OnlineRankingScreenState extends State<OnlineRankingScreen> {
  late ConfettiController confettiController;
  bool confettiPlaying = false;

  @override
  void initState() {
    super.initState();
    confettiController = ConfettiController(
      duration: const Duration(seconds: 5),
    );
  }

  @override
  void dispose() {
    confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = GetDevice.isMobile(context);
    final isTablet = GetDevice.isTablet(context);

    return GetBuilder<OnlineGameController>(
      builder: (controller) {
        if (controller.isWinner.value && !confettiPlaying) {
          confettiPlaying = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            confettiController.play();
          });
        }
        return Stack(
          alignment: AlignmentGeometry.topCenter,
          children: [
            Positioned.fill(
              child: Scaffold(
                appBar: AppBar(
                  leading: const CustomBackButton(),
                  title: const Text('Winners'),
                ),
                body: Align(
                  alignment: AlignmentGeometry.topCenter,
                  child: Container(
                    constraints: isMobile
                        ? null
                        : BoxConstraints(
                            maxWidth: isTablet
                                ? Get.width * 0.8
                                : Get.width / 2,
                          ),
                    alignment: Alignment.topCenter,
                    child: controller.rankings.isEmpty
                        ? const Center(
                            child: Text(
                              'Rankings unavailable.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.separated(
                            itemCount: controller.rankings.length,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                              horizontal: AppSpacing.md,
                            ),
                            itemBuilder: (context, index) {
                              final player = controller.rankings[index];
                              final isFirst = index == 0;
                              final handWidth = player.cards.isEmpty
                                  ? 65.0
                                  : 65.0 + (player.cards.length - 1) * 26.0;

                              return ExpansionTile(
                                initiallyExpanded: isFirst,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                  side: BorderSide(
                                    color: isFirst
                                        ? AppColors.actionPrimary.withValues(
                                            alpha: 0.6,
                                          )
                                        : AppColors.borderSubtle,
                                  ),
                                ),
                                collapsedShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                  side: BorderSide(
                                    color: isFirst
                                        ? AppColors.actionPrimary.withValues(
                                            alpha: 0.5,
                                          )
                                        : AppColors.borderSubtle,
                                  ),
                                ),
                                dense: true,
                                backgroundColor: AppColors.surfaceElevated,
                                collapsedBackgroundColor:
                                    AppColors.surfacePrimary,
                                leading: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: isFirst
                                      ? AppColors.gold
                                      : AppColors.backgroundSecondary,
                                  child: isFirst
                                      ? const Icon(
                                          Icons.emoji_events_rounded,
                                          color:
                                              AppColors.actionPrimaryForeground,
                                          size: 18,
                                        )
                                      : Text(
                                          '#${index + 1}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                ),
                                title: Text(
                                  player.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: isFirst
                                        ? AppColors.gold
                                        : AppColors.textSecondary,
                                    fontWeight: isFirst
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                ),
                                trailing: Text(
                                  '${player.score} pts',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: isFirst
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                tilePadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                childrenPadding: const EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  0,
                                  AppSpacing.md,
                                  AppSpacing.md,
                                ),
                                children: [
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    child: SizedBox(
                                      width: handWidth,
                                      height: 105,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: List.generate(
                                          player.cards.length,
                                          (i) {
                                            return Positioned(
                                              top: 0,
                                              left: i * 26.0,
                                              child: SizedBox(
                                                width: 65,
                                                child: AspectRatio(
                                                  aspectRatio: 0.656,
                                                  child: OnlineCardFace(
                                                    card: player.cards[i],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                            separatorBuilder: (context, index) {
                              return const SizedBox(height: AppSpacing.sm);
                            },
                          ),
                  ),
                ),
                bottomNavigationBar: BottomAppBar(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: isMobile
                              ? Get.width - 32
                              : isTablet
                              ? Get.width * 0.8
                              : Get.width / 2,
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          spacing: AppSpacing.sm,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: ActionButton(
                                onPressed: () => Get.back(),
                                label: 'Table',
                                icon: const Icon(
                                  Icons.arrow_back_ios_new,
                                  size: 18,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ActionButton(
                                highlighted: true,
                                onPressed: () async {
                                  controller.clearData();
                                  await Future.delayed(
                                    const Duration(microseconds: 100),
                                  );
                                  AppRoute.home.offAll();
                                },
                                label: 'Home',
                                icon: const Icon(
                                  Icons.home_rounded,
                                  size: 18,
                                  color: AppColors.actionPrimaryForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ConfettiWidget(
              confettiController: confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: true,
              numberOfParticles: 30,
              gravity: 0.1,
              colors: AppColors.colorsList,
            ),
          ],
        );
      },
    );
  }
}
