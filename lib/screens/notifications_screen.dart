import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';

/// Notifications matched to 24-notifications.webp: AD header, NOTIFICATIONS gold ribbon,
/// Coins Earned pill, stacked purple-glass gold-bordered notification cards with glossy icons,
/// and bottom "You are all caught up" pill.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              RoyalBrandHeader(
                subtitle: 'Voice-Chat • Earn Rewards',
                trailing: IconButton(
                  icon: const Icon(Icons.done_all_rounded, color: AppColors.goldLight),
                  tooltip: 'Mark all read',
                  onPressed: () => state.markAllNotificationsRead(),
                ),
              ),
              const Center(child: RoyalRibbon(text: 'NOTIFICATIONS', leadingIcon: Icons.diamond_rounded, trailingIcon: Icons.favorite_rounded)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RoyalCurrencyPill(
                    icon: Icons.monetization_on_rounded,
                    iconColor: AppColors.goldBright,
                    text: '${fmtMoney(state.coins)} Coins',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: state.notifications.isEmpty
                    ? const Center(child: Text('No notifications', style: TextStyle(color: AppColors.textMuted)))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: state.notifications.length + 1,
                        itemBuilder: (_, i) {
                          if (i == state.notifications.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.cardGlassGradient,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.gold.withOpacity(0.75)),
                                  ),
                                  child: const Text('You are all caught up. No more notifications.', style: TextStyle(color: AppColors.goldLight, fontSize: 11.5, fontWeight: FontWeight.w600)),
                                ),
                              ),
                            );
                          }
                          final n = state.notifications[i];
                          final grad = i % 3 == 0
                              ? AppColors.pinkGradient
                              : i % 3 == 1
                                  ? AppColors.blueGradient
                                  : AppColors.goldGradient;
                          final icon = n.title.toLowerCase().contains('gift')
                              ? Icons.card_giftcard_rounded
                              : n.title.toLowerCase().contains('salary') || n.title.toLowerCase().contains('coin')
                                  ? Icons.monetization_on_rounded
                                  : n.title.toLowerCase().contains('pk')
                                      ? Icons.flash_on_rounded
                                      : Icons.campaign_rounded;
                          return RoyalCard(
                            margin: const EdgeInsets.only(bottom: 10),
                            gradient: n.read ? AppColors.cardGlassGradient : AppColors.cardMagentaGradient,
                            child: Row(children: [
                              GlossyIcon(icon: icon, size: 44, gradient: grad),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    Expanded(child: Text(n.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14.5))),
                                    if (!n.read)
                                      Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.goldBright, shape: BoxShape.circle)),
                                  ]),
                                  const SizedBox(height: 3),
                                  Text(n.body, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                                ]),
                              ),
                            ]),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
