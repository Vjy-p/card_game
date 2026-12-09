import 'package:card_game/core/widgets/card_flight_overlay.dart';
import 'package:card_game/features/offline/presentation/widgets/cards/card_back.dart';
import 'package:card_game/features/online/room/controllers/online_game_controller.dart';
import 'package:card_game/features/online/room/models/card_animation_type.dart';
import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/seat_player.dart';
import 'package:card_game/features/online/room/presentation/widgets/online_card_face.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class CardAnimationOverlay extends StatefulWidget {
  const CardAnimationOverlay({super.key});

  @override
  State<CardAnimationOverlay> createState() => _CardAnimationOverlayState();
}

class _CardAnimationOverlayState extends State<CardAnimationOverlay> {
  final controller = Get.find<OnlineGameController>();
  Future<void> Function(CardFlightSpec spec)? _enqueue;

  @override
  void initState() {
    super.initState();
    controller.attachFlightRunner(_runFlight);
  }

  @override
  void dispose() {
    controller.detachFlightRunner(_runFlight);
    super.dispose();
  }

  double _seatTilt(SeatPosition seat) {
    switch (seat) {
      case SeatPosition.left:
        return -0.22;
      case SeatPosition.right:
        return 0.22;
      case SeatPosition.top:
      case SeatPosition.bottom:
        return 0.0;
    }
  }

  CardModel? _resolveCard(CardFlight flight) {
    if (flight.card != null) return flight.card;
    final id = flight.cardId;
    if (id == null) return null;
    return controller.myHand.firstWhereOrNull((c) => c.id == id) ??
        controller.allCards.firstWhereOrNull((c) => c.id == id);
  }

  Future<void> _runFlight(CardFlight flight) {
    final enqueue = _enqueue;
    if (enqueue == null) {
      return Future.value();
    }
    if (flight.type == CardAnimationType.deal) {
      return Future.value();
    }

    final isLocalUser = flight.seat == SeatPosition.bottom;
    final isDraw = flight.type != CardAnimationType.discard;
    final card = _resolveCard(flight);

    Offset? resolveStart() {
      switch (flight.type) {
        case CardAnimationType.drawFromDeck:
          return CardFlightGeometry.centerOf(controller.deckKey);
        case CardAnimationType.drawFromOpen:
          return CardFlightGeometry.centerOf(controller.openCardKey);
        case CardAnimationType.discard:
          if (isLocalUser) {
            return flight.startOffsetOverride ??
                CardFlightGeometry.centerOf(controller.actionBarKey) ??
                CardFlightGeometry.centerOf(controller.handKey);
          }
          return CardFlightGeometry.centerOf(controller.seatKeys[flight.seat]);
        case CardAnimationType.deal:
          return null;
      }
    }

    Offset? resolveEnd() {
      if (isDraw) {
        if (isLocalUser) {
          return CardFlightGeometry.userHandRightTarget(
            handKey: controller.handKey,
            actionBarKey: controller.actionBarKey,
            cardCount: controller.myHand.length,
          );
        }
        return CardFlightGeometry.centerOf(controller.seatKeys[flight.seat]);
      }
      return CardFlightGeometry.centerOf(controller.openCardKey);
    }

    final startScale = !isDraw && !isLocalUser ? 0.56 : 1.0;
    final endScale = isDraw && !isLocalUser ? 0.56 : 1.0;
    final startAngle = !isDraw && !isLocalUser ? _seatTilt(flight.seat) : 0.0;
    final endAngle = isDraw && !isLocalUser ? _seatTilt(flight.seat) : 0.0;

    final startFaceUp =
        flight.type == CardAnimationType.drawFromOpen ||
        (flight.type == CardAnimationType.discard && isLocalUser);
    final flipToFront =
        card != null &&
        ((flight.type == CardAnimationType.drawFromDeck && isLocalUser) ||
            (flight.type == CardAnimationType.discard && !isLocalUser));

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
          ? const Duration(milliseconds: 440)
          : const Duration(milliseconds: 400),
      frontBuilder: (_) {
        final resolved = _resolveCard(flight);
        return resolved != null
            ? OnlineCardFace(card: resolved)
            : const CardBack();
      },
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
