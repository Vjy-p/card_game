import 'dart:developer';

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/offline/presentation/widgets/user/action_bar/action_button.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_card_face.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class OnlineFourthCardBottomsheet extends StatefulWidget {
  const OnlineFourthCardBottomsheet({super.key, required this.cards});
  final List<CardModel> cards;

  @override
  State<OnlineFourthCardBottomsheet> createState() =>
      _OnlineFourthCardBottomsheetState();
}

class _OnlineFourthCardBottomsheetState
    extends State<OnlineFourthCardBottomsheet> {
  late List<CardModel> availableCards;
  List<CardModel> cardSets = [];
  bool _isShowing = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    availableCards = List.from(widget.cards);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isShowing = true);
    });
  }

  void _addCard(CardModel card) {
    if (cardSets.length >= 4) {
      customToast(message: '4 cards already selected');
      return;
    }
    setState(() {
      cardSets.add(card);
      availableCards.remove(card);
    });
  }

  @override
  Widget build(BuildContext context) {
    final readyToUnlock = cardSets.length == 4;

    return GetBuilder<OnlineGameController>(
      builder: (controller) {
        final screenHeight = MediaQuery.of(context).size.height;
        return Container(
          height: (screenHeight * 0.65).clamp(430.0, screenHeight * 0.9),
          decoration: const BoxDecoration(
            color: AppColors.backgroundSecondary,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                height: 5,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.handleBar,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Unlock Hidden Joker',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Select 4 cards of the same rank (${cardSets.length}/4)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    MaterialButton(
                      minWidth: 30,
                      height: 30,
                      shape: const CircleBorder(),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      color: AppColors.textMuted,
                      child: const Icon(Icons.close, size: 16),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              _buildDragTarget(),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'TAP OR DRAG CARDS ABOVE',
                  style: TextStyle(
                    letterSpacing: 1.2,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfacePrimary,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Wrap(
                      spacing: -20,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: List.generate(availableCards.length, (index) {
                        return _buildDraggableCard(
                          availableCards[index],
                          index,
                        );
                      }),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ActionButton(
                        onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                        label: 'Back',
                        icon: const Icon(Icons.arrow_back_ios, size: 18),
                      ),
                    ),
                    Expanded(
                      child: ActionButton(
                        highlighted: readyToUnlock,
                        onPressed: (!readyToUnlock || _isSubmitting)
                            ? null
                            : () async {
                                final navigator = Navigator.of(context);
                                setState(() => _isSubmitting = true);
                                try {
                                  final bool resp = await controller.unlockJoker(
                                    cardSets,
                                  );
                                  if (!mounted) return;
                                  if (resp) {
                                    log('4th card succesfull');
                                    navigator.pop();
                                  } else if (!controller.hasError.value) {
                                    customToast(message: 'Wrong 4th cards');
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isSubmitting = false);
                                  }
                                }
                              },
                        label: 'Unlock',
                        icon: Icon(
                          Icons.check_circle,
                          size: 18,
                          color: readyToUnlock
                              ? AppColors.actionPrimaryForeground
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDragTarget() {
    return DragTarget<CardModel>(
      onWillAcceptWithDetails: (data) => cardSets.length < 4,
      onAcceptWithDetails: (details) => _addCard(details.data),
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          height: 120,
          margin: const EdgeInsets.symmetric(horizontal: 30),
          duration: AppMotion.fast,
          decoration: BoxDecoration(
            color: isHovering
                ? AppColors.surfaceElevated
                : AppColors.surfacePrimary,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isHovering || cardSets.length == 4
                  ? AppColors.actionBorder
                  : AppColors.borderSubtle,
              width: isHovering || cardSets.length == 4 ? 2 : 1,
            ),
          ),
          child: Center(
            child: cardSets.isEmpty
                ? const Text(
                    'Tap or drop 4 matching cards',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: cardSets.map((card) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            cardSets.remove(card);
                            availableCards.add(card);
                          });
                        },
                        child: _buildMiniCard(card),
                      );
                    }).toList(),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildDraggableCard(CardModel card, int index) {
    return AnimatedScale(
      duration: Duration(milliseconds: 220 + (index * 25)),
      scale: _isShowing ? 1.0 : 0.0,
      curve: Curves.easeOutBack,
      child: GestureDetector(
        onTap: () => _addCard(card),
        child: Draggable<CardModel>(
          data: card,
          feedback: _CardWidget(card: card, isDragging: true),
          childWhenDragging: Opacity(
            opacity: 0.3,
            child: _CardWidget(card: card),
          ),
          child: _CardWidget(card: card),
        ),
      ),
    );
  }

  Widget _buildMiniCard(CardModel card) {
    return TweenAnimationBuilder<double>(
      duration: AppMotion.fast,
      tween: Tween<double>(begin: 0.7, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 50,
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [BoxShadow(color: AppColors.shadowLight, blurRadius: 2)],
        ),
        child: AspectRatio(
          aspectRatio: 5 / 7,
          child: OnlineCardFace(card: card),
        ),
      ),
    );
  }
}

class _CardWidget extends StatelessWidget {
  final CardModel card;
  final bool isDragging;
  const _CardWidget({required this.card, this.isDragging = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: Transform.rotate(
        angle: isDragging ? 0.05 : 0,
        child: Container(
          width: 55,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: isDragging ? AppColors.cardShadow : AppColors.shadowLight,
                blurRadius: isDragging ? 12 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: OnlineCardFace(card: card),
          ),
        ),
      ),
    );
  }
}
