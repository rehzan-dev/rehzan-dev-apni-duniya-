import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import '../data/seed.dart';
import 'exchange_screen.dart';
import 'vip_screen.dart';
import 'wallet_screen.dart';

/// Recharge Center matched to 12-recharge-coins.webp: Coin Packages header,
/// "1 USD = 280 PKR" gold ribbon, AD crest, stacked lilac-to-white gold-rimmed
/// coin package rows with Buy button & POPULAR badge, plus Payment Methods, Reseller & VIP Gift.
class RechargeCenterScreen extends StatefulWidget {
  const RechargeCenterScreen({super.key});
  @override
  State<RechargeCenterScreen> createState() => _RechargeCenterScreenState();
}

class _RechargeCenterScreenState extends State<RechargeCenterScreen> {
  bool _showRecharge = true;
  String _method = 'easypaisa';

  static const _methods = <(String, String, IconData)>[
    ('easypaisa', 'easypaisa', Icons.phone_android_rounded),
    ('JazzCash', 'JazzCash', Icons.phone_android_rounded),
    ('Credit Card', 'Credit Card', Icons.credit_card_rounded),
    ('Debit Card', 'VISA Debit', Icons.credit_card_rounded),
    ('Mastercard', 'Mastercard', Icons.credit_card_rounded),
    ('PayPal', 'PayPal', Icons.payment_rounded),
  ];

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
                customTitle: 'Coin Packages',
                subtitle: 'My Coins: ${fmtMoney(state.coins)}',
                trailing: InkWell(
                  onTap: () => setState(() => _showRecharge = !_showRecharge),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(_showRecharge ? 'Hub' : 'Packs', style: const TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 12)),
                  ),
                ),
              ),
              Expanded(child: _showRecharge ? _rechargePage(context, state) : _hub(context, state)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hub(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      RoyalCard(
        gradient: AppColors.purpleGradient,
        padding: const EdgeInsets.all(18),
        child: const Column(children: [
          AdCrownLogo(size: 58),
          SizedBox(height: 8),
          Text('Apni Duniya', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          Text('RECHARGE • RESELLER • VIP GIFT', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
        ]),
      ),
      const SizedBox(height: 14),
      _hubButton(context, Icons.swap_horiz_rounded, AppColors.blueGradient, 'Exchange & Redeem', 'Convert points or withdraw earnings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExchangeScreen()))),
      const SizedBox(height: 10),
      _hubButton(context, Icons.monetization_on_rounded, AppColors.goldGradient, 'Coin Packages', 'Instant credited to your wallet', () => setState(() => _showRecharge = true)),
      const SizedBox(height: 10),
      _hubButton(context, Icons.account_balance_wallet_rounded, AppColors.pinkGradient, 'My Wallet', '${fmtMoney(state.coins)} Coins · ${fmtMoney(state.diamonds)} Points', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()))),
    ]);
  }

  Widget _hubButton(BuildContext context, IconData icon, Gradient gradient, String title, String sub, VoidCallback onTap) {
    return RoyalCard(
      onTap: onTap,
      child: Row(children: [
        GlossyIcon(icon: icon, size: 46, gradient: gradient),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5)),
          Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
      ]),
    );
  }

  Widget _rechargePage(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 20), children: [
      const Center(child: RoyalRibbon(text: '1 USD = 280 PKR', leadingIcon: Icons.monetization_on_rounded, trailingIcon: Icons.monetization_on_rounded)),
      const SizedBox(height: 14),
      // Stacked bright lavender/white gold-rimmed package rows matching 12-recharge-coins.webp
      ...Seed.rechargePackages.asMap().entries.map((entry) {
        final idx = entry.key;
        final p = entry.value;
        final popular = idx == 3 || (Seed.rechargePackages.length < 4 && idx == 1);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFDF6FF), Color(0xFFEBD6FF)]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: popular ? AppColors.goldBright : AppColors.gold, width: popular ? 2.4 : 1.7),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.32), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Row(children: [
                const GlossyIcon(icon: Icons.monetization_on_rounded, size: 42, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${fmtMoney(p['rs']!)} PKR = ${fmtMoney(p['coins']!)} coins', style: const TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 13.5)),
                    const SizedBox(height: 2),
                    Text(popular ? 'Best value • Most chosen' : 'Instant credited to your wallet', style: const TextStyle(color: Color(0xFF6B3C8A), fontSize: 11, fontWeight: FontWeight.w600)),
                  ]),
                ),
                const SizedBox(width: 6),
                GoldButton(label: 'Buy', compact: true, onPressed: () => _confirmPack(context, state, p['coins']!, p['rs']!)),
              ]),
            ),
            if (popular)
              Positioned(
                top: -9,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: const Text('POPULAR', style: TextStyle(color: AppColors.textOnGold, fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                ),
              ),
          ],
        );
      }),
      const SizedBox(height: 10),
      const RoyalSectionHeader(title: 'Payment Method', icon: Icons.payment_rounded),
      const SizedBox(height: 8),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.35,
        children: _methods.map((m) {
          final selected = _method == m.$1;
          return InkWell(
            onTap: () => setState(() => _method = m.$1),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              decoration: BoxDecoration(
                gradient: selected ? AppColors.pinkGradient : AppColors.cardGlassGradient,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: selected ? AppColors.goldLight : AppColors.gold.withOpacity(0.55), width: selected ? 2 : 1.2),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(m.$3, color: selected ? AppColors.goldLight : AppColors.goldBright, size: 22),
                const SizedBox(height: 4),
                Text(m.$2, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5)),
              ]),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 16),
      const RoyalSectionHeader(title: 'Official Reseller & VIP', icon: Icons.verified_user_rounded),
      const SizedBox(height: 8),
      RoyalCard(
        margin: const EdgeInsets.only(bottom: 8),
        onTap: () => _info(context, 'Mahwish Coin Seller', 'Seller profile, contact details and coin availability. Phone: 03007715069.'),
        child: const Row(children: [
          GlossyIcon(icon: Icons.monetization_on_rounded, size: 40, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Mahwish Coin Seller', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            Text('03007715069 — Official coin seller', style: TextStyle(color: AppColors.goldLight, fontSize: 12)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
        ]),
      ),
      RoyalCard(
        margin: const EdgeInsets.only(bottom: 14),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VipScreen())),
        child: const Row(children: [
          GlossyIcon(icon: Icons.workspace_premium_rounded, size: 40, gradient: AppColors.pinkGradient),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('VIP Gifts & Membership', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            Text('Unlock exclusive badges & entry effects', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
        ]),
      ),
      // Secure • Fast • Trusted footer matching 12-recharge-coins.webp
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFDF6FF), Color(0xFFEBD6FF)]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold, width: 1.6),
        ),
        child: const Row(children: [
          Icon(Icons.diamond_rounded, color: AppColors.royalBlue, size: 26),
          SizedBox(width: 10),
          Expanded(
            child: Column(children: [
              Text('Secure • Fast • Trusted', style: TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 13.5)),
              Text('All purchases are safe & secure. Thank you for being with Apni Duniya', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF5D337A), fontSize: 10.5)),
            ]),
          ),
          SizedBox(width: 10),
          Icon(Icons.diamond_rounded, color: AppColors.royalBlue, size: 26),
        ]),
      ),
    ]);
  }

  void _confirmPack(BuildContext context, AppState state, int coins, int rs) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Recharge'),
        content: Text('${fmtMoney(coins)} Coins selected.\nPayment method: $_method\nAmount: Rs ${fmtMoney(rs)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.recharge(coins, rs);
              showToast(context, '${fmtMoney(coins)} coins added to your wallet');
            },
            child: const Text('Confirm', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _info(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: AppColors.goldLight)))],
      ),
    );
  }
}
