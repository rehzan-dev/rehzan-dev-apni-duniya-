import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Coin Seller Dashboard (v2.0.0, req 18) — client's golden reference
/// image exactly: cream background, crown + golden title pill + star
/// coin, Account Balance / Coins Transfer label+value pills, three
/// stat cards, Date / PK Time / Coins filter pills, golden record
/// table (Date | PK Time | ID | Coins), winged golden "Top up >"
/// button and coin-pile decorations. Balances are sample until the
/// backend exists; every transfer/top-up made here is recorded in
/// AppState for real with date + PK time. Visible only with the Coin
/// Seller role (gated in the Me menu).
class CoinSellerScreen extends StatefulWidget {
  const CoinSellerScreen({super.key});

  @override
  State<CoinSellerScreen> createState() => _CoinSellerScreenState();
}

class _CoinSellerScreenState extends State<CoinSellerScreen> {
  /// Reference shows 15,000 in the Coins Transfer value pill; after a
  /// real transfer it shows the amount just transferred.
  int _lastTransfer = 15000;

  /// Record sort: null = newest first (reference order), 'date' /
  /// 'time' = ascending by that column (filter pills).
  String? _sortBy;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rows = [...state.sellerTransfers];
    if (_sortBy == 'date') {
      rows.sort((a, b) {
        final d = DateTime(a.time.year, a.time.month, a.time.day)
            .compareTo(DateTime(b.time.year, b.time.month, b.time.day));
        return d != 0 ? d : b.time.compareTo(a.time);
      });
    } else if (_sortBy == 'time') {
      rows.sort((a, b) {
        final ta = a.time.hour * 3600 + a.time.minute * 60 + a.time.second;
        final tb = b.time.hour * 3600 + b.time.minute * 60 + b.time.second;
        return ta.compareTo(tb);
      });
    }
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: SafeArea(
        child: Stack(children: [
          ListView(padding: const EdgeInsets.fromLTRB(14, 42, 14, 20), children: [
            // Top row: crown | title pill | star coin
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const AssetIcon(asset: 'assets/generated/icon_crown_gold2.webp', size: 74, fallback: Icons.workspace_premium),
              Expanded(child: _titlePill()),
              const AssetIcon(asset: 'assets/generated/icon_star_coin.webp', size: 74, fallback: Icons.star),
            ]),
            const SizedBox(height: 2),
            // Account Balance label pill overlapping big value pill,
            // coin piles decorating both sides (reference).
            Stack(alignment: Alignment.center, children: [
              const Positioned(left: 0, bottom: 0,
                  child: AssetIcon(asset: 'assets/generated/coin_pile.webp', size: 62, fallback: Icons.monetization_on)),
              const Positioned(right: 0, bottom: 0,
                  child: AssetIcon(asset: 'assets/generated/coin_pile.webp', size: 62, fallback: Icons.monetization_on)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 52),
                child: Column(children: [
                  _labelPill('Account Balance:'),
                  Transform.translate(
                    offset: const Offset(0, -10),
                    child: _valuePill(fmtIndian(state.sellerBalance), fontSize: 38),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -18),
                    child: _labelPill('Coins Transfer  >'),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: () => _transferDialog(context, state),
                      child: _valuePill(fmtIndian(_lastTransfer), fontSize: 34),
                    ),
                  ),
                ]),
              ),
            ]),
            // Three stat cards
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _statCard('assets/generated/icon_cart_gold.webp', Icons.shopping_cart, 'Total Purchase >', state.sellerTotalPurchase)),
              const SizedBox(width: 7),
              Expanded(child: _statCard('assets/generated/icon_chart_gold.webp', Icons.trending_up, 'Total Sell >', state.sellerTotalSell)),
              const SizedBox(width: 7),
              Expanded(child: _statCard('assets/generated/coin_pile.webp', Icons.monetization_on, 'Total Income >', state.sellerTotalIncome)),
            ]),
            const SizedBox(height: 10),
            // Filter pills
            Row(children: [
              Expanded(child: _filterPill('assets/generated/icon_calendar_gold.webp', Icons.calendar_month, 'Date >',
                  selected: _sortBy == 'date',
                  onTap: () => setState(() => _sortBy = _sortBy == 'date' ? null : 'date'))),
              const SizedBox(width: 7),
              Expanded(child: _filterPill('assets/generated/icon_clock_gold.webp', Icons.access_time, 'PK Time >',
                  selected: _sortBy == 'time',
                  onTap: () => setState(() => _sortBy = _sortBy == 'time' ? null : 'time'))),
              const SizedBox(width: 7),
              Expanded(child: _filterPill('assets/generated/coin_pile.webp', Icons.monetization_on, 'Coins',
                  selected: false, onTap: () => setState(() => _sortBy = null))),
            ]),
            const SizedBox(height: 10),
            // Golden record table
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.goldBorder, width: 2.2),
                boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Column(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    decoration: const BoxDecoration(gradient: AppColors.goldPillGradient),
                    child: const Row(children: [
                      Expanded(flex: 30, child: Text('Date', textAlign: TextAlign.center, style: _headStyle)),
                      Expanded(flex: 26, child: Text('PK Time', textAlign: TextAlign.center, style: _headStyle)),
                      Expanded(flex: 16, child: Text('ID', textAlign: TextAlign.center, style: _headStyle)),
                      Expanded(flex: 24, child: Text('Coins', textAlign: TextAlign.center, style: _headStyle)),
                    ]),
                  ),
                  if (rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('No transfers yet — use Coins Transfer above.',
                          style: TextStyle(color: AppColors.textMuted)),
                    ),
                  for (var i = 0; i < rows.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      decoration: BoxDecoration(
                        color: i.isOdd ? const Color(0xFFFFF3D6) : Colors.white,
                        border: const Border(top: BorderSide(color: AppColors.goldBorderLight, width: 1.2)),
                      ),
                      child: Row(children: [
                        Expanded(flex: 30, child: Text(_date(rows[i].time), textAlign: TextAlign.center, style: _cellStyle)),
                        Expanded(flex: 26, child: Text(_time(rows[i].time), textAlign: TextAlign.center, style: _cellStyle)),
                        Expanded(flex: 16, child: Text(rows[i].userId, textAlign: TextAlign.center, style: _cellStyle)),
                        Expanded(flex: 24, child: Text(fmtCoinsShort(rows[i].coins), textAlign: TextAlign.center, style: _cellStyle)),
                      ]),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            // Winged Top up button
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const AssetIcon(asset: 'assets/generated/icon_wing.webp', size: 58, fallback: Icons.flight),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(34),
                  onTap: () => _topUpDialog(context, state),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFBEB), Color(0xFFFFE9A8), Color(0xFFF6C453)],
                      ),
                      borderRadius: BorderRadius.circular(34),
                      border: Border.all(color: AppColors.goldBorder, width: 2.6),
                      boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.goldPillGradient,
                          border: Border.all(color: AppColors.goldDeep, width: 2),
                        ),
                        child: const Icon(Icons.arrow_upward, color: Colors.white, size: 26,
                            shadows: [Shadow(color: Color(0xFF8D5A00), blurRadius: 2, offset: Offset(0, 1))]),
                      ),
                      const SizedBox(width: 10),
                      const Flexible(
                        child: Text('Top up  >',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 27, color: Colors.black)),
                      ),
                    ]),
                  ),
                ),
              ),
              Transform.flip(
                flipX: true,
                child: const AssetIcon(asset: 'assets/generated/icon_wing.webp', size: 58, fallback: Icons.flight),
              ),
            ]),
            const SizedBox(height: 14),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              AssetIcon(asset: 'assets/generated/coin_pile.webp', size: 54, fallback: Icons.monetization_on),
              AssetIcon(asset: 'assets/generated/coin_pile.webp', size: 54, fallback: Icons.monetization_on),
            ]),
            const SizedBox(height: 4),
            const Text('Sample balances — real seller accounts will come from the server. Transfers you make here are recorded above with date and PK time.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
          ]),
          // Back (reference has no header bar; small golden circle)
          Positioned(
            top: 2, left: 6,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.goldPillGradient,
                  border: Border.all(color: AppColors.goldDeep, width: 1.6),
                ),
                child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Color(0xFF6D3B00)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  static const _headStyle = TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.black);
  static const _cellStyle = TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Colors.black);

  Widget _titlePill() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          gradient: AppColors.goldPillGradient,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.goldDeep, width: 2.2),
          boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.45), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Coin Seller Dashboard',
              style: TextStyle(
                fontWeight: FontWeight.w900, fontSize: 21, color: Color(0xFF8D2B00),
                shadows: [Shadow(color: Color(0xFFFFF3C4), blurRadius: 1, offset: Offset(0, 1.4))],
              )),
        ),
      );

  Widget _labelPill(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 6),
        decoration: BoxDecoration(
          gradient: AppColors.goldPillGradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.goldDeep, width: 1.8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black)),
        ),
      );

  Widget _valuePill(String value, {required double fontSize}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFFFF3D6)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.goldBorder, width: 2.6),
          boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.3), blurRadius: 7, offset: const Offset(0, 3))],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: TextStyle(fontWeight: FontWeight.w900, fontSize: fontSize, color: Colors.black)),
        ),
      );

  Widget _statCard(String asset, IconData fallback, String label, int value) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldBorder, width: 2.2),
          boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              decoration: const BoxDecoration(gradient: AppColors.goldPillGradient),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                AssetIcon(asset: asset, size: 26, fallback: fallback),
                const SizedBox(width: 3),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.black)),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(fmtIndian(value),
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 21, color: Colors.black)),
              ),
            ),
          ]),
        ),
      );

  Widget _filterPill(String asset, IconData fallback, String label,
          {required bool selected, required VoidCallback onTap}) =>
      InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.goldPillGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.goldBorder, width: 2.2),
            boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.25), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            AssetIcon(asset: asset, size: 28, fallback: fallback),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.black)),
              ),
            ),
          ]),
        ),
      );

  String _date(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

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
            Text('Balance: ${fmtIndian(state.sellerBalance)} coins',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            GoldButton(label: 'Transfer', compact: true, onPressed: () {
              final amount = int.tryParse(amtCtrl.text.trim()) ?? 0;
              final err = state.sellerTransfer(idCtrl.text, amount);
              if (err != null) {
                showToast(ctx, err);
                return;
              }
              setState(() => _lastTransfer = amount);
              Navigator.pop(ctx);
              showToast(context, 'Coins transferred to ID ${idCtrl.text.trim()}');
            }),
          ],
        ));
  }

  void _topUpDialog(BuildContext context, AppState state) {
    // v2.1.0 honesty (point 19): top-up is a payment. While no
    // merchant account is connected, sellerTopUp records a pending
    // attempt and adds NO balance — the UI must say exactly that,
    // never "topped up".
    final amtCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Top up'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: amtCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Coins to top up', prefixIcon: Icon(Icons.monetization_on))),
            const SizedBox(height: 10),
            const Text(
                'Payment account abhi connect nahi hai — top-up pending '
                'rahega aur balance add nahi hoga jab tak payment complete na ho.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ]),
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
              showToast(context,
                  'Top-up pending — ${fmtIndian(amount)} coins: payment account not connected, balance add nahi hua');
            }),
          ],
        ));
  }
}

/// Indian number format like the reference: 1,00,000 / 2,30,000 /
/// 15,000 — last three digits, then pairs.
String fmtIndian(int n) {
  final neg = n < 0;
  final s = n.abs().toString();
  if (s.length <= 3) return (neg ? '-' : '') + s;
  final head = s.substring(0, s.length - 3);
  final tail = s.substring(s.length - 3);
  final buf = StringBuffer();
  for (var i = 0; i < head.length; i++) {
    if (i > 0 && (head.length - i) % 2 == 0) buf.write(',');
    buf.write(head[i]);
  }
  return '${neg ? '-' : ''}$buf,$tail';
}

/// Record coins like the reference: 300.00K, 500.01K, 1.00M.
String fmtCoinsShort(int coins) {
  if (coins >= 1000000) return '${(coins / 1000000).toStringAsFixed(2)}M';
  if (coins >= 1000) return '${(coins / 1000).toStringAsFixed(2)}K';
  return fmtIndian(coins);
}
