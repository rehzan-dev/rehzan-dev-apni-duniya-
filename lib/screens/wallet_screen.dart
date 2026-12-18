import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../widgets/common.dart';

/// Wallet (v2.1.0, client points 18-20): Coins / Diamonds tabs.
/// - First Recharge Bonus card REMOVED (point 18).
/// - Tapping a coin package opens PaymentMethodSheet (Google Play /
///   JazzCash / easypaisa, point 19) — coins are NEVER added without
///   a completed payment; while merchant accounts are not connected
///   the attempt is recorded as pending in the ledger.
/// - Diamonds tab has NO My Earnings / Withdraw section (point 20);
///   Transaction History is the real ledger, including exchange
///   history and pending recharge attempts labelled pending.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  // Client's new MEHWISH coin sheet (point 21): 19 packages,
  // Rs 1,000..18,000 then Rs 20,000 — the Rs 19,000 package is not
  // on the sheet the client sent, so it is not offered here either.
  static final _packages = Seed.rechargePackages
      .where((p) => p['rs'] != 19000)
      .toList();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return DefaultTabController(
      length: 2,
      child: GradientScaffold(
        title: 'My Wallet',
        bottom: const TabBar(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Coins'),
            Tab(text: 'Diamonds'),
          ],
        ),
        body: TabBarView(children: [
          _coinsTab(context, state),
          _diamondsTab(context, state),
        ]),
      ),
    );
  }

  Widget _coinsTab(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _balanceCard('assets/generated/icon_coins.webp', Icons.monetization_on,
          'Coins', fmtMoney(state.coins)),
      const SizedBox(height: 18),
      const Text('Recharge Coins',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 4),
      const Text(
          'Official Coin Sheet packages — 100 coins per PKR · 1 USD = 280 PKR. '
          'Tap a package and choose a payment method: Google Play / JazzCash / easypaisa.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.95),
        itemCount: _packages.length,
        itemBuilder: (_, i) {
          final p = _packages[i];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            // Point 19: payment method choice first — never direct credit.
            onTap: () => PaymentMethodSheet.show(context,
                coins: p['coins']!,
                pricePkr: p['rs']!,
                methods: const [
                  PaymentMethod.googlePlay,
                  PaymentMethod.jazzCash,
                  PaymentMethod.easypaisa,
                ]),
            child: Container(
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
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const AssetIcon(
                    asset: 'assets/generated/icon_coins.webp',
                    size: 40,
                    fallback: Icons.monetization_on),
                Text(fmtMoney(p['coins']!),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                const Text('coins',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const SizedBox(height: 4),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.goldDeep)),
                    child: Text('Rs ${fmtMoney(p['rs']!)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: AppColors.goldText))),
              ]),
            ),
          );
        },
      ),
      const SizedBox(height: 18),
      const Text('Transaction History',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      _ledgerList(state),
    ]);
  }

  Widget _diamondsTab(BuildContext context, AppState state) {
    // Point 20: My Earnings / Withdraw section removed. What remains
    // is the balance and the real exchange / transaction history.
    return ListView(padding: const EdgeInsets.all(16), children: [
      _balanceCard('assets/generated/icon_diamond.webp', Icons.diamond,
          'My Diamonds', fmtMoney(state.diamonds)),
      const SizedBox(height: 18),
      const Text('Transaction History',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 4),
      const Text(
          'Coins exchanged, diamonds converted and every other real '
          'transaction, with date and time. Pending recharge attempts '
          'are labelled pending — no coins are credited for them.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      const SizedBox(height: 8),
      _ledgerList(state),
    ]);
  }

  Widget _balanceCard(String asset, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.purpleGradient,
        borderRadius: BorderRadius.circular(20),
        border: AppColors.goldCardBorder(width: 2.5),
        boxShadow: [
          BoxShadow(
              color: AppColors.goldBorder.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        Row(children: [
          AssetIcon(asset: asset, size: 44, fallback: icon),
          const SizedBox(width: 8),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 26,
                  fontWeight: FontWeight.w900)),
        ]),
      ]),
    );
  }

  Widget _ledgerList(AppState state) {
    if (state.ledger.isEmpty) {
      return const GoldCard(
          child: Text('No transactions yet',
              style: TextStyle(color: AppColors.textMuted)));
    }
    return Column(
        children: state.ledger.map((e) {
      final pending = e.type == LedgerType.rechargePending;
      return GoldCard(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          GlossyIcon(
              icon: _iconFor(e.type),
              size: 40,
              gradient: AppColors.goldGradient,
              color: AppColors.goldText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.note, style: const TextStyle(fontSize: 13.5)),
                  const SizedBox(height: 2),
                  Text(
                      '${e.time.day}/${e.time.month}/${e.time.year} · '
                      '${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')} · ${e.id}',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11.5)),
                ]),
          ),
          const SizedBox(width: 8),
          if (pending)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.creamBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.goldBorder, width: 1.5)),
              child: const Text('PENDING',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      color: AppColors.goldDeep)),
            )
          else
            Text(
              _deltaText(e),
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: _isPositive(e)
                      ? AppColors.success
                      : AppColors.danger),
            ),
        ]),
      );
    }).toList());
  }

  bool _isPositive(LedgerEntry e) =>
      (e.coinsDelta + e.diamondsDelta + e.rubiesDelta) >= 0;

  String _deltaText(LedgerEntry e) {
    // Exchange entries move both currencies — show both sides.
    if (e.type == LedgerType.exchangeCoinsToDiamonds ||
        e.type == LedgerType.exchangeDiamondsToCoins) {
      final coins =
          '${e.coinsDelta > 0 ? '+' : ''}${fmtMoney(e.coinsDelta)} coins';
      final diamonds =
          '${e.diamondsDelta > 0 ? '+' : ''}${fmtMoney(e.diamondsDelta)} diamonds';
      return '$coins\n$diamonds';
    }
    if (e.coinsDelta != 0) {
      return '${e.coinsDelta > 0 ? '+' : ''}${fmtMoney(e.coinsDelta)} coins';
    }
    if (e.diamondsDelta != 0) {
      return '${e.diamondsDelta > 0 ? '+' : ''}${fmtMoney(e.diamondsDelta)} diamonds';
    }
    if (e.rubiesDelta != 0) {
      return '${e.rubiesDelta > 0 ? '+' : ''}${fmtMoney(e.rubiesDelta)} rubies';
    }
    return '';
  }

  IconData _iconFor(LedgerType t) => switch (t) {
        LedgerType.recharge => Icons.add_circle,
        LedgerType.rechargePending => Icons.hourglass_top,
        LedgerType.exchangeCoinsToDiamonds => Icons.swap_horiz,
        LedgerType.exchangeDiamondsToCoins => Icons.swap_horiz,
        LedgerType.giftSent => Icons.card_giftcard,
        LedgerType.giftReceived => Icons.diamond,
        LedgerType.purchase => Icons.shopping_bag,
        LedgerType.reward => Icons.emoji_events,
        LedgerType.withdrawal => Icons.account_balance_wallet,
        LedgerType.bonus => Icons.celebration,
        LedgerType.adjustment => Icons.tune,
      };
}
