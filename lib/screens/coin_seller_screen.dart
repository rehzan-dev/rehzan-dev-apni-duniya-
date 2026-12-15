import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Coin Seller Dashboard (v1.9.0, client reference image 2026-12-13):
/// Account Balance, Coins Transfer, Total Purchase / Total Sell /
/// Total Income, Date / PK Time / ID / Coins table, Top up button.
/// Golden premium style like the reference. Balances are demo/sample
/// until the backend exists; transfers and top-ups made here are
/// recorded in AppState for real. Visible only with the Coin Seller
/// role (client 2026-12-14).
class CoinSellerScreen extends StatelessWidget {
  const CoinSellerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Coin Seller Dashboard',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Account Balance
        _goldCard(Column(children: [
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            AssetIcon(asset: 'assets/generated/icon_vip_crown.webp', size: 34, fallback: Icons.workspace_premium),
            SizedBox(width: 8),
            Text('Account Balance', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.goldText)),
          ]),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 40, fallback: Icons.monetization_on),
            const SizedBox(width: 8),
            Text(fmtMoney(state.sellerBalance),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 34, color: AppColors.textDark)),
          ]),
        ])),
        const SizedBox(height: 12),
        // Coins Transfer
        InkWell(
          onTap: () => _transferDialog(context, state),
          child: _goldCard(const Row(children: [
            AssetIcon(asset: 'assets/generated/icon_wallet.webp', size: 44, fallback: Icons.swap_horiz),
            SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Coins Transfer', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text('Send coins to a user ID', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
            Icon(Icons.chevron_right, color: AppColors.goldDark),
          ])),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _statCard('Total Purchase', state.sellerTotalPurchase, Icons.shopping_cart)),
          const SizedBox(width: 8),
          Expanded(child: _statCard('Total Sell', state.sellerTotalSell, Icons.trending_up)),
          const SizedBox(width: 8),
          Expanded(child: _statCard('Total Income', state.sellerTotalIncome, Icons.monetization_on)),
        ]),
        const SizedBox(height: 16),
        const Text('Transfer History', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold, width: 1.6)),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
              child: const Row(children: [
                Expanded(flex: 3, child: Text('Date', style: _headStyle)),
                Expanded(flex: 3, child: Text('PK Time', style: _headStyle)),
                Expanded(flex: 2, child: Text('ID', style: _headStyle)),
                Expanded(flex: 2, child: Text('Coins', style: _headStyle, textAlign: TextAlign.right)),
              ]),
            ),
            if (state.sellerTransfers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(18),
                child: Text('No transfers yet — use Coins Transfer above.',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
            for (final t in state.sellerTransfers)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(children: [
                  Expanded(flex: 3, child: Text(_date(t.time), style: const TextStyle(fontSize: 12.5))),
                  Expanded(flex: 3, child: Text(_time(t.time), style: const TextStyle(fontSize: 12.5))),
                  Expanded(flex: 2, child: Text(t.userId, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
                  Expanded(flex: 2, child: Text(fmtMoney(t.coins),
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: AppColors.goldDark))),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: GoldButton(label: 'Top up', icon: Icons.arrow_upward,
              onPressed: () => _topUpDialog(context, state)),
        ),
        const SizedBox(height: 8),
        const Text('Sample balances — real seller accounts will come from the server.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
    );
  }

  static const _headStyle = TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: AppColors.goldText);

  String _date(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

  Widget _goldCard(Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFF6D8), Color(0xFFF6D58A)]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.goldDark, width: 1.6),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: child,
      );

  Widget _statCard(String label, int value, IconData icon) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold, width: 1.4)),
        child: Column(children: [
          Icon(icon, color: AppColors.goldDark, size: 20),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(fmtMoney(value), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
      );

  void _transferDialog(BuildContext context, AppState state) {
    final idCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Coins Transfer'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: idCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'User ID', prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 12),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Coins', prefixIcon: Icon(Icons.monetization_on))),
            const SizedBox(height: 8),
            Text('Balance: ${fmtMoney(state.sellerBalance)} coins',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            GoldButton(label: 'Transfer', compact: true, onPressed: () {
              final err = state.sellerTransfer(idCtrl.text, int.tryParse(amtCtrl.text.trim()) ?? 0);
              if (err != null) {
                showToast(ctx, err);
                return;
              }
              Navigator.pop(ctx);
              showToast(context, 'Coins transferred to ID ${idCtrl.text.trim()}');
            }),
          ],
        ));
  }

  void _topUpDialog(BuildContext context, AppState state) {
    final amtCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Top up'),
          content: TextField(controller: amtCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Coins to add', prefixIcon: Icon(Icons.monetization_on))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            GoldButton(label: 'Top up', compact: true, onPressed: () {
              final amount = int.tryParse(amtCtrl.text.trim()) ?? 0;
              if (amount <= 0) {
                showToast(ctx, 'Enter a valid amount');
                return;
              }
              state.sellerTopUp(amount);
              Navigator.pop(ctx);
              showToast(context, 'Topped up ${fmtMoney(amount)} coins');
            }),
          ],
        ));
  }
}
