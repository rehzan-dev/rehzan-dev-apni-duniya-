import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/seed.dart';
import 'exchange_screen.dart';
import 'vip_screen.dart';
import 'wallet_screen.dart';

/// Recharge Center (v2.1.0, client points 19/21/23): hub with
/// Exchange + Recharge, and the Recharge & Reseller page.
/// - The client's NEW MEHWISH coin sheet (20 packages) is shown with
///   a golden border, exactly as sent (point 21).
/// - Golden icons + golden borders on every table/card (point 23).
/// - Tapping any package opens PaymentMethodSheet with easypaisa /
///   JazzCash / Credit Card / VISA Debit / Mastercard / PayPal
///   (points 19/23). Coins are NEVER added without a completed
///   payment; unconnected methods record a pending attempt only.
class RechargeCenterScreen extends StatefulWidget {
  /// The Popular carousel's Coin Seller banner opens the
  /// Recharge & Reseller page directly.
  final bool openRechargePage;
  const RechargeCenterScreen({super.key, this.openRechargePage = false});
  @override
  State<RechargeCenterScreen> createState() => _RechargeCenterScreenState();
}

class _RechargeCenterScreenState extends State<RechargeCenterScreen> {
  late bool _showRecharge = widget.openRechargePage;
  PaymentMethod _method = PaymentMethod.easypaisa;

  // Client image order (point 23).
  static const _methods = <PaymentMethod>[
    PaymentMethod.easypaisa,
    PaymentMethod.jazzCash,
    PaymentMethod.raast,
    PaymentMethod.creditCard,
    PaymentMethod.visaDebit,
    PaymentMethod.mastercard,
    PaymentMethod.paypal,
  ];

  // Coin sheet packages (2026-12-21): all 20, Rs 1,000..20,000
  // including Rs 19,000 = 19,00,000 coins.
  static final _packages = Seed.rechargePackages;

