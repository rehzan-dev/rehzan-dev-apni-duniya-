import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../widgets/common.dart';

/// Wallet, recharge packages, earnings & withdrawal, transaction ledger
/// (Structure Module G). All movements go through AppState's ledger.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'My Wallet',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withOpacity(0.6))),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Coins', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              Row(children: [const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 22), Text(' ${formatCount(state.coins)}', style: const TextStyle(color: AppColors.textDark, fontSize: 22, fontWeight: FontWeight.w800))]),
            ])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Points (earnings)', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              Row(children: [const Icon(Icons.diamond, color: AppColors.purple, size: 20), Text(' ${formatCount(state.diamonds)}', style: const TextStyle(color: AppColors.textDark, fontSize: 22, fontWeight: FontWeight.w800))]),
            ])),
          ]),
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
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withOpacity(0.6))),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 28),
                  Text(fmtMoney(p['coins']!), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const Text('coins', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  const SizedBox(height: 4),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
                      child: Text('Rs ${fmtMoney(p['rs']!)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.deepPurple))),
                ]),
              ),
            );
          },
        ),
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
        if (state.ledger.isEmpty)
          const Card(child: ListTile(title: Text('No transactions yet', style: TextStyle(color: AppColors.textMuted))))
        else
          ...state.ledger.map((e) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(_iconFor(e.type), color: _colorFor(e.type)),
                  title: Text(e.note, style: const TextStyle(fontSize: 13.5)),
                  subtitle: Text('${e.time.day}/${e.time.month}/${e.time.year} · ${e.id}'),
                  trailing: Text(
                    e.coinsDelta != 0 ? '${e.coinsDelta > 0 ? '+' : ''}${e.coinsDelta} coins' : '${e.diamondsDelta > 0 ? '+' : ''}${e.diamondsDelta} points',
                    style: TextStyle(fontWeight: FontWeight.w800, color: (e.coinsDelta + e.diamondsDelta) >= 0 ? AppColors.success : AppColors.danger),
                  ),
                ),
              )),
      ]),
    );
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
          showToast(context, '$coins coins added to your wallet');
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
}
