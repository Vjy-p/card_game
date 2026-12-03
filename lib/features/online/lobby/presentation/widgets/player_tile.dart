import 'package:card_game/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PlayerTile extends StatelessWidget {
  const PlayerTile({
    super.key,
    required this.name,
    required this.isHost,
    required this.connected,
  });

  final String name;
  final bool isHost;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'P';

    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(initial)),
        title: Text(name),
        subtitle: isHost ? const Text('Host') : null,
        trailing: Icon(
          connected ? Icons.circle : Icons.circle_outlined,
          color: connected ? AppColors.success : AppColors.error,
        ),
      ),
    );
  }
}
