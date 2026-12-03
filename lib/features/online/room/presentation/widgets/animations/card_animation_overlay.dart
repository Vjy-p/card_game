import 'dart:ui';

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/models/card_animation_type.dart';
import 'package:card_game/features/online/room/models/online_player_view_data.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_player_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardAnimationOverlay extends StatefulWidget {
  const CardAnimationOverlay({super.key});

  @override
  State<CardAnimationOverlay> createState() => _CardAnimationOverlayState();
}

class _CardAnimationOverlayState extends State<CardAnimationOverlay>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<OnlineGameController>();

  late final AnimationController animationController;
  late final Animation<double> animation;
  late final Worker _flightWorker;

  Offset? start;
  Offset? end;
  Offset? control;

  CardFlight? _activeFlight;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOutCubic,
    );

    _flightWorker = ever(controller.cardFlight, (CardFlight? flight) {
      if (flight == null) return;
      _prepareAnimation(flight);
    });
  }

  Offset? _center(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    return renderObject.localToGlobal(renderObject.size.center(Offset.zero));
  }

  Offset? _handTarget(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final size = renderObject.size;

    const widthFraction = 0.68;
    const heightFraction = -0.5;

    final local = Offset(
      size.width * widthFraction,
      size.height * heightFraction,
    );
    return renderObject.localToGlobal(local);
  }

  Future<void> _prepareAnimation(CardFlight flight) async {
    switch (flight.type) {
      case CardAnimationType.drawFromDeck:
        start = _center(controller.deckKey);
        break;

      case CardAnimationType.drawFromOpen:
        start = _center(controller.openCardKey);
        break;

      default:
        return;
    }

    end = _handTarget(controller.handKey);
    if (start == null || end == null) {
      controller.cardFlight.value = null;
      return;
    }

    final double midX = (start!.dx + end!.dx) / 2;
    const double arcHeight = 100;
    control = Offset(
      midX,
      (start!.dy < end!.dy ? start!.dy : end!.dy) - arcHeight,
    );

    _activeFlight = flight;
    if (!mounted) return;
    setState(() {});

    await animationController.forward();
    if (!mounted) return;

    animationController.reset();
    _activeFlight = null;
    controller.cardFlight.value = null;
  }

  Offset _bezier(double t) {
    final p0 = start!;
    final p1 = control!;
    final p2 = end!;

    final x =
        (1 - t) * (1 - t) * p0.dx + 2 * (1 - t) * t * p1.dx + t * t * p2.dx;
    final y =
        (1 - t) * (1 - t) * p0.dy + 2 * (1 - t) * t * p1.dy + t * t * p2.dy;

    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Obx(() {
        final flight = controller.cardFlight.value;

        if (flight == null ||
            start == null ||
            end == null ||
            control == null ||
            _activeFlight == null) {
          return const SizedBox();
        }

        final bool isDeckDraw =
            _activeFlight!.type == CardAnimationType.drawFromDeck;

        final cardWidget = Material(
          color: AppColors.transparent,
          elevation: 12,
          child: SizedBox(
            height: CardDimensions.height(context),
            width: CardDimensions.width(context),
            child: isDeckDraw
                ? const CardBack()
                : OnlinePlayerCardWidget(
                    data: OnlinePlayerViewData(
                      card: _activeFlight!.card,
                      selected: false,
                    ),
                  ),
          ),
        );

        return RepaintBoundary(
          child: AnimatedBuilder(
            animation: animation,
            builder: (_, child) {
              final offset = _bezier(animation.value);
              final rotation = lerpDouble(.20, 0, animation.value)!;
              final scale = lerpDouble(.92, 1, animation.value)!;
              final opacity = Curves.easeOut.transform(
                (animation.value / 0.25).clamp(0.0, 1.0),
              );

              return Stack(
                children: [
                  Positioned(
                    left: offset.dx,
                    top: offset.dy,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.rotate(
                        angle: rotation,
                        child: Transform.scale(
                          scale: scale,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            child: cardWidget,
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _flightWorker.dispose();
    animationController.dispose();
    super.dispose();
  }
}
