import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:material_ui/material_ui.dart';

class OnlineCardCorner extends StatelessWidget {
  const OnlineCardCorner({super.key, required this.card, this.rotate = false});

  final CardModel card;
  final bool rotate;

  @override
  Widget build(BuildContext context) {
    Widget child = Row(
      // mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          card.cardNumber,
          style: TextStyle(
            // fontSize: 16,
            color: card.suit.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          card.suit.symbol,
          style: TextStyle(fontSize: 12, color: card.suit.color),
        ),
      ],
    );

    if (rotate) {
      child = RotatedBox(quarterTurns: 2, child: child);
    }

    return child;
  }
}
