import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// VIP Items: tabs My Pocket / VIP One–Five, six items per tier with
/// the demo's exact prices, duration options 3/7/15/30 days (price
/// does not change with duration, as in the demo), Send + Purchase.
/// v2.0.0 (client) — golden 3D VIP icons with text labels
/// (Entry / Frame / Effect / Sound / Chat Card / Room Card), thick
/// golden border cards, golden tab chips, full logo uncropped.
class VipScreen extends StatefulWidget {
  const VipScreen({super.key});
  @override
  State<VipScreen> createState() => _VipScreenState();
}

class _VipItem {
  final String name;
  final IconData icon;
  final String asset; // v2.0.0 golden VIP art
  final List<int> prices; // VIP One..Five
  const _VipItem(this.name, this.icon, this.asset, this.prices);
}

// v2.0.0 — golden VIP entry/frame/effect/sound/chat/room icons.
const _items = <_VipItem>[
  _VipItem('VIP Entry', Icons.castle, 'assets/generated/vip_entry.webp', [500, 800, 1200, 1800, 2500]),
  _VipItem('VIP Frame', Icons.image, 'assets/generated/vip_frame.webp', [700, 1000, 1500, 2200, 3000]),
  _VipItem('VIP Effect', Icons.auto_awesome, 'assets/generated/vip_effect.webp', [800, 1100, 1600, 2400, 3200]),
  _VipItem('VIP Sound', Icons.mic, 'assets/generated/vip_sound.webp', [600, 900, 1300, 2000, 2800]),
  _VipItem('VIP Chat Card', Icons.chat_bubble, 'assets/generated/vip_chat.webp', [400, 700, 1000, 1500, 2200]),
  _VipItem('VIP Room Card', Icons.meeting_room, 'assets/generated/vip_room.webp', [900, 1200, 1800, 2600, 3500]),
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
        // Full Apni Duniya combined logo, uncropped (BoxFit.contain)
        // inside a thick golden border (v2.0.0 client).
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: AppColors.goldCardBorder(width: 2.5),
              boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Image.asset(
              'assets/generated/apni_duniya_logo.webp',
              width: double.infinity,
              height: 200,
              fit: BoxFit.contain,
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
        // pill is ever half-cut off at the right edge. Golden chips:
        // selected = gold gradient + black text (v2.0.0).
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
          gradient: selected ? AppColors.goldPillGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.goldDeep : AppColors.goldBorder, width: selected ? 1.6 : 1.4),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 3))]
              : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: selected ? Colors.black : AppColors.goldDeep),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Colors.black)),
        ]),
      ),
    );
  }

  Widget _pocket(AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('My Pocket', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)),
      const SizedBox(height: 6),
      const Text('Your VIP items are shown in My Pocket.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
      const SizedBox(height: 12),
      if (state.myPocket.isEmpty)
        const GoldCard(child: Padding(padding: EdgeInsets.all(10), child: Center(child: Text('No VIP items yet — purchase from a VIP tab.', style: TextStyle(color: AppColors.textMuted)))))
      else
        ...state.myPocket.map((p) => GoldCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                const AssetIcon(asset: 'assets/generated/icon_crown_gold2.webp', size: 40, fallback: Icons.workspace_premium),
                const SizedBox(width: 10),
                Expanded(child: Text(p, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Colors.black))),
              ]),
            )),
    ]);
  }

  Widget _tierList(BuildContext context, AppState state, int level) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      GoldCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const AssetIcon(asset: 'assets/generated/icon_crown_gold2.webp', size: 32, fallback: Icons.workspace_premium),
          const SizedBox(width: 9),
          Flexible(
            child: Text('Choose Your VIP Item — VIP ${_tierNames[level - 1]}',
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 15),
                textAlign: TextAlign.center),
          ),
          const SizedBox(width: 9),
          const AssetIcon(asset: 'assets/generated/icon_crown_gold2.webp', size: 32, fallback: Icons.workspace_premium),
        ]),
      ),
      const SizedBox(height: 12),
      ..._items.map((item) => _itemCard(context, state, item, level)),
    ]);
  }

  Widget _itemCard(BuildContext context, AppState state, _VipItem item, int level) {
    final price = item.prices[level - 1];
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Golden VIP icon with its text label under it; tap =
          // big preview (preserved).
          InkWell(
            onTap: () => _preview(context, item),
            child: SizedBox(
              width: 84,
              child: Column(children: [
                AssetIcon(asset: item.asset, size: 64, fallback: item.icon),
                const SizedBox(height: 4),
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: Colors.black),
                    textAlign: TextAlign.center),
              ]),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 26, fallback: Icons.monetization_on),
                Text(' ${fmtMoney(price)}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldDeep, fontSize: 16)),
              ]),
              const SizedBox(height: 10),
              // Duration chips — golden (selected gold gradient,
              // black text); same 3/7/15/30 day selection logic.
              Wrap(spacing: 6, runSpacing: 6, children: [3, 7, 15, 30].map((d) {
                final selected = _days == d;
                return InkWell(
                  onTap: () => setState(() => _days = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.goldPillGradient : null,
                      color: selected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: selected ? AppColors.goldDeep : AppColors.goldBorder, width: 1.4),
                    ),
                    child: Text('$d Days',
                        style: TextStyle(color: Colors.black, fontWeight: selected ? FontWeight.w900 : FontWeight.w600, fontSize: 12)),
                  ),
                );
              }).toList()),
            ]),
          ),
        ]),
        const SizedBox(height: 11),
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
    );
  }

  /// Tap a VIP entry/frame/effect to preview it big.
  void _preview(BuildContext context, _VipItem item) {
    showDialog(context: context, builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFF6D8), Color(0xFFF6D58A)]),
              borderRadius: BorderRadius.circular(24),
              border: AppColors.goldCardBorder(width: 2.5),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AssetIcon(asset: item.asset, size: 170, fallback: item.icon),
              const SizedBox(height: 12),
              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black)),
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
