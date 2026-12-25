import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../data/demo_data.dart';
import '../data/levels.dart';

/// Level: Wealth / Charm tabs, user card and the Privileges table
/// (level band -> medal label 10..100).
/// v2.1.0 points 15–17 (client):
///  * Wealth tab → the WHOLE lower sheet/table is DARK (dark green /
///    gold); Charm tab → the whole lower sheet/table is LIGHT
///    (light pink). Switching tabs recolours progress card,
///    privileges header, rows and text — not just the tab pill.
///  * Header: DP + name + ID number + copy button (copy works,
///    toast shown). Wealth shows the small Sending badge, Charm
///    shows the small Receiving badge (SmallLevelBadge, Hoby size —
///    the old big pills are gone).
///  * Exact coins still needed to the next level are written
///    clearly, computed from the recorded coins sent/received
///    (gift records) against the existing per-level threshold
///    constants; progress % is that same ratio, so the numbers
///    always agree with each other.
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

    final label = _wealth ? 'Wealth' : 'Charm';
    final kind = _wealth ? 'Sending' : 'Receiving';

    final currentCoins = _wealth
        ? state.totalCoinsSent
        : state.totalCoinsReceived;
    final level = _wealth ? state.wealthLevel : state.charmLevel;
    final nextLevel = level >= 100 ? 100 : level + 1;
    final nextThreshold = sendingLevelThresholds[nextLevel];
    final previous = sendingLevelThresholds[level];
    final needQty = level == 100 ? 0 : nextThreshold - currentCoins;
    final progress = level == 100
        ? 1.0
        : ((currentCoins - previous) / (nextThreshold - previous))
              .clamp(0.0, 1.0)
              .toDouble();

    // ---- Lower-sheet palette: Wealth DARK, Charm LIGHT (point 15).
    final sheetGradient = _wealth
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B4332), Color(0xFF123524), Color(0xFF0B2417)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF5F8), Color(0xFFFCE4EC), Color(0xFFF8E1EC)],
          );
    final cardColor = _wealth ? const Color(0xFF1E4D33) : Colors.white;
    final titleColor = _wealth ? Colors.white : const Color(0xFF880E4F);
    final bodyColor = _wealth
        ? const Color(0xFFE8F5E9)
        : const Color(0xFF4A2436);
    final mutedColor = _wealth
        ? const Color(0xFFA5D6A7)
        : const Color(0xFFAD6B84);
    final accent = _wealth ? const Color(0xFFFFD54F) : const Color(0xFFF06292);
    final rowAlt = _wealth
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFF06292).withValues(alpha: 0.07);
    final rowDivider = _wealth
        ? AppColors.goldBorder.withValues(alpha: 0.35)
        : const Color(0xFFF48FB1).withValues(alpha: 0.45);
    final headerGradient = _wealth
        ? AppColors.goldPillGradient
        : const LinearGradient(colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)]);
    final headerText = _wealth ? Colors.black : const Color(0xFF880E4F);

    return GradientScaffold(
      title: 'Apni Duniya',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tabs — golden container; selected Wealth dark green
          // gradient / Charm light pink gradient.
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: AppColors.goldCardBorder(),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldBorder.withValues(alpha: 0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(child: _tab('Wealth', true)),
                Expanded(child: _tab('Charm', false)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Lower sheet — the ENTIRE section below the tabs changes
          // colour with the tab (point 15): dark for Wealth/Sending,
          // light for Charm/Receiving.
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: sheetGradient,
              borderRadius: BorderRadius.circular(22),
              border: AppColors.goldCardBorder(width: 2.5),
              boxShadow: [
                BoxShadow(
                  color:
                      (_wealth
                              ? const Color(0xFF1B5E20)
                              : const Color(0xFFF48FB1))
                          .withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header / progress card (point 16): DP + name + ID +
                // copy, small Sending/Receiving badge, exact need.
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: AppColors.goldCardBorder(),
                  ),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: Opacity(
                          opacity: 0.09,
                          child: SvgaAnim(
                            asset: AnimCatalog.svgaBankTop1,
                            size: 120,
                            fallbackIcon: null,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Row(
                            children: [
                              UserAvatar(
                                user: me,
                                size: 56,
                                showFrame: true,
                                frameAsset: state.equippedFrameAsset,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            me.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 17,
                                              color: titleColor,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (me.verified) ...[
                                          const SizedBox(width: 5),
                                          Icon(
                                            Icons.verified,
                                            color: accent,
                                            size: 17,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    // ID number + copy button — whole row is the
                                    // tap target, copy really copies + toast.
                                    InkWell(
                                      onTap: () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: me.id),
                                        );
                                        if (context.mounted) {
                                          showToast(
                                            context,
                                            'ID copied: ${me.id}',
                                          );
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 3,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'ID: ${me.id}',
                                              style: TextStyle(
                                                color: mutedColor,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                gradient:
                                                    AppColors.goldGradient,
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                              ),
                                              child: const Icon(
                                                Icons.copy,
                                                size: 13,
                                                color: AppColors.goldText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    // Small badge only (point 17): Wealth →
                                    // Sending, Charm → Receiving.
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        SmallLevelBadge(
                                          level: level,
                                          sending: _wealth,
                                        ),
                                        Text(
                                          '$label · $kind Level $level',
                                          style: TextStyle(
                                            color: accent,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Exact need, written clearly (point 16).
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              level >= 100
                                  ? 'Maximum level reached'
                                  : 'Need ${fmtMoney(needQty)} coins ${_wealth ? 'sent' : 'received'} to reach Lv.$nextLevel',
                              style: TextStyle(
                                color: bodyColor,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${fmtMoney(currentCoins)} coins ${_wealth ? 'sent' : 'received'} so far'
                              '${level >= 100 ? '' : ' · Lv.$nextLevel at ${fmtMoney(nextThreshold)} coins'}',
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                'Level $level',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                  color: bodyColor,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${(progress * 100).toStringAsFixed(2)}%',
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (level < 100)
                                Text(
                                  'Level $nextLevel',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                    color: bodyColor,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: accent.withValues(
                              alpha: _wealth ? 0.25 : 0.18,
                            ),
                            color: accent,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: Divider(color: rowDivider, thickness: 1.6)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'Privileges',
                        style: TextStyle(
                          color: _wealth
                              ? const Color(0xFFFFD54F)
                              : AppColors.goldDeep,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: rowDivider, thickness: 1.6)),
                  ],
                ),
                const SizedBox(height: 10),
                // Privileges table — colours follow the tab (point 15);
                // the band the user is currently in is highlighted.
                Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: AppColors.goldCardBorder(),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(gradient: headerGradient),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Level',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: headerText,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Label',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: headerText,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...levelBands.asMap().entries.map((entry) {
                          final b = entry.value;
                          final parts = b.$1.split('-');
                          final lo = int.tryParse(parts.first) ?? 0;
                          final hi = int.tryParse(parts.last) ?? 0;
                          final isCurrent = level >= lo && level <= hi;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isCurrent
                                  ? accent.withValues(
                                      alpha: _wealth ? 0.22 : 0.16,
                                    )
                                  : (entry.key.isOdd
                                        ? rowAlt
                                        : Colors.transparent),
                              border: Border(
                                bottom: BorderSide(color: rowDivider),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        b.$1,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: isCurrent ? accent : bodyColor,
                                        ),
                                      ),
                                      if (isCurrent) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: AppColors.goldGradient,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Text(
                                            'You',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.goldText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Expanded(child: Center(child: _medal(b.$2))),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: GoldPillButton(
                    label: 'Copy Table',
                    onPressed: () async {
                      final buf = StringBuffer(
                        'Apni Duniya $label ($kind) Level Table\n',
                      );
                      for (var l = 1; l <= 100; l++) {
                        buf.writeln(
                          'Level $l: ${fmtMoney(sendingLevelThresholds[l])} coins',
                        );
                      }
                      await Clipboard.setData(
                        ClipboardData(text: buf.toString()),
                      );
                      if (context.mounted) {
                        showToast(context, '$label level table copied');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
                    ? const LinearGradient(
                        colors: [Color(0xFF43A047), Color(0xFF1B5E20)],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)],
                      ))
              : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AssetIcon(
              asset: wealth
                  ? 'assets/generated/icon_wealth.webp'
                  : 'assets/generated/icon_charm.webp',
              size: 26,
              fallback: wealth ? Icons.workspace_premium : Icons.favorite,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                // Wealth selected: white on dark green. Charm
                // selected: dark pink/black on light pink.
                color: selected
                    ? (wealth ? Colors.white : const Color(0xFF880E4F))
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _medal(int value) =>
      SmallLevelBadge(level: value, sending: _wealth, table: true);
}
