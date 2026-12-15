import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// VIP Items (demo §6.4): tabs My Pocket / VIP One–Five, six items per
/// tier with the demo's exact prices, duration options 3/7/15/30 days
/// (price does not change with duration, as in the demo), Send + Purchase.
class VipScreen extends StatefulWidget {
  const VipScreen({super.key});
  @override
  State<VipScreen> createState() => _VipScreenState();
}

class _VipItem {
  final String name;
  final IconData icon;
  final String asset; // v1.9.0 premium art
  final List<int> prices; // VIP One..Five
  const _VipItem(this.name, this.icon, this.asset, this.prices);
}

// v1.9.0 — beautiful entries/frames/effects art (client 2026-12-13).
const _items = <_VipItem>[
  _VipItem('VIP Entry', Icons.castle, 'assets/generated/frame_wings.webp', [500, 800, 1200, 1800, 2500]),
  _VipItem('VIP Frame', Icons.image, 'assets/generated/frame_royal.webp', [700, 1000, 1500, 2200, 3000]),
  _VipItem('VIP Effect', Icons.auto_awesome, 'assets/generated/frame_galaxy.webp', [800, 1100, 1600, 2400, 3200]),
  _VipItem('VIP Sound', Icons.mic, 'assets/generated/badge_03.webp', [600, 900, 1300, 2000, 2800]),
  _VipItem('VIP Chat Card', Icons.chat_bubble, 'assets/generated/frame_hearts.webp', [400, 700, 1000, 1500, 2200]),
  _VipItem('VIP Room Card', Icons.meeting_room, 'assets/generated/icon_room.webp', [900, 1200, 1800, 2600, 3500]),
];

const _tierNames = ['One', 'Two', 'Three', 'Four', 'Five'];

class _VipScreenState extends State<VipScreen> {
  int _tab = 1; // 0 = My Pocket, 1..5 = VIP tier
  int _days = 3;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'VIP Items',
      body: Column(children: [
        // v1.9.0 (client) — Asia Official/Jutt Sahab picture REMOVED;
        // the Apni Duniya combined logo goes here instead.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.gold, width: 2)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset('assets/generated/apni_duniya_logo.webp', width: double.infinity, height: 210, fit: BoxFit.cover),
            ),
          ),
        ),
        // Monthly-VIP effect (Hoby mvip7 SVGA, staged).
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(children: [
            SvgaAnim(asset: AnimCatalog.svgaMvip7, size: 36, fallbackIcon: Icons.workspace_premium, fallbackColor: AppColors.goldDark),
            SizedBox(width: 8),
            Text('VIP member effects', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ]),
        ),
        // Tabs — wrapped into rows so every tab is fully visible; no
        // pill is ever half-cut off at the right edge.
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _tabChip(0, Icons.account_balance_wallet, 'My Pocket'),
              ...[1, 2, 3, 4, 5].map((l) => _tabChip(l, Icons.workspace_premium, 'VIP ${_tierNames[l - 1]}')),
            ],
          ),
        ),
        Expanded(child: _tab == 0 ? _pocket(state) : _tierList(context, state, _tab)),
      ]),
    );
  }

  Widget _tabChip(int index, IconData icon, String label) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.6)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: selected ? Colors.white : AppColors.goldDark),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: selected ? Colors.white : AppColors.textDark)),
        ]),
      ),
    );
  }

  Widget _pocket(AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('My Pocket', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 6),
      const Text('Your VIP items are shown in My Pocket.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
      const SizedBox(height: 12),
      if (state.myPocket.isEmpty)
        const Card(child: Padding(padding: EdgeInsets.all(22), child: Center(child: Text('No VIP items yet — purchase from a VIP tab.', style: TextStyle(color: AppColors.textMuted)))))
      else
        ...state.myPocket.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.workspace_premium, color: AppColors.goldDark),
                title: Text(p, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              ),
            )),
    ]);
  }

  Widget _tierList(BuildContext context, AppState state, int level) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 24),
          const SizedBox(width: 9),
          Text('Choose Your VIP Item — VIP ${_tierNames[level - 1]}', style: const TextStyle(color: AppColors.deepPurple, fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(width: 9),
          const Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 24),
        ]),
      ),
      const SizedBox(height: 12),
      ..._items.map((item) => _itemCard(context, state, item, level)),
    ]);
  }

  Widget _itemCard(BuildContext context, AppState state, _VipItem item, int level) {
    final price = item.prices[level - 1];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            InkWell(
              onTap: () => _preview(context, item),
              child: AssetIcon(asset: item.asset, size: 56, fallback: item.icon),
            ),
            const SizedBox(width: 11),
            Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
            const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 24, fallback: Icons.monetization_on),
            Text(' ${fmtMoney(price)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark, fontSize: 15)),
          ]),
          const SizedBox(height: 9),
          Wrap(spacing: 6, children: [3, 7, 15, 30].map((d) {
            final selected = _days == d;
            return ChoiceChip(
              label: Text('$d Days'),
              selected: selected,
              selectedColor: AppColors.purple,
              labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 12),
              onSelected: (_) => setState(() => _days = d),
            );
          }).toList()),
          const SizedBox(height: 9),
          Row(children: [
            Expanded(child: GoldButton(label: 'Send', compact: true, onPressed: () => _sendDialog(context, state, item, level, price))),
            const SizedBox(width: 10),
            Expanded(child: GoldButton(label: 'Purchase', compact: true, onPressed: () {
              final label = '${item.name} • VIP ${_tierNames[level - 1]} • $_days Days';
              final err = state.buyVipItem(label, price);
              if (err == null && item.name == 'VIP Frame') {
                state.equipFrame('VIP Frame', item.asset);
              }
              showToast(context, err ?? 'Purchase: $label');
            })),
          ]),
        ]),
      ),
    );
  }

  /// Tap a VIP entry/frame/effect to preview it big (v1.9.0).
  void _preview(BuildContext context, _VipItem item) {
    showDialog(context: context, builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFF6D8), Color(0xFFF6D58A)]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.goldDark, width: 2),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AssetIcon(asset: item.asset, size: 170, fallback: item.icon),
              const SizedBox(height: 12),
              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              const SizedBox(height: 4),
              const Text('Premium VIP entry / frame / effect',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              const SizedBox(height: 14),
              GoldButton(label: 'Close', compact: true, onPressed: () => Navigator.pop(ctx)),
            ]),
          ),
        ));
  }

  void _sendDialog(BuildContext context, AppState state, _VipItem item, int level, int price) {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Send VIP'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('${item.name} • VIP ${_tierNames[level - 1]} • $_days Days — ${fmtMoney(price)} coins'),
        const SizedBox(height: 10),
        TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'User ID', border: OutlineInputBorder())),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final id = ctrl.text.trim();
          Navigator.pop(ctx);
          if (id.isEmpty) {
            showToast(context, 'Please enter a User ID before sending VIP.');
            return;
          }
          final err = state.buyVipItem('Sent: ${item.name} • VIP ${_tierNames[level - 1]} • $_days Days → User $id', price);
          showToast(context, err ?? 'VIP transfer prepared for User ID $id');
        }, child: const Text('Send VIP')),
      ],
    ));
  }
}
