import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Wallet with THREE currencies (Hoby-style, v1.6.0) — Coins / Points
/// (Diamonds) / Rubies. Coins remain the ledger's source of truth;
/// Rubies are the withdrawable currency. Exchange between coins and
/// rubies uses demo rates, clearly labelled.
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
      length: 3,
      child: GradientScaffold(
        title: 'My Wallet',
        bottom: const TabBar(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Coins'),
            Tab(text: 'Points'),
            Tab(text: 'Rubies'),
          ],
        ),
        body: TabBarView(children: [
          _coinsTab(context, state),
          _pointsTab(context, state),
          _rubiesTab(context, state),
        ]),
      ),
    );
  }

  Widget _coinsTab(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _balanceCard(Icons.monetization_on, AppColors.goldDark, 'Coins', formatCount(state.coins)),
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
                const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 28),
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

  Widget _pointsTab(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _balanceCard(Icons.diamond, AppColors.purple, 'Points (earnings)', formatCount(state.diamonds)),
      const SizedBox(height: 18),
      Row(children: [
        const Expanded(child: Text('My Earnings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        OutlinedButton.icon(icon: const Icon(Icons.account_balance_wallet, size: 17), label: const Text('Withdraw'), onPressed: () => _withdraw(context, state)),
      ]),
      const SizedBox(height: 6),
      Card(child: ListTile(
        leading: const Icon(Icons.diamond, color: AppColors.purple),
        title: Text('${formatCount(state.diamonds)} points available'),
        subtitle: const Text('Withdrawals go to JazzCash / EasyPaisa / bank after admin approval. Minimum limit is set by admin.'),
      )),
      const SizedBox(height: 18),
      const Text('Transaction History', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      _ledgerList(state),
    ]);
  }

  Widget _rubiesTab(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _balanceCard(Icons.auto_awesome, AppColors.pink, 'Rubies', formatCount(state.rubies)),
      const SizedBox(height: 10),
      const Card(child: ListTile(
        leading: Icon(Icons.info_outline, color: AppColors.purple),
        title: Text('Withdrawable currency', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
        subtitle: Text('Rubies can be withdrawn after admin approval. Exchange rates below are demo rates.', style: TextStyle(fontSize: 12)),
      )),
      const SizedBox(height: 14),
      Row(children: [
        const Expanded(child: Text('Exchange', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        OutlinedButton.icon(icon: const Icon(Icons.account_balance_wallet, size: 17), label: const Text('Withdraw Rubies'), onPressed: () => _withdrawRubies(context, state)),
      ]),
      const SizedBox(height: 6),
      Card(child: ListTile(
        leading: const Icon(Icons.swap_horiz, color: AppColors.purple),
        title: const Text('100 Coins = 10 Rubies', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
        subtitle: const Text('Demo rate — coins to rubies'),
        trailing: GoldButton(label: 'Exchange', onPressed: () => _exchangeDialog(context, state, toRubies: true)),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.swap_horiz, color: AppColors.goldDark),
        title: const Text('10 Rubies = 90 Coins', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
        subtitle: const Text('Demo rate — rubies to coins'),
        trailing: GoldButton(label: 'Exchange', onPressed: () => _exchangeDialog(context, state, toRubies: false)),
      )),
      const SizedBox(height: 18),
      const Text('Transaction History', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      _ledgerList(state),
    ]);
  }

  Widget _balanceCard(IconData icon, Color color, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        Row(children: [Icon(icon, color: color, size: 22), Text(' $value', style: const TextStyle(color: AppColors.textDark, fontSize: 22, fontWeight: FontWeight.w800))]),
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
    if (e.diamondsDelta != 0) return '${e.diamondsDelta > 0 ? '+' : ''}${e.diamondsDelta} points';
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
        TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Points amount')),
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

  void _withdrawRubies(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    String method = 'JazzCash';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: const Text('Withdraw Rubies'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Rubies amount')),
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
          final err = state.withdrawRubies(amount, method);
          Navigator.pop(ctx);
          showToast(context, err ?? 'Rubies withdrawal request sent for admin approval');
        }, child: const Text('Request')),
      ],
    )));
  }

  void _exchangeDialog(BuildContext context, AppState state, {required bool toRubies}) {
    final ctrl = TextEditingController();
    final from = toRubies ? 'coins' : 'rubies';
    final to = toRubies ? 'rubies' : 'coins';
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Exchange $from → $to'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: 'Amount of $from')),
        const SizedBox(height: 8),
        Text(
          toRubies ? 'Demo rate: 100 coins = 10 rubies' : 'Demo rate: 10 rubies = 90 coins',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final amount = int.tryParse(ctrl.text) ?? 0;
          final err = toRubies ? state.exchangeCoinsToRubies(amount) : state.exchangeRubiesToCoins(amount);
          Navigator.pop(ctx);
          showToast(context, err ?? 'Exchange complete');
        }, child: const Text('Exchange')),
      ],
    ));
  }
}
