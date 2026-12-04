import 'dart:ui';

import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/seat_player.dart';

enum CardAnimationType { drawFromDeck, drawFromOpen, discard, deal }

class CardFlight {
  const CardFlight({
    required this.type,
    this.card,
    this.cardId,
    this.seat = SeatPosition.bottom,
    this.playerId,
    this.startOffsetOverride,
  });

  final CardModel? card;
  final CardAnimationType type;
  final String? cardId;
  final SeatPosition seat;
  final String? playerId;
  final Offset? startOffsetOverride;
}
