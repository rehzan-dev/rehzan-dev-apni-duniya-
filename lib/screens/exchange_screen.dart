import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';

/// Exchange & Redeem matched to 13-withdraw.webp: Points Balance diamond hero card,
/// Amount input, "1 USD = 280 PKR" ribbon, Payout Method cards (Mobile Wallet / E-Wallet /
/// Bank Transfer) for Withdraw, plus Points <-> Coins live Exchange mode.
class ExchangeScreen extends StatefulWidget {
  const ExchangeScreen({super.key});
  @override
  State<ExchangeScreen> createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends State<ExchangeScreen> {
  bool _withdrawMode = true;
  bool _fromDiamonds = true;
  String _payoutMethod = 'Mobile Wallet';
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
    final available = _withdrawMode ? state.diamonds : (_fromDiamonds ? state.diamonds : state.coins);
    final usdApprox = (state.diamonds / 280.0).toStringAsFixed(2);

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Voice-Chat Rewards'),
              // Mode toggle: Withdraw (13-withdraw.webp) vs Exchange (130 Pts = 100 Coins)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGlassGradient,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.gold.withOpacity(0.75)),
                  ),
                  child: Row(children: [
                    Expanded(child: _topToggle('Redeem / Withdraw', true)),
                    Expanded(child: _topToggle('Exchange Coins', false)),
                  ]),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  children: [
                    // Hero Points Balance Card matching 13-withdraw.webp
                    RoyalCard(
                      gradient: AppColors.cardBlueGradient,
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                        Row(children: [
                          const GlossyIcon(icon: Icons.diamond_rounded, size: 58, gradient: AppColors.blueGradient),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('Points Balance', style: TextStyle(color: AppColors.goldLight, fontSize: 13, fontWeight: FontWeight.w700)),
                              Text(fmtMoney(state.diamonds), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                              Text('≈ \$$usdApprox USD  •  Coins: ${fmtMoney(state.coins)}', style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        Row(children: [
                          const Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 16),
                          const SizedBox(width: 6),
                          Text(_withdrawMode ? 'Amount to Redeem' : 'Amount to Exchange', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 13)),
                          const Spacer(),
                          InkWell(
                            onTap: () => setState(() => _ctrl.text = '$available'),
                            child: const Text('MAX', style: TextStyle(color: AppColors.goldBright, fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _ctrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: _withdrawMode ? 'Enter amount in points' : 'Enter amount (e.g. 500)',
                            prefixIcon: const Icon(Icons.monetization_on_rounded),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: RoyalRibbon(
                        text: _withdrawMode ? '1 USD = 280 PKR' : (_fromDiamonds ? '130 Points = 100 Coins' : '100 Coins = 130 Points'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_withdrawMode) ...[
                      const Center(child: Text('Payout Method', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16))),
                      const SizedBox(height: 10),
                      _payoutTile('Mobile Wallet', 'JazzCash / EasyPaisa', Icons.account_balance_wallet_rounded),
                      _payoutTile('E-Wallet', 'SadaPay / NayaPay', Icons.credit_card_rounded),
                      _payoutTile('Bank Transfer', 'Direct IBAN Transfer', Icons.account_balance_rounded),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: GoldButton(
                          label: 'Redeem Now',
                          onPressed: () {
                            final err = state.withdraw(_amount, _payoutMethod);
                            showToast(context, err ?? 'Withdrawal request sent for admin approval');
                            if (err == null) setState(() => _ctrl.clear());
                          },
                        ),
                      ),
                    ] else ...[
                      Row(children: [
                        Expanded(child: _dirPill(true, 'Points → Coins')),
                        const SizedBox(width: 10),
                        Expanded(child: _dirPill(false, 'Coins → Points')),
                      ]),
                      const SizedBox(height: 12),
                      RoyalCard(
                        child: Row(children: [
                          Expanded(child: _preview('Will Exchange', _amount, _fromDiamonds ? 'Points' : 'Coins')),
                          const Icon(Icons.arrow_forward_rounded, color: AppColors.goldBright, size: 26),
                          Expanded(child: _preview('You Will Get', _converted(_amount), _fromDiamonds ? 'Coins' : 'Points')),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: GoldButton(
                          label: 'Exchange Now',
                          icon: Icons.swap_horiz_rounded,
                          onPressed: () {
                            final err = _fromDiamonds ? state.exchangeDiamondsToCoins(_amount) : state.exchangeCoinsToDiamonds(_amount);
                            showToast(context, err ?? 'Exchange completed successfully.');
                            if (err == null) setState(() => _ctrl.clear());
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topToggle(String label, bool withdraw) {
    final active = _withdrawMode == withdraw;
    return InkWell(
      onTap: () => setState(() => _withdrawMode = withdraw),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: active ? AppColors.pinkGradient : null,
          borderRadius: BorderRadius.circular(18),
          border: active ? Border.all(color: AppColors.goldLight) : null,
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(color: active ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.w800, fontSize: 12.5)),
      ),
    );
  }

  Widget _payoutTile(String name, String sub, IconData icon) {
    final selected = _payoutMethod == name;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: selected ? const LinearGradient(colors: [Color(0xFFE7ECFF), Color(0xFFC9D5FF)]) : const LinearGradient(colors: [Color(0xD9D4DDFF), Color(0xCCAEBDF0)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? AppColors.goldBright : AppColors.gold.withOpacity(0.7), width: selected ? 2.4 : 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _payoutMethod = name),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              GlossyIcon(icon: icon, size: 42, gradient: AppColors.blueGradient),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: const TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 15)),
                  Text(sub, style: const TextStyle(color: Color(0xFF4A3B7A), fontSize: 11.5, fontWeight: FontWeight.w600)),
                ]),
              ),
              if (selected)
                const GlossyIcon(icon: Icons.check_rounded, size: 28, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _dirPill(bool diamonds, String label) {
    final active = _fromDiamonds == diamonds;
    return InkWell(
      onTap: () => setState(() {
        _fromDiamonds = diamonds;
        _ctrl.clear();
      }),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: active ? AppColors.pinkGradient : AppColors.cardGlassGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: active ? AppColors.goldLight : AppColors.gold.withOpacity(0.5)),
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      ),
    );
  }

  Widget _preview(String label, int val, String unit) => Column(children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 4),
        Text(fmtMoney(val), style: const TextStyle(color: AppColors.goldLight, fontSize: 22, fontWeight: FontWeight.w900)),
        Text(unit, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]);
}
