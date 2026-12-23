import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'room_settings_screen.dart';
import 'pk_screen.dart';
import 'wallet_screen.dart';

/// Room Tools panel (demo §3.7): Lucky Bag, PK, Effects, Sound,
/// Admin + Room Settings, Clean Charm Value, Clear Chat + status panel.
class RoomToolsScreen extends StatelessWidget {
  const RoomToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Tools',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('LIVE ROOM CONTROL — Your quick-access tools panel', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _tool(context, Icons.card_giftcard, 'Lucky Bag', AppColors.pink, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LuckyBagScreen())))),
          const SizedBox(width: 10),
          Expanded(child: _tool(context, Icons.sports_martial_arts, 'PK', AppColors.royalBlue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PkScreen())))),
          const SizedBox(width: 10),
          Expanded(child: _tool(context, Icons.auto_awesome, 'Effects', AppColors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EffectsScreen())))),
        ]),
        const SizedBox(height: 12),
        const Text('Room Controls', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _tool(context, state.roomSoundOn ? Icons.volume_up : Icons.volume_off, 'Sound', AppColors.success, () {
            state.roomSoundOn = !state.roomSoundOn;
            state.touchRoom();
            showToast(context, state.roomSoundOn ? 'Sound ON' : 'Sound OFF');
          })),
          const SizedBox(width: 10),
          Expanded(child: _tool(context, Icons.shield, 'Admin + Settings', AppColors.goldDark, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen())))),
          const SizedBox(width: 10),
          Expanded(child: _tool(context, Icons.diamond, 'Clean Charm', AppColors.skyBlue, () => showToast(context, 'Charm changes require verification.'))),
        ]),
        const SizedBox(height: 12),
        const Text('Chat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: ListTile(
          leading: const Icon(Icons.delete_sweep, color: Colors.red),
          title: const Text('Clear Chat', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Remove all messages from the room chat'),
          onTap: () {
            state.clearRoomChat();
            showToast(context, 'Room chat cleared');
          },
        )),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _status('Charm level', '${state.charmLevel}'),
            _status('Sound', state.roomSoundOn ? 'ON' : 'OFF'),
            _status('Effects', state.roomEffects.values.every((v) => v) ? 'ON' : 'Custom'),
            _status('Chat messages', '${state.roomChat.length}'),
          ]),
        ),
      ]),
    );
  }

  Widget _status(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    );
  }

  Widget _tool(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
        child: Column(children: [
          GlossyIcon(icon: icon, size: 46, color: Colors.white, gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.65)])),
          const SizedBox(height: 7),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        ]),
      ),
    );
  }
}

/// Lucky Bag (demo §3.7.1): 5,000 / 10,000 / 20,000 / 50,000 coin bags
/// split among 5–50 receivers; sending goes through the wallet ledger.
class LuckyBagScreen extends StatefulWidget {
  const LuckyBagScreen({super.key});
  @override
  State<LuckyBagScreen> createState() => _LuckyBagScreenState();
}

class _LuckyBagScreenState extends State<LuckyBagScreen> {
  int _amount = 5000;
  int _receivers = 20;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Room Lucky Bag',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Select a Lucky Bag amount', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: [5000, 10000, 20000, 50000].map((a) {
            final selected = _amount == a;
            return InkWell(
              onTap: () => setState(() => _amount = a),
              child: Container(
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.goldGradient : null,
                  color: selected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.5)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.card_giftcard, color: AppColors.deepPurple, size: 21),
                  const SizedBox(width: 7),
                  Text('${fmtMoney(a)} Coins', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppColors.deepPurple)),
                ]),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const Text('Number of Received', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, children: [5, 10, 20, 30, 40, 50].map((n) {
          final selected = _receivers == n;
          return ChoiceChip(
            label: Text('$n'),
            selected: selected,
            selectedColor: AppColors.purple,
            labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w700),
            onSelected: (_) => setState(() => _receivers = n),
          );
        }).toList()),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
          child: Text('Selected: ${fmtMoney(_amount)} Coins · $_receivers Received', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.deepPurple)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: GoldButton(label: 'SEND', onPressed: () {
            final err = state.sendLuckyBag(_amount, _receivers);
            if (err != null) {
              showToast(context, err);
            } else {
              showToast(context, 'Lucky Bag of ${fmtMoney(_amount)} coins sent for $_receivers people');
              Navigator.pop(context);
            }
          }),
        ),
        const SizedBox(height: 12),
        Card(child: ListTile(
          leading: const Icon(Icons.account_balance_wallet, color: AppColors.goldDark),
          title: Text('My Coins — ${fmtMoney(state.coins)} Coins', style: const TextStyle(fontWeight: FontWeight.w700)),
          trailing: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())), child: const Text('Recharge')),
        )),
      ]),
    );
  }
}

/// Effect Settings (demo §3.7.3): 8 toggles.
class EffectsScreen extends StatelessWidget {
  const EffectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Effect Settings',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Choose which room effects you want to turn on or off.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 10),
        Card(child: Column(children: effectNames.map((e) => SwitchListTile(
              title: Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
              subtitle: Text(e.$2, style: const TextStyle(fontSize: 12)),
              value: state.roomEffects[e.$1] ?? true,
              activeThumbColor: AppColors.purple,
              onChanged: (v) {
                state.setRoomEffect(e.$1, v);
                showToast(context, '${e.$1} ${v ? 'enabled' : 'disabled'}');
              },
            )).toList())),
      ]),
    );
  }
}
