import 'package:card_game/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class OnlineActionCard extends StatelessWidget {
  const OnlineActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceElevated,
          child: Icon(icon, color: AppColors.actionAccentLight),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.cardBackBorder),
        ),
        trailing: const Icon(Icons.arrow_forward_rounded),
      ),
    );
  }
}
