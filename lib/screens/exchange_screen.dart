import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Exchange (demo §6.2.1): 130 Diamonds = 100 Coins, floored.
/// v1.8.0 — the currency is called Diamonds everywhere (was Points).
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

  int _converted(int amount) => _fromDiamonds ? (amount * 100 / 130).floor() : (amount * 130 / 100).floor();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final available = _fromDiamonds ? state.diamonds : state.coins;
    final get = _converted(_amount);
    return GradientScaffold(
      title: 'Exchange',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Balance cards
        Row(children: [
          Expanded(child: _balanceCard(Icons.diamond, AppColors.skyBlue, 'My Diamonds', fmtMoney(state.diamonds))),
          const SizedBox(width: 10),
          Expanded(child: _balanceCard(Icons.monetization_on, AppColors.goldDark, 'Coins Balance', fmtMoney(state.coins))),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
          child: const Column(children: [
            Icon(Icons.swap_horiz, color: AppColors.deepPurple, size: 30),
            SizedBox(height: 4),
            Text('Exchange', style: TextStyle(color: AppColors.textDark, fontSize: 19, fontWeight: FontWeight.w800)),
            Text('Convert Diamonds to Coins or Coins to Diamonds', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 14),
        // Mode toggle
        Row(children: [
          Expanded(child: _modeButton(true, Icons.diamond, 'Diamonds → Coins')),
          const SizedBox(width: 10),
          Expanded(child: _modeButton(false, Icons.monetization_on, 'Coins → Diamonds')),
        ]),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(_fromDiamonds ? Icons.diamond : Icons.monetization_on, color: _fromDiamonds ? AppColors.skyBlue : AppColors.goldDark),
                const SizedBox(width: 8),
                Text(_fromDiamonds ? 'My Diamonds' : 'Coins Balance', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const Spacer(),
                Text(fmtMoney(available), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.goldDark)),
              ]),
              const Text('(Available)', style: TextStyle(color: AppColors.pink, fontSize: 11.5)),
              const SizedBox(height: 12),
              const Text('Enter Amount You Want to Exchange', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(hintText: 'e.g. 50', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                GoldButton(label: 'Max', compact: true, onPressed: () => setState(() => _ctrl.text = '$available')),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _previewBox(_fromDiamonds ? Icons.diamond : Icons.monetization_on, 'Will Exchange', _amount, _fromDiamonds ? '(Diamonds)' : '(Coins)')),
                const Icon(Icons.arrow_forward, color: AppColors.pink),
                Expanded(child: _previewBox(_fromDiamonds ? Icons.monetization_on : Icons.diamond, 'You Will Get', get, _fromDiamonds ? '(Coins)' : '(Diamonds)')),
              ]),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: GoldButton(label: 'Exchange Now', icon: Icons.swap_horiz, onPressed: () {
                  final err = _fromDiamonds ? state.exchangeDiamondsToCoins(_amount) : state.exchangeCoinsToDiamonds(_amount);
                  showToast(context, err ?? 'Exchange completed successfully.');
                  if (err == null) setState(() => _ctrl.clear());
                }),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.5))),
          child: Row(children: [
            const Icon(Icons.info, color: AppColors.skyBlue, size: 18),
            const SizedBox(width: 8),
            Text(_fromDiamonds ? 'Exchange Rate:  130 Diamonds = 100 Coins' : 'Exchange Rate:  100 Coins = 130 Diamonds',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }

  Widget _balanceCard(IconData icon, Color color, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.45))),
      child: Row(children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.goldDark)),
        ]),
      ]),
    );
  }

  Widget _modeButton(bool diamonds, IconData icon, String label) {
    final selected = _fromDiamonds == diamonds;
    return InkWell(
      onTap: () => setState(() {
        _fromDiamonds = diamonds;
        _ctrl.clear();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? Colors.transparent : AppColors.purple.withValues(alpha: 0.25)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 17, color: selected ? Colors.white : AppColors.purple),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: selected ? Colors.white : AppColors.textDark)),
        ]),
      ),
    );
  }

  Widget _previewBox(IconData icon, String label, int value, String unit) {
    return Column(children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      const SizedBox(height: 6),
      Icon(icon, color: AppColors.skyBlue, size: 26),
      const SizedBox(height: 4),
      Text(fmtMoney(value), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19, color: AppColors.goldDark)),
      Text(unit, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ]);
  }
}
