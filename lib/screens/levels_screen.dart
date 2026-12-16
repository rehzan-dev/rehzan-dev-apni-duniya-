import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../data/demo_data.dart';

/// Level: Wealth / Charm tabs, user card and the Privileges table
/// (level band -> medal label 10..100).
/// v2.0.0 (client) — BOTH tabs clearly show their values: big star
/// badge + "Wealth"/"Charm" label + level + progress bar + the
/// quantity needed for the next level. Wealth (sending) dark green,
/// Charm (receiving) light pink. Golden styling throughout.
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
    // BOTH Wealth and Charm show level + label + the quantity needed
    // for the next level. Threshold quantities are demo/sample until
    // the client confirms the exact numbers he said he would tell.
    final label = _wealth ? 'Wealth' : 'Charm';
    final nextLevel = level >= 100 ? 100 : level + 1;
    final needQty = (_wealth ? 53990 : 53988) * nextLevel;
    final progress = (level / 100).clamp(0, 1).toDouble();
    // Wealth dark green, Charm light pink (client rule).
    final accent = _wealth ? const Color(0xFF2E7D32) : const Color(0xFFF06292);
    return GradientScaffold(
      title: 'Apni Duniya',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Tabs — golden container; selected Wealth dark green
        // gradient / Charm light pink gradient.
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: AppColors.goldCardBorder(),
            boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Row(children: [
            Expanded(child: _tab('Wealth', true)),
            Expanded(child: _tab('Charm', false)),
          ]),
        ),
        const SizedBox(height: 14),
        // User card — thick golden border.
        GoldCard(
          padding: const EdgeInsets.all(16),
          // Top-1 background effect (Hoby bank_top1 SVGA, staged).
          child: Stack(children: [
            const Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaBankTop1, size: 120, fallbackIcon: null)),
            Column(children: [
              Row(children: [
                UserAvatar(user: me, size: 56, showFrame: true, frameAsset: state.equippedFrameAsset),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(me.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Colors.black)),
                  const SizedBox(height: 5),
                  // Big star badge (no "Lv.") + label + level —
                  // shown on BOTH Wealth and Charm tabs.
                  Row(children: [
                    Transform.scale(
                      scale: 1.25,
                      child: StarLevelBadge(level: level, wealth: _wealth),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: Text('$label Level $level',
                          style: TextStyle(color: accent, fontSize: 16, fontWeight: FontWeight.w900),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    level >= 100
                        ? 'Maximum level reached'
                        : 'Need ${fmtMoney(needQty)} ${_wealth ? 'coins sent' : 'coins received'} to reach Lv.$nextLevel',
                    style: const TextStyle(color: Color(0xFF555555), fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ])),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Text('Level $level', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Colors.black)),
                const Spacer(),
                Text('${(progress * 100).toStringAsFixed(3)}%', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(width: 8),
                Text('Level $nextLevel', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Colors.black)),
              ]),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: progress == 0 ? 0.0002 : progress,
                backgroundColor: accent.withValues(alpha: 0.15),
                color: accent,
                minHeight: 8,
                borderRadius: BorderRadius.circular(5),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 18),
        const Row(children: [
          Expanded(child: Divider(color: AppColors.goldBorderLight, thickness: 1.6)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text('Privileges', style: TextStyle(color: AppColors.goldDeep, fontWeight: FontWeight.w900, fontSize: 16)),
          ),
          Expanded(child: Divider(color: AppColors.goldBorderLight, thickness: 1.6)),
        ]),
        const SizedBox(height: 10),
        // Privileges table — golden border + golden header.
        GoldCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(
                gradient: AppColors.goldPillGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: const Row(children: [
                Expanded(child: Text('Level', textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900))),
                Expanded(child: Text('Label', textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900))),
              ]),
            ),
            ...levelBands.map((b) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.goldBorderLight.withValues(alpha: 0.55)))),
                  child: Row(children: [
                    Expanded(child: Text(b.$1, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black))),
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
        decoration: BoxDecoration(
          gradient: selected
              ? (wealth
                  ? const LinearGradient(colors: [Color(0xFF43A047), Color(0xFF1B5E20)])
                  : const LinearGradient(colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)]))
              : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          AssetIcon(asset: wealth ? 'assets/generated/icon_wealth.webp' : 'assets/generated/icon_charm.webp',
              size: 26, fallback: wealth ? Icons.workspace_premium : Icons.favorite),
          const SizedBox(width: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                // Wealth selected: white on dark green. Charm
                // selected: dark pink/black on light pink.
                color: selected ? (wealth ? Colors.white : const Color(0xFF880E4F)) : AppColors.textMuted,
              )),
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
