import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Wealth / Charm rankings (v1.9.0, client 2026-12-13): the Popular
/// "Wealth" tile opens THIS — top senders Top 1/2/3 in ranking order —
/// not My Wallet. Layout follows the client's Basic-rankings reference
/// (Wealth/Charm tabs, Daily/Weekly/Monthly, gold podium + list).
/// Amounts are demo/sample until the backend tracks real sending.
class RankingsScreen extends StatefulWidget {
  final bool initialWealth;
  const RankingsScreen({super.key, this.initialWealth = true});
  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  late bool _wealth = widget.initialWealth;
  int _period = 1; // 0 Daily, 1 Weekly, 2 Monthly

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: _wealth ? 'Wealth Rankings' : 'Charm Rankings',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Wealth / Charm tabs — Wealth dark/strong, Charm light.
        Row(children: [
          Expanded(child: _tab('Wealth', 'assets/generated/icon_wealth.webp', true)),
          const SizedBox(width: 10),
          Expanded(child: _tab('Charm', 'assets/generated/icon_charm.webp', false)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (var i = 0; i < 3; i++) ...[
            Expanded(child: _periodChip(['Daily', 'Weekly', 'Monthly'][i], i)),
            if (i < 2) const SizedBox(width: 8),
          ],
        ]),
        const SizedBox(height: 16),
        Text(_wealth ? 'Top Senders' : 'Top Receivers',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        const Text('No verified rankings available yet.',style: TextStyle(color:AppColors.textMuted)),
      ]),
    );
  }
  Widget _tab(String label, String asset, bool wealth) {
    final selected = _wealth == wealth;
    return InkWell(
      onTap: () => setState(() => _wealth = wealth),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: selected
              ? (wealth
                  ? const LinearGradient(colors: [Color(0xFF472AB5), Color(0xFF6750A4)])
                  : const LinearGradient(colors: [Color(0xFFFFC7DD), Color(0xFFFFE3EE)]))
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold, width: selected ? 2 : 1.2),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          AssetIcon(asset: asset, size: 30, fallback: wealth ? Icons.workspace_premium : Icons.favorite),
          const SizedBox(width: 7),
          Text(label, style: TextStyle(
            fontWeight: FontWeight.w900, fontSize: 15,
            color: selected && wealth ? Colors.white : AppColors.textDark)),
        ]),
      ),
    );
  }

  Widget _periodChip(String label, int i) {
    final selected = _period == i;
    return InkWell(
      onTap: () => setState(() => _period = i),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.goldGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold),
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13,
            color: selected ? AppColors.goldText : AppColors.textMuted)),
      ),
    );
  }

}
