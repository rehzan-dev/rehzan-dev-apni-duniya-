import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Wallet with TWO currencies (v1.8.0 — Coins / Diamonds; the Rubies
/// tab is removed from the UI, the rubies state/ledger fields stay).
/// Coins remain the ledger's source of truth.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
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
      _balanceCard('assets/generated/icon_coins.webp', Icons.monetization_on, 'Coins', formatCount(state.coins)),
      const SizedBox(height: 12),
      // First-recharge banner (Hoby bg_top_02 video, looped) on a Hoby
      // red-pink gradient (v1.6.0 fix) — never a black void if the video
      // is slow to load or its frames are dark.
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 90,
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: const Row(children: [
            Expanded(child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('First Recharge Bonus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                SizedBox(height: 2),
                Text('Recharge now and earn bonus stars', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
              ]),
            )),
            Padding(
              padding: EdgeInsets.only(right: 10),
              child: SizedBox(height: 80, child: AlphaVideo(asset: AnimCatalog.videoFirstRechargeTop02, loop: true)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      const Text('Recharge Coins', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 4),
      const Text('Official Coin Sheet packages — 100 coins per PKR · 1 USD = 280 PKR. Payment: Google Play / JazzCash / EasyPaisa / Coin Seller.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.95),
        itemCount: Seed.rechargePackages.length,
        itemBuilder: (_, i) {
          final p = Seed.rechargePackages[i];
          return InkWell(
            onTap: () => _confirmRecharge(context, state, p['coins']!, p['rs']!),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 40, fallback: Icons.monetization_on),
                Text(fmtMoney(p['coins']!), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const Text('coins', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const SizedBox(height: 4),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
                    child: Text('Rs ${fmtMoney(p['rs']!)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.goldText))),
              ]),
            ),
          );
        },
      ),
      const SizedBox(height: 18),
      const Text('Transaction History', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      _ledgerList(state),
    ]);
  }

  Widget _diamondsTab(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _balanceCard('assets/generated/icon_diamond.webp', Icons.diamond, 'Diamonds (earnings)', formatCount(state.diamonds)),
      const SizedBox(height: 18),
      Row(children: [
        const Expanded(child: Text('My Earnings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        OutlinedButton.icon(icon: const Icon(Icons.account_balance_wallet, size: 17), label: const Text('Withdraw'), onPressed: () => _withdraw(context, state)),
      ]),
      const SizedBox(height: 6),
      Card(child: ListTile(
        leading: const AssetIcon(asset: 'assets/generated/icon_diamond.webp', size: 40, fallback: Icons.diamond),
        title: Text('${formatCount(state.diamonds)} diamonds available'),
        subtitle: const Text('Withdrawals go to JazzCash / EasyPaisa / bank after admin approval. Minimum limit is set by admin.'),
      )),
      const SizedBox(height: 18),
      const Text('Transaction History', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      _ledgerList(state),
    ]);
  }

  Widget _balanceCard(String asset, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        Row(children: [AssetIcon(asset: asset, size: 44, fallback: icon), const SizedBox(width: 8), Text(value, style: const TextStyle(color: AppColors.textDark, fontSize: 26, fontWeight: FontWeight.w900))]),
      ]),
    );
  }

  Widget _ledgerList(AppState state) {
    if (state.ledger.isEmpty) {
      return const Card(child: ListTile(title: Text('No transactions yet', style: TextStyle(color: AppColors.textMuted))));
    }
    return Column(children: state.ledger.map((e) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(_iconFor(e.type), color: _colorFor(e.type)),
        title: Text(e.note, style: const TextStyle(fontSize: 13.5)),
        subtitle: Text('${e.time.day}/${e.time.month}/${e.time.year} · ${e.id}'),
        trailing: Text(
          _deltaText(e),
          style: TextStyle(fontWeight: FontWeight.w800, color: (e.coinsDelta + e.diamondsDelta + e.rubiesDelta) >= 0 ? AppColors.success : AppColors.danger),
        ),
      ),
    )).toList());
  }

  String _deltaText(LedgerEntry e) {
    if (e.coinsDelta != 0) return '${e.coinsDelta > 0 ? '+' : ''}${e.coinsDelta} coins';
    if (e.diamondsDelta != 0) return '${e.diamondsDelta > 0 ? '+' : ''}${e.diamondsDelta} diamonds';
    return '${e.rubiesDelta > 0 ? '+' : ''}${e.rubiesDelta} rubies';
  }

  IconData _iconFor(LedgerType t) => switch (t) {
        LedgerType.recharge => Icons.add_circle,
        LedgerType.giftSent => Icons.card_giftcard,
        LedgerType.giftReceived => Icons.diamond,
        LedgerType.withdrawal => Icons.account_balance_wallet,
        LedgerType.bonus => Icons.celebration,
        LedgerType.adjustment => Icons.tune,
      };

  Color _colorFor(LedgerType t) => switch (t) {
        LedgerType.recharge => AppColors.success,
        LedgerType.giftSent => AppColors.purple,
        LedgerType.giftReceived => AppColors.purple,
        LedgerType.withdrawal => Colors.orange,
        LedgerType.bonus => AppColors.goldDark,
        LedgerType.adjustment => AppColors.textMuted,
      };

  void _confirmRecharge(BuildContext context, AppState state, int coins, int rs) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Recharge Coins'),
      content: Text('Buy ${fmtMoney(coins)} coins for Rs ${fmtMoney(rs)}?\n\nIn production this opens the selected payment method (Google Play / JazzCash / EasyPaisa).'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          state.recharge(coins, rs);
          Navigator.pop(ctx);
          // Money-fly effect (Hoby SVGA, staged) on recharge success.
          showDialog(context: context, builder: (dctx) => Dialog(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const SvgaAnim(asset: AnimCatalog.svgaMoneyFly, size: 90, fallbackIcon: Icons.monetization_on, fallbackColor: AppColors.goldDark),
                const SizedBox(height: 8),
                Text('$coins coins added to your wallet', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                GoldButton(label: 'Done', onPressed: () => Navigator.pop(dctx)),
              ]),
            ),
          ));
        }, child: const Text('Confirm')),
      ],
    ));
  }

  void _withdraw(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    String method = 'JazzCash';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: const Text('Withdraw Earnings'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Diamonds amount')),
        const SizedBox(height: 10),
        DropdownButton<String>(
          value: method, isExpanded: true,
          items: ['JazzCash', 'EasyPaisa', 'Bank Transfer'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
          onChanged: (v) => setD(() => method = v!),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final amount = int.tryParse(ctrl.text) ?? 0;
          final err = state.withdraw(amount, method);
          Navigator.pop(ctx);
          showToast(context, err ?? 'Withdrawal request sent for admin approval');
        }, child: const Text('Request')),
      ],
    )));
  }

}
