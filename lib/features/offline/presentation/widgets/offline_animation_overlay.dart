import 'dart:async';
import 'dart:math' as math;

import 'package:card_game/core/widgets/card_flight_overlay.dart';
import 'package:card_game/features/offline/controllers/animations/game_animation_controller.dart';
import 'package:card_game/features/offline/controllers/game_controller.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_face.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class OfflineAnimationOverlay extends StatefulWidget {
  const OfflineAnimationOverlay({super.key});

  @override
  State<OfflineAnimationOverlay> createState() =>
      _OfflineAnimationOverlayState();
}

class _OfflineAnimationOverlayState extends State<OfflineAnimationOverlay> {
  Future<void> Function(CardFlightSpec spec)? _enqueue;

  GameAnimationController? get _anim =>
      Get.isRegistered<GameAnimationController>()
      ? Get.find<GameAnimationController>()
      : null;

  @override
  void initState() {
    super.initState();
    _anim?.attachFlightRunner(_runFlight);
  }

  @override
  void dispose() {
    _anim?.detachFlightRunner(_runFlight);
    super.dispose();
  }

  double _seatAngle(int seat) {
    switch (seat) {
      case 1:
        return math.pi / 2;
      case 3:
        return -math.pi / 2;
      default:
        return 0.0;
    }
  }

  Future<void> _runFlight(OfflineCardFlight flight) {
    final enqueue = _enqueue;
    final anim = _anim;
    if (enqueue == null || anim == null) {
      return Future.value();
    }

    final isLocalUser = flight.seat == 0;
    final isDraw = flight.type != OfflineFlightType.discard;

    Offset? resolveStart() {
      switch (flight.type) {
        case OfflineFlightType.drawFromDeck:
          return CardFlightGeometry.centerOf(anim.deckKey);
        case OfflineFlightType.drawFromOpen:
          return CardFlightGeometry.centerOf(anim.openCardKey);
        case OfflineFlightType.discard:
          if (isLocalUser) {
            return flight.startOffsetOverride ??
                CardFlightGeometry.centerOf(anim.actionBarKey) ??
                CardFlightGeometry.centerOf(anim.handKey);
          }
          return CardFlightGeometry.centerOf(anim.seatKeys[flight.seat]);
      }
    }

    Offset? resolveEnd() {
      if (isDraw) {
        if (isLocalUser) {
          final handCount = Get.isRegistered<GameController>()
              ? Get.find<GameController>().table.myCards.length
              : 0;
          return CardFlightGeometry.userHandRightTarget(
            handKey: anim.handKey,
            actionBarKey: anim.actionBarKey,
            cardCount: handCount,
          );
        }
        return CardFlightGeometry.centerOf(anim.seatKeys[flight.seat]);
      }
      return CardFlightGeometry.centerOf(anim.openCardKey);
    }

    final startScale = !isDraw && !isLocalUser ? 0.52 : 1.0;
    final endScale = isDraw && !isLocalUser ? 0.52 : 1.0;
    final startAngle = !isDraw && !isLocalUser ? _seatAngle(flight.seat) : 0.0;
    final endAngle = isDraw && !isLocalUser ? _seatAngle(flight.seat) : 0.0;

    final startFaceUp =
        flight.type == OfflineFlightType.drawFromOpen ||
        (flight.type == OfflineFlightType.discard && isLocalUser);
    final flipToFront =
        flight.card != null &&
        ((flight.type == OfflineFlightType.drawFromDeck && isLocalUser) ||
            (flight.type == OfflineFlightType.discard && !isLocalUser));

    final spec = CardFlightSpec(
      resolveStart: resolveStart,
      resolveEnd: resolveEnd,
      startScale: startScale,
      endScale: endScale,
      startAngle: startAngle,
      endAngle: endAngle,
      startFaceUp: startFaceUp,
      flipToFront: flipToFront,
      duration: isLocalUser
          ? const Duration(milliseconds: 430)
          : const Duration(milliseconds: 400),
      frontBuilder: (_) => flight.card != null
          ? CardFace(card: flight.card!)
          : const CardBack(),
      backBuilder: (_) => const CardBack(),
    );

    return enqueue(spec);
  }

  @override
  Widget build(BuildContext context) {
    return CardFlightOverlay(
      onRegister: (enqueue) => _enqueue = enqueue,
      onUnregister: () => _enqueue = null,
    );
  }
}
