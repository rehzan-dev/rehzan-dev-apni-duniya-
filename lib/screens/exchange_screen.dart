import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Exchange (v2.1.0, client point 22): Coins Balance FIRST, then
/// My Diamonds. Golden icons and golden borders on every table/card.
/// Rate: 130 Diamonds = 100 Coins (floored both ways). Conversion is
/// real: balance is checked in AppState, a ledger entry is written,
/// and an insufficient balance shows an honest error — nothing moves.
class ExchangeScreen extends StatefulWidget {
  const ExchangeScreen({super.key});
  @override
  State<ExchangeScreen> createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends State<ExchangeScreen> {
  bool _fromDiamonds = true;
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int get _amount => int.tryParse(_ctrl.text.trim()) ?? 0;

  int _converted(int amount) => _fromDiamonds
      ? (amount * 100 / 130).floor()
      : (amount * 130 / 100).floor();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final available = _fromDiamonds ? state.diamonds : state.coins;
    final get = _converted(_amount);
    final insufficient = _amount > available;
    return GradientScaffold(
      title: 'Exchange',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Point 22 order: Coins Balance first, then My Diamonds.
        Row(children: [
          Expanded(
              child: _balanceCard('assets/generated/icon_coins.webp',
                  Icons.monetization_on, 'Coins Balance', fmtMoney(state.coins))),
          const SizedBox(width: 10),
          Expanded(
              child: _balanceCard('assets/generated/icon_diamond.webp',
                  Icons.diamond, 'My Diamonds', fmtMoney(state.diamonds))),
        ]),
        const SizedBox(height: 14),
        const GoldCard(
          padding: EdgeInsets.all(16),
          child: Column(children: [
            GlossyIcon(
                icon: Icons.swap_horiz,
                size: 52,
                gradient: AppColors.goldGradient,
                color: AppColors.goldText),
            SizedBox(height: 6),
            Text('Exchange',
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 19,
                    fontWeight: FontWeight.w800)),
            Text('Convert Diamonds to Coins or Coins to Diamonds',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: _modeButton(true, 'assets/generated/icon_diamond.webp',
                  Icons.diamond, 'Diamonds → Coins')),
          const SizedBox(width: 10),
          Expanded(
              child: _modeButton(false, 'assets/generated/icon_coins.webp',
                  Icons.monetization_on, 'Coins → Diamonds')),
        ]),
        const SizedBox(height: 14),
        GoldCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              AssetIcon(
                  asset: _fromDiamonds
                      ? 'assets/generated/icon_diamond.webp'
                      : 'assets/generated/icon_coins.webp',
                  size: 34,
                  fallback:
                      _fromDiamonds ? Icons.diamond : Icons.monetization_on),
              const SizedBox(width: 8),
              Text(_fromDiamonds ? 'My Diamonds' : 'Coins Balance',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
              const Spacer(),
              Text(fmtMoney(available),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: AppColors.goldDark)),
            ]),
            const Text('(Available)',
                style: TextStyle(color: AppColors.pink, fontSize: 11.5)),
            const SizedBox(height: 12),
            const Text('Enter Amount You Want to Exchange',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'e.g. 130',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: AppColors.goldBorder)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: AppColors.goldBorder, width: 1.6)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: AppColors.goldDeep, width: 2)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GoldButton(
                  label: 'Max',
                  compact: true,
                  onPressed: () =>
                      setState(() => _ctrl.text = '$available')),
            ]),
            if (insufficient) ...[
              const SizedBox(height: 8),
              Text(
                  'Insufficient balance — you have ${fmtMoney(available)} '
                  '${_fromDiamonds ? 'diamonds' : 'coins'} available.',
                  style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.creamBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldBorder, width: 1.6),
              ),
              child: Row(children: [
                Expanded(
                    child: _previewBox(
                        _fromDiamonds
                            ? 'assets/generated/icon_diamond.webp'
                            : 'assets/generated/icon_coins.webp',
                        _fromDiamonds ? Icons.diamond : Icons.monetization_on,
                        'Will Exchange',
                        _amount,
                        _fromDiamonds ? '(Diamonds)' : '(Coins)')),
                const GlossyIcon(
                    icon: Icons.arrow_forward,
                    size: 36,
                    gradient: AppColors.goldGradient,
                    color: AppColors.goldText),
                Expanded(
                    child: _previewBox(
                        _fromDiamonds
                            ? 'assets/generated/icon_coins.webp'
                            : 'assets/generated/icon_diamond.webp',
                        _fromDiamonds ? Icons.monetization_on : Icons.diamond,
                        'You Will Get',
                        get,
                        _fromDiamonds ? '(Coins)' : '(Diamonds)')),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: GoldButton(
                  label: 'Exchange Now',
                  icon: Icons.swap_horiz,
                  onPressed: () {
                    // Real conversion: AppState checks the balance,
                    // moves both currencies and writes the ledger
                    // entry. An error string means nothing moved.
                    final err = _fromDiamonds
                        ? state.exchangeDiamondsToCoins(_amount)
                        : state.exchangeCoinsToDiamonds(_amount);
                    if (err != null) {
                      showToast(context, err);
                      return;
                    }
                    showToast(context,
                        'Exchanged ${fmtMoney(_amount)} ${_fromDiamonds ? 'diamonds' : 'coins'} '
                        'for ${fmtMoney(get)} ${_fromDiamonds ? 'coins' : 'diamonds'}.');
                    setState(() => _ctrl.clear());
                  }),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        GoldCard(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            const GlossyIcon(
                icon: Icons.info,
                size: 34,
                gradient: AppColors.goldGradient,
                color: AppColors.goldText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                  _fromDiamonds
                      ? 'Exchange Rate:  130 Diamonds = 100 Coins'
                      : 'Exchange Rate:  100 Coins = 130 Diamonds',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _balanceCard(String asset, IconData icon, String label, String value) {
    return GoldCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        AssetIcon(asset: asset, size: 40, fallback: icon),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: AppColors.goldDark)),
          ]),
        ),
      ]),
    );
  }

  Widget _modeButton(bool diamonds, String asset, IconData icon, String label) {
    final selected = _fromDiamonds == diamonds;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() {
        _fromDiamonds = diamonds;
        _ctrl.clear();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.goldGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? AppColors.goldDeep : AppColors.goldBorder,
              width: selected ? 2.2 : 1.6),
          boxShadow: [
            BoxShadow(
                color: AppColors.goldBorder.withValues(alpha: 0.2),
                blurRadius: 6,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          AssetIcon(asset: asset, size: 26, fallback: icon),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: selected
                        ? AppColors.goldText
                        : AppColors.textDark)),
          ),
        ]),
      ),
    );
  }

  Widget _previewBox(
      String asset, IconData icon, String label, int value, String unit) {
    return Column(children: [
      Text(label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      const SizedBox(height: 6),
      AssetIcon(asset: asset, size: 38, fallback: icon),
      const SizedBox(height: 4),
      Text(fmtMoney(value),
          style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 19,
              color: AppColors.goldDark)),
      Text(unit,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ]);
  }
}
