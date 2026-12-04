import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'recharge_center_screen.dart';

/// VIP Screen matched to 16-vip.webp: AD + VIP crest header, "VIP SCREEN" banner
/// with Your Coins + Top Up button, VIP 1-5 & My Pocket tabs, ornate gold-framed
/// VIP item cards with 3/7/15/30 day chips + Send/Purchase, and VIP Privileges card.
class VipScreen extends StatefulWidget {
  const VipScreen({super.key});
  @override
  State<VipScreen> createState() => _VipScreenState();
}

class _VipItem {
  final String name;
  final IconData icon;
  final List<int> prices;
  const _VipItem(this.name, this.icon, this.prices);
}

const _items = <_VipItem>[
  _VipItem('VIP Entry', Icons.castle_rounded, [500, 800, 1200, 1800, 2500]),
  _VipItem('VIP Frame', Icons.image_rounded, [700, 1000, 1500, 2200, 3000]),
  _VipItem('VIP Effect', Icons.auto_awesome_rounded, [800, 1100, 1600, 2400, 3200]),
  _VipItem('VIP Sound', Icons.mic_rounded, [600, 900, 1300, 2000, 2800]),
  _VipItem('VIP Chat Card', Icons.chat_bubble_rounded, [400, 700, 1000, 1500, 2200]),
  _VipItem('VIP Room Card', Icons.meeting_room_rounded, [900, 1200, 1800, 2600, 3500]),
];

const _tierNames = ['One', 'Two', 'Three', 'Four', 'Five'];

