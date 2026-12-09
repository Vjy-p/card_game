import 'package:card_game/core/widgets/card_flight_overlay.dart';
import 'package:card_game/features/offline/models/playing_card.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

typedef AnimationTask = Future<void> Function();

enum OfflineFlightType { drawFromDeck, drawFromOpen, discard }

class OfflineCardFlight {
  const OfflineCardFlight({
    required this.type,
    required this.seat,
    this.card,
    this.startOffsetOverride,
  });

  final OfflineFlightType type;
  final int seat;
  final PlayingCard? card;
  final Offset? startOffsetOverride;
}

class GameAnimationController extends GetxService {
  final RxBool isDealing = false.obs;
  final RxBool isAnimating = false.obs;

  final deckKey = GlobalKey();
  final openCardKey = GlobalKey();
  final handKey = GlobalKey();
  final actionBarKey = GlobalKey();
  final Map<int, GlobalKey> seatKeys = {
    0: GlobalKey(),
    1: GlobalKey(),
    2: GlobalKey(),
    3: GlobalKey(),
  };

  /// Card id temporarily hidden in the user's hand while its draw flight
  /// lands into place.
  final RxnString suppressedHandCardId = RxnString();

  /// Card id temporarily hidden on the open pile while a discard flight is in
  /// the air.
  final RxnString suppressedOpenCardId = RxnString();
  PlayingCard? fallbackOpenCard;

  Future<void> Function(OfflineCardFlight flight)? _flightRunner;
  int _activeFlights = 0;

  bool get hasFlightRunner => _flightRunner != null;

  void attachFlightRunner(
    Future<void> Function(OfflineCardFlight flight) runner,
  ) {
    _flightRunner = runner;
  }

  void detachFlightRunner(
    Future<void> Function(OfflineCardFlight flight) runner,
  ) {
    if (_flightRunner == runner) {
      _flightRunner = null;
      _activeFlights = 0;
      isAnimating.value = false;
    }
  }

  Offset? resolveUserCardCenter({
    required String cardId,
    required List<PlayingCard> cards,
    bool isSelected = true,
  }) {
    final index = cards.indexWhere((c) => c.id == cardId);
    return CardFlightGeometry.userHandCardCenter(
      handKey: handKey,
      actionBarKey: actionBarKey,
      index: index,
      cardCount: cards.length,
      isSelected: isSelected,
    );
  }

  Future<void> playFlight(OfflineCardFlight flight) async {
    final runner = _flightRunner;
    if (runner == null) return;

    _activeFlights++;
    isAnimating.value = true;
    try {
      await runner(flight);
    } finally {
      _activeFlights = (_activeFlights - 1).clamp(0, 999);
      if (_activeFlights == 0) {
        isAnimating.value = false;
      }
    }
  }

  void reset() {
    _activeFlights = 0;
    isDealing.value = false;
    isAnimating.value = false;
    suppressedHandCardId.value = null;
    suppressedOpenCardId.value = null;
    fallbackOpenCard = null;
  }

  void startDealing() => isDealing.value = true;
  void stopDealing() => isDealing.value = false;

  Future<void> playInitialDeal() async {}

  Future<void> animateDrawCard() async {}

  Future<void> animateTakeOpenCard() async {}

  Future<void> animateDiscard() async {}

  Future<void> animateDeclare() async {}

  Future<void> animateWin() async {}
}
