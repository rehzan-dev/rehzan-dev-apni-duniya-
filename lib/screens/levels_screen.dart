import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../data/demo_data.dart';

/// Level (demo §6.6): Wealth / Charm tabs, user Exp card and the
/// Privileges table (level band -> medal label 10..100).
/// v1.8.0 — Wealth is DARKER (deep purple), Charm is LIGHTER (pink),
/// clearly different from each other.
class LevelsScreen extends StatefulWidget {
  final bool initialWealth;
  const LevelsScreen({super.key, this.initialWealth = true});
  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  late bool _wealth = widget.initialWealth;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    final level = _wealth ? me.wealthLevel : me.charmLevel;
    // v1.9.0 — BOTH Wealth and Charm show level + label + the
    // quantity needed for the next level (client: Charm was missing).
    // Threshold quantities are demo/sample until the client confirms
    // the exact numbers he said he would tell.
    final label = _wealth ? 'Wealth' : 'Charm';
    final nextLevel = level >= 100 ? 100 : level + 1;
    final needQty = (_wealth ? 53990 : 53988) * nextLevel;
    final progress = (level / 100).clamp(0, 1).toDouble();
    // v1.8.0 — Wealth darker (deep purple), Charm lighter (pink).
    final accent = _wealth ? AppColors.deepPurple : AppColors.pink;
    return GradientScaffold(
      title: 'Apni Duniya',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Tabs
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.pink.withValues(alpha: 0.4))),
          child: Row(children: [
            Expanded(child: _tab('Wealth', true)),
            Expanded(child: _tab('Charm', false)),
          ]),
        ),
        const SizedBox(height: 14),
        // User card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
          // Top-1 background effect (Hoby bank_top1 SVGA, staged).
          child: Stack(children: [
            const Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaBankTop1, size: 120, fallbackIcon: null)),
            Column(children: [
            Row(children: [
              UserAvatar(user: me, size: 56, showFrame: true, frameAsset: state.equippedFrameAsset),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.pink)),
                const SizedBox(height: 3),
                Text('$label Lv.$level', style: TextStyle(color: accent, fontSize: 13, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(level >= 100 ? 'Maximum level reached' : 'Need ${fmtMoney(needQty)} ${_wealth ? 'coins sent' : 'coins received'} to reach Lv.$nextLevel',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              ])),
              LevelChip(level: level),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Text('Lv$level', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              const Spacer(),
              Text('${(progress * 100).toStringAsFixed(3)}%', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progress == 0 ? 0.0002 : progress, backgroundColor: accent.withValues(alpha: 0.15), color: accent, minHeight: 7, borderRadius: BorderRadius.circular(5)),
            ]),
          ]),
        ),
        const SizedBox(height: 18),
        const Row(children: [
          Expanded(child: Divider()),
          Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('Privileges', style: TextStyle(color: AppColors.pink, fontWeight: FontWeight.w800, fontSize: 16))),
          Expanded(child: Divider()),
        ]),
        const SizedBox(height: 10),
        // Privileges table
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.pink.withValues(alpha: 0.35))),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
              child: const Row(children: [
                Expanded(child: Text('Level', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                Expanded(child: Text('Label', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
              ]),
            ),
            ...levelBands.map((b) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF3E5F5)))),
                  child: Row(children: [
                    Expanded(child: Text(b.$1, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
                    Expanded(child: Center(child: _medal(b.$2))),
                  ]),
                )),
          ]),
        ),
        const SizedBox(height: 12),
        const Center(child: Text('Level quantities are sample values — final numbers to be confirmed.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
      ]),
    );
  }

  Widget _tab(String label, bool wealth) {
    final selected = _wealth == wealth;
    return InkWell(
      onTap: () => setState(() => _wealth = wealth),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(gradient: selected ? (wealth ? const LinearGradient(colors: [Color(0xFF472AB5), Color(0xFF6750A4)]) : AppColors.pinkGradient) : null, borderRadius: BorderRadius.circular(22)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          AssetIcon(asset: wealth ? 'assets/generated/icon_wealth.webp' : 'assets/generated/icon_charm.webp',
              size: 26, fallback: wealth ? Icons.workspace_premium : Icons.favorite),
          const SizedBox(width: 6),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.textMuted)),
        ]),
      ),
    );
  }

  Widget _medal(int value) {
    final colors = switch (value) {
      10 => const [Color(0xFF4DB6AC), Color(0xFF00897B)],
      20 => const [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      30 => const [Color(0xFFBA68C8), Color(0xFF8E24AA)],
      40 => const [Color(0xFFF06292), Color(0xFFD81B60)],
      50 => const [Color(0xFFFFB74D), Color(0xFFF57C00)],
      60 => const [Color(0xFF9575CD), Color(0xFF5E35B1)],
      70 => const [Color(0xFFF48FB1), Color(0xFFC2185B)],
      80 => const [Color(0xFFFF8A65), Color(0xFFE64A19)],
      90 => const [Color(0xFF64B5F6), Color(0xFF1976D2)],
      _ => const [Color(0xFFFFD54F), Color(0xFFFF8F00)],
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(gradient: LinearGradient(colors: colors), borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.military_tech, color: Colors.white, size: 15),
        const SizedBox(width: 4),
        Text('$value', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      ]),
    );
  }
}
