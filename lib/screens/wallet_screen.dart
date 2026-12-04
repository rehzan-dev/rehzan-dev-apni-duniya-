import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'recharge_center_screen.dart';
import 'exchange_screen.dart';

/// Wallet matched to 11-wallet.webp: AD Wallet • Earnings header, MY WALLET gold ribbon,
/// side-by-side pink Coins & royal-blue Points glossy cards, Recharge (gold) & Withdraw (blue) buttons,
/// quick packages grid, and dark gold-bordered Transaction History list.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Wallet • Earnings'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    const Center(child: RoyalRibbon(text: 'MY WALLET', leadingIcon: Icons.account_balance_wallet_rounded)),
                    const SizedBox(height: 14),
                    // Side-by-side Coins (Pink) & Points (Blue) glossy cards matching 11-wallet.webp
                    Row(children: [
                      Expanded(
                        child: RoyalCard(
                          gradient: AppColors.pinkGradient,
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Row(children: [
                              Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 22),
                              SizedBox(width: 6),
                              Text('Coins', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                            ]),
                            const SizedBox(height: 10),
                            Text(fmtMoney(state.coins), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            const Text('Ready to spend', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RoyalCard(
                          gradient: AppColors.blueGradient,
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Row(children: [
                              Icon(Icons.diamond_rounded, color: AppColors.goldLight, size: 22),
                              SizedBox(width: 6),
                              Text('Points', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                            ]),
                            const SizedBox(height: 10),
                            Text(fmtMoney(state.diamonds), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            const Text('Your earnings', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    // Side-by-side Recharge (Gold) & Withdraw (Blue) buttons matching 11-wallet.webp
                    Row(children: [
                      Expanded(
                        child: GoldButton(
                          label: 'Recharge',
                          icon: Icons.monetization_on_rounded,
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen())),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => _withdraw(context, state),
                          borderRadius: BorderRadius.circular(28),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
                            decoration: BoxDecoration(
                              gradient: AppColors.blueGradient,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: AppColors.goldLight, width: 1.5),
                              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3))],
                            ),
                            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(Icons.diamond_rounded, color: AppColors.goldLight, size: 18),
                              SizedBox(width: 6),
                              Text('Withdraw', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                            ]),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    RoyalCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExchangeScreen())),
                      child: const Row(children: [
                        GlossyIcon(icon: Icons.swap_horiz_rounded, size: 36, gradient: AppColors.purpleGradient),
                        SizedBox(width: 10),
                        Expanded(child: Text('Exchange Points ↔ Coins', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5))),
                        Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    const RoyalSectionHeader(title: 'Quick Recharge Packs', icon: Icons.monetization_on_rounded),
                    const SizedBox(height: 4),
                    const Text('100 coins per PKR · 1 USD = 280 PKR', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.9),
                      itemCount: Seed.rechargePackages.length,
                      itemBuilder: (_, i) {
                        final p = Seed.rechargePackages[i];
                        return RoyalCard(
                          padding: const EdgeInsets.all(8),
                          onTap: () => _confirmRecharge(context, state, p['coins']!, p['rs']!),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 24),
                            const SizedBox(height: 3),
                            Text(fmtMoney(p['coins']!), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                            const Text('coins', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
                              child: Text('Rs ${fmtMoney(p['rs']!)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10.5, color: AppColors.textOnGold)),
                            ),
                          ]),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    const RoyalSectionHeader(title: 'Transaction History', icon: Icons.history_rounded),
                    const SizedBox(height: 10),
                    if (state.ledger.isEmpty)
                      const RoyalCard(child: Text('No transactions yet', style: TextStyle(color: AppColors.textMuted)))
                    else
                      ...state.ledger.map((e) {
                        final positive = (e.coinsDelta + e.diamondsDelta) >= 0;
                        return RoyalCard(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(children: [
                            GlossyIcon(icon: _iconFor(e.type), size: 40, gradient: positive ? AppColors.goldGradient : AppColors.pinkGradient, color: positive ? AppColors.textOnGold : Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(e.note, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                                Text('${e.time.day}/${e.time.month}/${e.time.year} · ${e.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                              ]),
                            ),
                            Text(
                              e.coinsDelta != 0
                                  ? '${e.coinsDelta > 0 ? '+' : ''}${fmtMoney(e.coinsDelta)}'
                                  : '${e.diamondsDelta > 0 ? '+' : ''}${fmtMoney(e.diamondsDelta)}',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: positive ? AppColors.goldLight : AppColors.danger),
                            ),
                          ]),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(LedgerType t) => switch (t) {
        LedgerType.recharge => Icons.monetization_on_rounded,
        LedgerType.giftSent => Icons.card_giftcard_rounded,
        LedgerType.giftReceived => Icons.diamond_rounded,
        LedgerType.withdrawal => Icons.account_balance_wallet_rounded,
        LedgerType.bonus => Icons.celebration_rounded,
        LedgerType.adjustment => Icons.tune_rounded,
      };

  void _confirmRecharge(BuildContext context, AppState state, int coins, int rs) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Recharge Coins'),
        content: Text('Buy ${fmtMoney(coins)} coins for Rs ${fmtMoney(rs)}?\n\nIn production this opens the selected payment method (Google Play / JazzCash / EasyPaisa).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () {
              state.recharge(coins, rs);
              Navigator.pop(ctx);
              showToast(context, '${fmtMoney(coins)} coins added to your wallet');
            },
            child: const Text('Confirm', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _withdraw(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    String method = 'JazzCash';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Withdraw Earnings'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: ctrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Points amount')),
            const SizedBox(height: 12),
            DropdownButton<String>(
              value: method,
              isExpanded: true,
              dropdownColor: AppColors.royalIndigo,
              style: const TextStyle(color: Colors.white),
              items: ['JazzCash', 'EasyPaisa', 'Bank Transfer'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setD(() => method = v!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
            TextButton(
              onPressed: () {
                final amount = int.tryParse(ctrl.text) ?? 0;
                final err = state.withdraw(amount, method);
                Navigator.pop(ctx);
                showToast(context, err ?? 'Withdrawal request sent for admin approval');
              },
              child: const Text('Request', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
