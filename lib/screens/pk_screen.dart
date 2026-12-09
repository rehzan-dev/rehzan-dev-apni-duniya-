import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// PK Battle (Structure Module K) — two hosts compete on gift score
/// for a set time; supporters and results are tracked.
class PkScreen extends StatelessWidget {
  const PkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hosts = state.users.where((u) => u.isHost).toList();
    final a = hosts.isNotEmpty ? hosts[0] : null;
    final b = hosts.length > 4 ? hosts[4] : null;
    return GradientScaffold(
      title: 'PK Battle',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
          child: Column(children: [
            const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.flash_on, color: AppColors.goldDark, size: 18), SizedBox(width: 6), Text('LIVE PK', style: TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              if (a != null) _fighter(a.name, a),
              const Text('VS', style: TextStyle(color: AppColors.textDark, fontSize: 22, fontWeight: FontWeight.w900)),
              if (b != null) _fighter(b.name, b),
            ]),
            const SizedBox(height: 14),
            // Score bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(children: [
                Expanded(flex: 62, child: Container(color: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 6), child: const Center(child: Text('62,450', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))))),
                Expanded(flex: 38, child: Container(color: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 6), child: const Center(child: Text('38,120', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))))),
              ]),
            ),
            const SizedBox(height: 10),
            const Text('04:32 remaining · Gifts sent during PK count as score', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('How PK works', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        const Card(child: ListTile(leading: Icon(Icons.sports_kabaddi, color: AppColors.purple), title: Text('Two hosts compete live'), subtitle: Text('Each host battles from his own room for a fixed time'))),
        const Card(child: ListTile(leading: Icon(Icons.card_giftcard, color: AppColors.purple), title: Text('Gifts = score'), subtitle: Text('Every gift sent during the battle adds to that host\'s score'))),
        const Card(child: ListTile(leading: Icon(Icons.emoji_events, color: AppColors.purple), title: Text('Winner & rewards'), subtitle: Text('Winner is announced on the PK leaderboard with rewards'))),
        const SizedBox(height: 10),
        const Text('Top Supporters', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        ...state.users.take(3).map((u) => Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
              leading: UserAvatar(user: u, size: 40),
              title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${formatCount(u.points)} points contributed'),
            ))),
      ]),
    );
  }

  Widget _fighter(String name, dynamic u) => Column(children: [
        UserAvatar(user: u, size: 64, showFrame: true),
        const SizedBox(height: 6),
        Text(name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700)),
      ]);
}
