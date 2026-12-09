import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../data/seed.dart';
import 'exchange_screen.dart';
import 'vip_screen.dart';
import 'wallet_screen.dart';

/// Recharge Center (demo §6.2): hub with Exchange + Recharge.
/// Recharge page: payment methods, the OFFICIAL coin packages
/// (client Coin Sheet — 100 coins per PKR), Reseller and VIP Gift.
/// In production the selected payment method opens its real checkout;
/// the coin credit + ledger entry are real in-app.
class RechargeCenterScreen extends StatefulWidget {
  const RechargeCenterScreen({super.key});
  @override
  State<RechargeCenterScreen> createState() => _RechargeCenterScreenState();
}

class _RechargeCenterScreenState extends State<RechargeCenterScreen> {
  bool _showRecharge = false;
  String _method = 'easypaisa';

  static const _methods = <(String, String, IconData)>[
    ('easypaisa', 'easypaisa', Icons.phone_android),
    ('JazzCash', 'JazzCash', Icons.phone_android),
    ('Credit Card', 'Credit Card', Icons.credit_card),
    ('Debit Card', 'VISA Debit', Icons.credit_card),
    ('Mastercard', 'Mastercard', Icons.credit_card),
    ('PayPal', 'PayPal', Icons.payment),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: _showRecharge ? 'Recharge & Reseller' : 'Recharge Center',
      body: _showRecharge ? _rechargePage(context, state) : _hub(context, state),
    );
  }

  /// Client's own Coin Packages & Coin Sheet poster — tap to view larger.
  Widget _coinSheetBanner(BuildContext context) {
    return InkWell(
      onTap: () => showDialog(context: context, builder: (ctx) => Dialog(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset('assets/images/coin_sheet.png', fit: BoxFit.contain),
        ),
      )),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset('assets/images/coin_sheet.png', width: double.infinity, fit: BoxFit.contain),
      ),
    );
  }

  Widget _hub(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Coin Sheet poster is the banner at the very top of the hub.
      _coinSheetBanner(context),
      const SizedBox(height: 12),
      // First-recharge banner (Hoby moon-and-gifts video, looped) on a
      // Hoby violet gradient (v1.6.0 fix) — never a black void if the
      // video is slow to load or its frames are dark.
      ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 120,
          decoration: const BoxDecoration(gradient: AppColors.violetGradient),
          child: const Row(children: [
            Expanded(child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('First Recharge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                SizedBox(height: 2),
                Text('Moon, gifts and bonus stars await', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            )),
            Padding(
              padding: EdgeInsets.only(right: 10),
              child: SizedBox(height: 104, child: AlphaVideo(asset: AnimCatalog.videoFirstRechargeBg, loop: true)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
        // First-recharge banner effect (Hoby SVGA, staged).
        child: const Stack(children: [
          Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaFirstRechargeBannerEn, size: 60, fallbackIcon: null)),
          Column(children: [
            Text('Apni Duniya', style: TextStyle(color: AppColors.deepPurple, fontSize: 21, fontWeight: FontWeight.w900)),
            SizedBox(height: 4),
            Text('RECHARGE • RESELLER • VIP GIFT', style: TextStyle(color: AppColors.goldDark, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      // First-recharge hanging-stars strip (Hoby bg_top_01 video,
      // looped) on a Hoby red-pink gradient (v1.6.0 fix) — never a
      // black void if the video is slow to load or its frames are dark.
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 90,
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: const Row(children: [
            Expanded(child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Bonus Stars', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                SizedBox(height: 2),
                Text('Extra rewards on every recharge', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
              ]),
            )),
            Padding(
              padding: EdgeInsets.only(right: 10),
              child: SizedBox(height: 80, child: AlphaVideo(asset: AnimCatalog.videoFirstRechargeTop01, loop: true)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      _hubButton(context, Icons.swap_horiz, AppColors.skyBlue, 'Exchange', 'Convert your coins', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExchangeScreen()))),
      const SizedBox(height: 10),
      _hubButton(context, Icons.monetization_on, AppColors.goldDark, 'Recharge', 'Add coins to your account', () => setState(() => _showRecharge = true)),
      const SizedBox(height: 12),
      Card(child: ListTile(
        leading: const Icon(Icons.account_balance_wallet, color: AppColors.purple),
        title: const Text('My Wallet', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${fmtMoney(state.coins)} Coins · ${fmtMoney(state.diamonds)} Points — withdraw & history'),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
      )),
    ]);
  }

  Widget _hubButton(BuildContext context, IconData icon, Color color, String title, String sub, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
        child: Row(children: [
          GlossyIcon(icon: icon, size: 48, gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.65)])),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ]),
      ),
    );
  }

  Widget _rechargePage(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Balance panel
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
        child: Row(children: [
          const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 28),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('My Coins', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            Text('${fmtMoney(state.coins)} Coins', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: AppColors.goldDark)),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      // Coin Sheet poster on the detail screen too — tap to view larger.
      _coinSheetBanner(context),
      const SizedBox(height: 16),
      const Center(child: Text('Select Payment Method', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.pink))),
      const SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 9,
        crossAxisSpacing: 9,
        childAspectRatio: 1.25,
        children: _methods.map((m) {
          final selected = _method == m.$1;
          return InkWell(
            onTap: () => setState(() => _method = m.$1),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: selected ? AppColors.goldDark : AppColors.purple.withValues(alpha: 0.15), width: selected ? 2 : 1),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(m.$3, color: selected ? AppColors.goldDark : AppColors.purple, size: 26),
                const SizedBox(height: 5),
                Text(m.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ]),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 16),
      const Center(child: Text('Choose Recharge Pack', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.purple))),
      const SizedBox(height: 4),
      const Center(child: Text('Official Coin Sheet rates — 100 coins per PKR', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.55),
        itemCount: Seed.rechargePackages.length,
        itemBuilder: (_, i) {
          final p = Seed.rechargePackages[i];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 19),
                const SizedBox(width: 5),
                Text(fmtMoney(p['coins']!), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ]),
              const SizedBox(height: 2),
              Text('Rs ${fmtMoney(p['rs']!)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: GoldButton(label: 'Recharge', compact: true, onPressed: () => _confirmPack(context, state, p['coins']!, p['rs']!)),
              ),
            ]),
          );
        },
      ),
      const SizedBox(height: 8),
      const Text('Select a payment method and package. Actual payment opens the selected method\'s secure checkout when payment accounts are connected.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      const SizedBox(height: 16),
      const Center(child: Text('Reseller', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.purple))),
      const SizedBox(height: 10),
      Card(child: ListTile(
        leading: const Icon(Icons.shield, color: AppColors.goldDark),
        title: const Text('Official Reseller', style: TextStyle(fontWeight: FontWeight.w700)),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: () => _info(context, 'Official Reseller', 'Official reseller details and verification appear here.'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.monetization_on, color: AppColors.goldDark),
        title: const Text('Mahwish Coin Seller', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: const Text('03007715069 — Official coin seller'),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: () => _info(context, 'Mahwish Coin Seller', 'Seller profile, contact details and coin availability. Phone: 03007715069.'),
      )),
      const SizedBox(height: 16),
      const Center(child: Text('VIP Gift', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.purple))),
      const SizedBox(height: 10),
      Card(child: ListTile(
        leading: const Icon(Icons.card_giftcard, color: AppColors.pink),
        title: const Text('VIP gifts and membership options', style: TextStyle(fontWeight: FontWeight.w700)),
        trailing: GoldButton(label: 'Explore VIP Gifts', compact: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VipScreen()))),
      )),
      const SizedBox(height: 12),
      const Center(child: Text('Apni Duniya • Recharge Center', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
    ]);
  }

  void _confirmPack(BuildContext context, AppState state, int coins, int rs) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm Recharge'),
      content: Text('${fmtMoney(coins)} Coins selected.\nPayment method: $_method\nAmount: Rs ${fmtMoney(rs)}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          Navigator.pop(ctx);
          state.recharge(coins, rs);
          showToast(context, '${fmtMoney(coins)} coins added to your wallet');
        }, child: const Text('Confirm')),
      ],
    ));
  }

  void _info(BuildContext context, String title, String body) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ));
  }
}