  static IconData _methodIcon(PaymentMethod m) => switch (m) {
        PaymentMethod.googlePlay => Icons.play_circle_fill,
        PaymentMethod.jazzCash => Icons.phone_android,
        PaymentMethod.easypaisa => Icons.account_balance_wallet,
        PaymentMethod.raast => Icons.account_balance,
        PaymentMethod.creditCard => Icons.credit_card,
        PaymentMethod.visaDebit => Icons.credit_card,
        PaymentMethod.mastercard => Icons.credit_card,
        PaymentMethod.paypal => Icons.paypal,
      };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // Back from Recharge & Reseller returns to the Recharge Center
    // hub first (not straight out to Me); back on the hub pops.
    return PopScope(
      canPop: !_showRecharge,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showRecharge) {
          setState(() => _showRecharge = false);
        }
      },
      child: GradientScaffold(
        title: _showRecharge ? 'Recharge & Reseller' : 'Recharge Center',
        onBack: _showRecharge
            ? () => setState(() => _showRecharge = false)
            : null,
        body: _showRecharge ? _rechargePage(context, state) : _hub(context, state),
      ),
    );
  }

  /// Client's new MEHWISH Coin Packages & Coin Sheet, golden border,
  /// exactly as sent — tap to view larger.
  Widget _coinSheetBanner(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => showDialog(
          context: context,
          builder: (ctx) => Dialog(
                backgroundColor: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: AppColors.goldCardBorder(width: 3),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                        'assets/generated/coin_sheet_new.webp',
                        fit: BoxFit.contain),
                  ),
                ),
              )),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: AppColors.goldCardBorder(width: 3),
          boxShadow: [
            BoxShadow(
                color: AppColors.goldBorder.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.asset('assets/generated/coin_sheet_new.webp',
              width: double.infinity, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget _hub(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _coinSheetBanner(context),
      const SizedBox(height: 12),
      _hubButton(
          context,
          'assets/generated/icon_diamond.webp',
          Icons.swap_horiz,
          'Exchange',
          'Convert your coins',
          () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ExchangeScreen()))),
      const SizedBox(height: 10),
      _hubButton(
          context,
          'assets/generated/icon_coins.webp',
          Icons.monetization_on,
          'Recharge',
          'Add coins to your account',
          () => setState(() => _showRecharge = true)),
      const SizedBox(height: 12),
      _hubButton(
          context,
          'assets/generated/icon_wallet.webp',
          Icons.account_balance_wallet,
          'My Wallet',
          '${fmtMoney(state.coins)} Coins · ${fmtMoney(state.diamonds)} Diamonds — history',
          () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const WalletScreen()))),
    ]);
  }

  Widget _hubButton(BuildContext context, String asset, IconData icon,
      String title, String sub, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: AppColors.goldCardBorder(),
          boxShadow: [
            BoxShadow(
                color: AppColors.goldBorder.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(children: [
          // Golden icon medallion with the glossy currency artwork.
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldGradient,
              border: Border.all(color: AppColors.goldDeep, width: 1.6),
              boxShadow: [
                BoxShadow(
                    color: AppColors.goldBorder.withValues(alpha: 0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Center(
                child: AssetIcon(asset: asset, size: 38, fallback: icon)),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                Text(sub,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12.5)),
              ])),
          const Icon(Icons.chevron_right, color: AppColors.goldDark),
        ]),
      ),
    );
  }

  Widget _rechargePage(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      GoldCard(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          const AssetIcon(
              asset: 'assets/generated/icon_coins.webp',
              size: 44,
              fallback: Icons.monetization_on),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('My Coins',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            Text('${fmtMoney(state.coins)} Coins',
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    color: AppColors.goldDark)),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      _coinSheetBanner(context),
      const SizedBox(height: 16),
      const Center(
          child: Text('Select Payment Method',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.pink))),
      const SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 9,
        crossAxisSpacing: 9,
        childAspectRatio: 1.15,
        children: _methods.map((m) {
          final selected = _method == m;
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _method = m),
            child: Container(
              decoration: BoxDecoration(
                color: selected ? AppColors.creamBg : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: selected
                        ? AppColors.goldDeep
                        : AppColors.goldBorder,
                    width: selected ? 2.4 : 1.6),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.goldBorder.withValues(alpha: 0.18),
                      blurRadius: 5,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                GlossyIcon(
                    icon: _methodIcon(m),
                    size: 38,
                    gradient: AppColors.goldGradient,
                    color: AppColors.goldText),
                const SizedBox(height: 5),
                Text(m.label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 12)),
              ]),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 16),
      const Center(
          child: Text('Choose Recharge Pack',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.purple))),
      const SizedBox(height: 4),
      const Center(
          child: Text(
              'Official Coin Sheet rates — 100 coins per PKR · tap a pack to choose payment',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.45),
        itemCount: _packages.length,
        itemBuilder: (_, i) {
          final p = _packages[i];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            // Points 19/23: payment-method choice on every pack tap.
            onTap: () => PaymentMethodSheet.show(context,
                coins: p['coins']!, pricePkr: p['rs']!, methods: _methods),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: AppColors.goldCardBorder(),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.goldBorder.withValues(alpha: 0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 3))
                ],
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const AssetIcon(
                          asset: 'assets/generated/icon_coins.webp',
                          size: 28,
                          fallback: Icons.monetization_on),
                      const SizedBox(width: 5),
                      Text(fmtMoney(p['coins']!),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                    ]),
                    const SizedBox(height: 2),
                    Text('Rs ${fmtMoney(p['rs']!)}',
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: GoldButton(
                          label: 'Recharge',
                          compact: true,
                          onPressed: () => PaymentMethodSheet.show(context,
                              coins: p['coins']!,
                              pricePkr: p['rs']!,
                              methods: _methods)),
                    ),
                  ]),
            ),
          );
        },
      ),
      const SizedBox(height: 8),
      const Text(
          'Coins are credited only after a completed payment. While a '
          'payment account is not connected, the recharge stays pending '
          'and no coins are added.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      const SizedBox(height: 16),
      const Center(
          child: Text('Reseller',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.purple))),
      const SizedBox(height: 10),
      GoldCard(
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.only(bottom: 8),
        onTap: () => _info(context, 'Official Reseller',
            'Official reseller details and verification appear here.'),
        child: const ListTile(
          leading: GlossyIcon(
              icon: Icons.shield,
              size: 42,
              gradient: AppColors.goldGradient,
              color: AppColors.goldText),
          title: Text('Official Reseller',
              style: TextStyle(fontWeight: FontWeight.w700)),
          trailing:
              Icon(Icons.chevron_right, size: 19, color: AppColors.goldDark),
        ),
      ),
      GoldCard(
        padding: EdgeInsets.zero,
        onTap: () => _info(context, 'Mehwish Coin Seller',
            'Seller profile, contact details and coin availability. Phone: 03007715069.'),
        child: const ListTile(
          leading: AssetIcon(
              asset: 'assets/generated/icon_coins.webp',
              size: 42,
              fallback: Icons.monetization_on),
          title: Text('Mehwish Coin Seller',
              style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('03007715069 — Official coin seller'),
          trailing:
              Icon(Icons.chevron_right, size: 19, color: AppColors.goldDark),
        ),
      ),
      const SizedBox(height: 16),
      const Center(
          child: Text('VIP Gift',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.purple))),
      const SizedBox(height: 10),
      GoldCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const GlossyIcon(
              icon: Icons.card_giftcard,
              size: 42,
              gradient: AppColors.goldGradient,
              color: AppColors.goldText),
          title: const Text('VIP gifts and membership options',
              style: TextStyle(fontWeight: FontWeight.w700)),
          trailing: GoldButton(
              label: 'Explore VIP Gifts',
              compact: true,
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const VipScreen()))),
        ),
      ),
      const SizedBox(height: 12),
      const Center(
          child: Text('Apni Duniya • Recharge Center',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
    ]);
  }

  void _info(BuildContext context, String title, String body) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(
                      color: AppColors.goldBorder, width: 2)),
              title: Text(title),
              content: Text(body),
              actions: [
                GoldPillButton(
                    label: 'OK', onPressed: () => Navigator.pop(ctx))
              ],
            ));
  }
}
