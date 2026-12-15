import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/popups.dart';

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
    final state = context.watch<AppState>();
    final me = state.currentUser;
    final people = [...state.users, if (me != null) me];
    // Demo sending/receiving amounts derived from existing demo points
    // (sample data — real amounts come from the backend later).
    int amount(AppUser u) {
      final base = _wealth ? u.points * 137 : u.points * 91;
      return switch (_period) { 0 => base ~/ 7, 2 => base * 4, _ => base };
    }
    people.sort((a, b) => amount(b).compareTo(amount(a)));
    final top3 = people.take(3).toList();
    final rest = people.skip(3).toList();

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
        // Podium: Top 2 | Top 1 | Top 3
        if (top3.length == 3)
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: _podium(top3[1], 2, amount(top3[1]), 74)),
            Expanded(child: _podium(top3[0], 1, amount(top3[0]), 104)),
            Expanded(child: _podium(top3[2], 3, amount(top3[2]), 60)),
          ]),
        const SizedBox(height: 14),
        for (var i = 0; i < rest.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(width: 26, child: Text('${i + 4}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldDark))),
                UserAvatar(user: rest[i], size: 42),
              ]),
              title: Text(rest[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('ID: ${rest[i].id} · ${_wealth ? 'Wealth' : 'Charm'} Lv.${_wealth ? rest[i].wealthLevel : rest[i].charmLevel}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                AssetIcon(
                  asset: _wealth ? 'assets/generated/icon_coins.webp' : 'assets/generated/icon_charm.webp',
                  size: 22, fallback: Icons.monetization_on),
                const SizedBox(width: 4),
                Text(formatCount(amount(rest[i])),
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldDark)),
              ]),
              onTap: () => showUserProfileCard(context, rest[i]),
            ),
          ),
        const SizedBox(height: 6),
        const Text('Sample ranking data — real sending totals will come from the server.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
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

  Widget _podium(AppUser user, int rank, int amount, double height) {
    final medal = [AppColors.goldDark, const Color(0xFF9E9E9E), const Color(0xFF8D6E63)][rank - 1];
    return Column(children: [
      if (rank == 1)
        const AssetIcon(asset: 'assets/generated/icon_vip_crown.webp', size: 38, fallback: Icons.workspace_premium),
      InkWell(
        onTap: () => showUserProfileCard(context, user),
        child: UserAvatar(user: user, size: rank == 1 ? 68 : 54, showFrame: true),
      ),
      const SizedBox(height: 5),
      Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 16, fallback: Icons.monetization_on),
        const SizedBox(width: 3),
        Text(formatCount(amount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.goldDark)),
      ]),
      const SizedBox(height: 6),
      Container(
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [medal.withValues(alpha: 0.85), medal]),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          border: Border.all(color: AppColors.gold, width: 1.6),
        ),
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 8),
        child: Text('Top $rank', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15,
            shadows: [Shadow(color: Colors.black38, blurRadius: 3)])),
      ),
    ]);
  }
}
