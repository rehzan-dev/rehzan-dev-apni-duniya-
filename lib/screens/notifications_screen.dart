import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Notifications (Structure P4).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Notifications',
      actions: [
        IconButton(icon: const Icon(Icons.done_all, color: AppColors.deepPurple), tooltip: 'Mark all read', onPressed: () => state.markAllNotificationsRead()),
      ],
      body: state.notifications.isEmpty
          ? const Center(child: Text('No notifications', style: TextStyle(color: AppColors.textMuted)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.notifications.length,
              itemBuilder: (_, i) {
                final n = state.notifications[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: n.read ? Colors.white : AppColors.gold.withValues(alpha: 0.12),
                  child: ListTile(
                    leading: const Icon(Icons.notifications, color: AppColors.purple),
                    title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(n.body),
                    trailing: n.read ? null : const Icon(Icons.circle, size: 9, color: AppColors.goldDark),
                  ),
                );
              },
            ),
    );
  }
}
