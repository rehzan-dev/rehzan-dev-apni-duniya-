import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// VIP tiers & benefits (Structure Module O).
/// ⚠️ Tier prices are sample values — final prices are a client decision.
class VipScreen extends StatelessWidget {
  const VipScreen({super.key});

  static const tiers = [
    {'level': 1, 'coins': 1000, 'name': 'VIP 1'},
    {'level': 2, 'coins': 3000, 'name': 'VIP 2'},
    {'level': 3, 'coins': 8000, 'name': 'VIP 3'},
    {'level': 4, 'coins': 20000, 'name': 'VIP 4'},
    {'level': 5, 'coins': 50000, 'name': 'VIP 5'},
    {'level': 6, 'coins': 120000, 'name': 'VIP 6'},
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'VIP Privileges',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.deepPurple, borderRadius: BorderRadius.circular(20)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(Icons.workspace_premium, color: AppColors.gold, size: 30), SizedBox(width: 10), Text('Become VIP', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800))]),
            SizedBox(height: 8),
            Text('Exclusive profile frame, special entry animation, VIP badge, priority support and more.', style: TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 14),
        ...tiers.map((t) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: AppColors.purple, child: Text('${t['level']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                title: Text(t['name'] as String, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('30 days · frame + entry effect + badge'),
                trailing: GoldButton(label: '${t['coins']} coins', icon: Icons.monetization_on, onPressed: () {
                  final err = state.activateVip(t['level'] as int, t['coins'] as int);
                  showToast(context, err ?? '${t['name']} activated for 30 days');
                }),
              ),
            )),
        const Text('Prices shown are sample values. Final VIP prices are set from the Admin Dashboard.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
    );
  }
}
