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

class OnlineDeclareBottomsheet extends StatefulWidget {
  const OnlineDeclareBottomsheet({
    super.key,
    required this.cards,
    required this.fourthCard,
  });
  final List<CardModel> cards;
  final List<CardModel> fourthCard;

  @override
  State<OnlineDeclareBottomsheet> createState() =>
      _OnlineDeclareBottomsheetState();
}

class _OnlineDeclareBottomsheetState extends State<OnlineDeclareBottomsheet> {
  late List<CardModel> availableCards;
  List<List<CardModel>> cardSets = List.generate(4, (_) => []);
  bool _isShowing = false;
  bool _isSubmitting = false;
  int _activeSetIndex = 0;

  @override
  void initState() {
    super.initState();
    availableCards = List.from(widget.cards);
    if (widget.fourthCard.length == 4) {
      for (final CardModel card in widget.fourthCard) {
        availableCards.removeWhere((e) => e.id == card.id);
      }
      _activeSetIndex = 1;
    }
    cardSets[0] = List.from(widget.fourthCard);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isShowing = true);
    });
  }

  bool _isSetLocked(int setIndex) =>
      setIndex == 0 &&
      widget.fourthCard.length == 4 &&
      cardSets.first.length == 4;

  bool _canAcceptIntoSet(int setIndex) {
    if (_isSetLocked(setIndex)) return false;
    final currentLen = cardSets[setIndex].length;
    if (currentLen < 3) return true;
    return currentLen == 3 && !cardSets.any((e) => e.length == 4);
  }

  void _assignCard(CardModel card, int preferredSetIndex) {
    int target = preferredSetIndex;
    if (!_canAcceptIntoSet(target)) {
      target = List.generate(4, (i) => i).firstWhere(
        _canAcceptIntoSet,
        orElse: () => -1,
      );
    }
    if (target == -1) {
      customToast(message: 'All sets are full');
      return;
    }
    setState(() {
      cardSets[target].add(card);
      availableCards.remove(card);
      if (!_canAcceptIntoSet(_activeSetIndex)) {
        final next = List.generate(4, (i) => i).firstWhere(
          _canAcceptIntoSet,
          orElse: () => target,
        );
        _activeSetIndex = next;
      }
    });
  }

  int get _placedCount => cardSets.fold(0, (sum, set) => sum + set.length);

  @override
  Widget build(BuildContext context) {
    final readyToDeclare = _placedCount == 13;

    return GetBuilder<OnlineGameController>(
      builder: (controller) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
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
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Declare Sets',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$_placedCount / 13 cards placed (3 + 3 + 3 + 4)',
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
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: 4,
                    itemBuilder: (context, index) => _buildDragTarget(index),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'TAP OR DRAG CARDS TO SETS',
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
                        highlighted: readyToDeclare,
                        onPressed: (!readyToDeclare || _isSubmitting)
                            ? null
                            : () async {
                                final navigator = Navigator.of(context);
                                final sheetRoute = ModalRoute.of(context);
                                setState(() => _isSubmitting = true);
                                try {
                                  final bool resp = await controller.endGame(
                                    sets: cardSets,
                                  );
                                  if (!mounted) return;
                                  if (resp) {
                                    log('you won the game');
                                    if (sheetRoute != null && sheetRoute.isActive) {
                                      if (sheetRoute.isCurrent) {
                                        navigator.pop();
                                      } else {
                                        navigator.removeRoute(sheetRoute);
                                      }
                                    }
                                  } else if (!controller.hasError.value) {
                                    customToast(message: 'Wrong sets');
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isSubmitting = false);
                                  }
                                }
                              },
                        label: 'Declare',
                        icon: Icon(
                          Icons.check_circle,
                          size: 18,
                          color: readyToDeclare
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

  Widget _buildDragTarget(int setIndex) {
    final bool isLocked = _isSetLocked(setIndex);
    final bool isActive = !isLocked && _activeSetIndex == setIndex;

    return IgnorePointer(
      ignoring: isLocked,
      child: GestureDetector(
        onTap: () => setState(() => _activeSetIndex = setIndex),
        child: DragTarget<CardModel>(
          onWillAcceptWithDetails: (data) => _canAcceptIntoSet(setIndex),
          onAcceptWithDetails: (details) {
            _assignCard(details.data, setIndex);
          },
          builder: (context, candidateData, rejectedData) {
            final bool isHovering = candidateData.isNotEmpty;
            return AnimatedContainer(
              duration: AppMotion.fast,
              decoration: BoxDecoration(
                color: isHovering
                    ? AppColors.surfaceElevated
                    : AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isHovering || isActive
                      ? AppColors.actionBorder
                      : AppColors.borderSubtle,
                  width: isHovering || isActive ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'SET ${setIndex + 1} (${cardSets[setIndex].length})',
                      style: TextStyle(
                        color: isActive
                            ? AppColors.actionAccentLight
                            : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Stack(
                        alignment: AlignmentGeometry.center,
                        children: [
                          Wrap(
                            spacing: -24,
                            runSpacing: 4,
                            alignment: WrapAlignment.center,
                            children: cardSets[setIndex].map((card) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    cardSets[setIndex].remove(card);
                                    availableCards.add(card);
                                    _activeSetIndex = setIndex;
                                  });
                                },
                                child: _buildMiniCard(card),
                              );
                            }).toList(),
                          ),
                          if (isLocked)
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.darkBlue.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.lock,
                                color: AppColors.backgroundSecondary.withValues(
                                  alpha: 0.85,
                                ),
                                size: 24,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDraggableCard(CardModel card, int index) {
    return AnimatedScale(
      duration: Duration(milliseconds: 220 + (index * 25)),
      scale: _isShowing ? 1.0 : 0.0,
      curve: Curves.easeOutBack,
      child: GestureDetector(
        onTap: () => _assignCard(card, _activeSetIndex),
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