class _VipScreenState extends State<VipScreen> {
  int _tab = 1; // 0 = My Pocket, 1..5 = VIP tier
  int _days = 3;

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
                subtitle: 'Voice-Chat • Earn • Connect',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.workspace_premium, color: AppColors.textOnGold, size: 15),
                    SizedBox(width: 3),
                    Text('VIP', style: TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 12)),
                  ]),
                ),
              ),
              // VIP SCREEN hero banner matching 16-vip.webp
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: RoyalCard(
                  gradient: AppColors.cardMagentaGradient,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Column(children: [
                    const Text('VIP SCREEN', style: TextStyle(color: AppColors.goldLight, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const Text('Unlock Exclusive Privileges & Rewards', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      RoyalCurrencyPill(
                        icon: Icons.monetization_on_rounded,
                        iconColor: AppColors.goldBright,
                        text: 'Your Coins: ${fmtMoney(state.coins)}',
                      ),
                      const SizedBox(width: 8),
                      GoldButton(
                        label: 'Top Up',
                        compact: true,
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen())),
                      ),
                    ]),
                  ]),
                ),
              ),
              // Horizontal VIP Tier & My Pocket selector
              SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  children: [
                    _tabChip(0, Icons.account_balance_wallet_rounded, 'My Pocket'),
                    ...[1, 2, 3, 4, 5].map((l) => _tabChip(l, Icons.workspace_premium_rounded, 'VIP $l')),
                  ],
                ),
              ),
              Expanded(child: _tab == 0 ? _pocket(state) : _tierList(context, state, _tab)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabChip(int index, IconData icon, String label) {
    final selected = _tab == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.goldGradient : AppColors.cardGlassGradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? Colors.white : AppColors.gold.withOpacity(0.75), width: 1.4),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: selected ? AppColors.textOnGold : AppColors.goldBright),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: selected ? AppColors.textOnGold : Colors.white)),
          ]),
        ),
      ),
    );
  }

  Widget _pocket(AppState state) {
    return ListView(padding: const EdgeInsets.all(14), children: [
      const RoyalSectionHeader(title: 'My Pocket', icon: Icons.account_balance_wallet_rounded),
      const SizedBox(height: 6),
      const Text('Your purchased VIP items appear here.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      const SizedBox(height: 12),
      if (state.myPocket.isEmpty)
        const RoyalCard(child: Center(child: Padding(padding: EdgeInsets.all(16), child: Text('No VIP items yet — purchase from any VIP tab.', style: TextStyle(color: AppColors.textMuted)))))
      else
        ...state.myPocket.map((p) => RoyalCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                const GlossyIcon(icon: Icons.workspace_premium_rounded, size: 38, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                const SizedBox(width: 12),
                Expanded(child: Text(p, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5))),
              ]),
            )),
    ]);
  }

  Widget _tierList(BuildContext context, AppState state, int level) {
    return ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 18), children: [
      // Duration selector
      RoyalCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            const Text('Duration:', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 12.5)),
            const SizedBox(width: 8),
            ...[3, 7, 15, 30].map((d) {
              final sel = _days == d;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () => setState(() => _days = d),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.pinkGradient : null,
                        color: sel ? null : Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? AppColors.goldLight : Colors.white24),
                      ),
                      alignment: Alignment.center,
                      child: Text('${d}d', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5)),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      const SizedBox(height: 10),
      // 2-column VIP Item Grid matching 16-vip.webp's 2x3 gold-crowned cards
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.88,
        ),
        itemCount: _items.length,
        itemBuilder: (_, i) => _itemCard(context, state, _items[i], level),
      ),
      const SizedBox(height: 14),
      // VIP Privileges Card matching 16-vip.webp
      RoyalCard(
        gradient: AppColors.cardGlassGradient,
        child: Column(children: const [
          Text('VIP Privileges', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 15.5)),
          SizedBox(height: 10),
          _PrivRow(icon: Icons.verified_rounded, title: 'Special Badge', sub: 'Exclusive VIP badge shown in rooms'),
          SizedBox(height: 8),
          _PrivRow(icon: Icons.mic_rounded, title: 'Priority Mic', sub: 'Skip the queue & speak first on stage'),
          SizedBox(height: 8),
          _PrivRow(icon: Icons.auto_awesome_rounded, title: 'VIP Entry Effect', sub: 'Animated entrance effect when you join'),
        ]),
      ),
    ]);
  }

  Widget _itemCard(BuildContext context, AppState state, _VipItem item, int level) {
    final price = item.prices[level - 1];
    return RoyalCard(
      gradient: level.isEven ? AppColors.cardMagentaGradient : AppColors.cardBlueGradient,
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
            child: Text('VIP $level', style: const TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 10.5)),
          ),
          GlossyIcon(icon: item.icon, size: 46, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
          Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 14),
            const SizedBox(width: 3),
            Text('${fmtMoney(price)} coins', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 11.5)),
          ]),
          Row(children: [
            Expanded(
              child: InkWell(
                onTap: () => _sendDialog(context, state, item, level, price),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldLight)),
                  alignment: Alignment.center,
                  child: const Text('Send', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 11)),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: InkWell(
                onTap: () {
                  final label = '${item.name} • VIP ${_tierNames[level - 1]} • $_days Days';
                  final err = state.buyVipItem(label, price);
                  showToast(context, err ?? 'Purchased: $label');
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
                  alignment: Alignment.center,
                  child: const Text('Buy', style: TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 11)),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  void _sendDialog(BuildContext context, AppState state, _VipItem item, int level, int price) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send VIP'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${item.name} • VIP ${_tierNames[level - 1]} • $_days Days — ${fmtMoney(price)} coins'),
          const SizedBox(height: 10),
          TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Enter User ID')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () {
              final id = ctrl.text.trim();
              Navigator.pop(ctx);
              if (id.isEmpty) {
                showToast(context, 'Please enter a User ID before sending VIP.');
                return;
              }
              final err = state.buyVipItem('Sent: ${item.name} • VIP ${_tierNames[level - 1]} • $_days Days → User $id', price);
              showToast(context, err ?? 'VIP transfer prepared for User ID $id');
            },
            child: const Text('Send VIP', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _PrivRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  const _PrivRow({required this.icon, required this.title, required this.sub});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      GlossyIcon(icon: icon, size: 34, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
        Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ])),
    ]);
  }
}
