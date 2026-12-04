import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import '../data/salary.dart';
import '../data/demo_data.dart';
import 'salary_sheet_screen.dart';

/// Agency Center (15-agency-center.webp) + Host Center (14-host-center.webp).
/// Preserves 100% of salary calculations, living records, gold levels, members,
/// and host data visibility rules.
class AgencyScreen extends StatelessWidget {
  final bool hostOnly;
  const AgencyScreen({super.key, this.hostOnly = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final agency = state.myAgency;
    final me = state.currentUser!;
    if (agency == null) {
      return const GradientScaffold(title: 'Agency', body: Center(child: Text('No agency found', style: TextStyle(color: Colors.white))));
    }
    if (hostOnly || !me.isAgencyOwner) {
      final rec = agency.hosts.where((h) => h.host.id == me.id).firstOrNull ?? agency.hosts.first;
      return _HostView(agency: agency, rec: rec);
    }
    return _AgencyView(agency: agency);
  }
}

// ---------------------------------------------------------------------------
// Agency Center — matched to 15-agency-center.webp
// ---------------------------------------------------------------------------
class _AgencyView extends StatelessWidget {
  final Agency agency;
  const _AgencyView({required this.agency});

  @override
  Widget build(BuildContext context) {
    final totalReceived = agency.totalGifts;
    final gold = goldLevelFor(totalReceived);
    final progress = (totalReceived / agency.monthlyTarget).clamp(0, 1).toDouble();
    final agencySalary = agency.hosts.fold(0.0, (s, h) => s + agentSalaryUsdFor(pkrFromCoins(h.giftsReceived)));
    final hostSalary = agency.hosts.fold(0.0, (s, h) => s + hostSalaryUsdFor(pkrFromCoins(h.giftsReceived)));

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Voice · Chat · Earn'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                  children: [
                    const Center(child: RoyalRibbon(text: 'AGENCY CENTER', leadingIcon: Icons.workspace_premium_rounded)),
                    const SizedBox(height: 12),
                    // Agency Crest Card matching 15-agency-center.webp
                    RoyalCard(
                      gradient: AppColors.cardGlassGradient,
                      child: Row(children: [
                        const GlossyIcon(icon: Icons.shield_rounded, size: 52, gradient: AppColors.blueGradient),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(agency.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(8)),
                                child: const Text('VERIFIED', style: TextStyle(color: AppColors.textOnGold, fontSize: 9, fontWeight: FontWeight.w900)),
                              ),
                            ]),
                            const SizedBox(height: 3),
                            Text('Agency ID: ${agency.id}  •  Members: ${agency.hosts.length + 3}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5)),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    // Dual KPI Cards matching 15-agency-center.webp: Total Hosts (Purple) & Agency Commission (Blue)
                    Row(children: [
                      Expanded(
                        child: RoyalCard(
                          gradient: AppColors.purpleGradient,
                          padding: const EdgeInsets.all(14),
                          child: Column(children: [
                            const Icon(Icons.groups_rounded, color: AppColors.goldBright, size: 28),
                            const SizedBox(height: 4),
                            const Text('Total Hosts', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                            Text('${agency.hosts.length}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                            Text('${agency.totalHours.toStringAsFixed(1)}h live', style: const TextStyle(color: AppColors.goldLight, fontSize: 11)),
                          ]),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RoyalCard(
                          gradient: AppColors.blueGradient,
                          padding: const EdgeInsets.all(14),
                          child: Column(children: [
                            const Icon(Icons.diamond_rounded, color: AppColors.goldLight, size: 28),
                            const SizedBox(height: 4),
                            const Text('Agency Commission', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                            FittedBox(fit: BoxFit.scaleDown, child: Text(fmtUsd(agencySalary), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))),
                            Text('Gold Lv ${gold.level}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11)),
                          ]),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    // Monthly Agency Coin Target progress card
                    RoyalCard(
                      gradient: AppColors.cardMagentaGradient,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Icon(Icons.track_changes_rounded, color: AppColors.goldBright, size: 19),
                          const SizedBox(width: 6),
                          const Expanded(child: Text('Monthly Agency Target', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 14))),
                          Text('${(progress * 100).round()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                        ]),
                        const SizedBox(height: 6),
                        Text('${fmtMoney(totalReceived)} / ${fmtMoney(agency.monthlyTarget)} coins', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(value: progress, backgroundColor: Colors.black38, color: AppColors.goldBright, minHeight: 9),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    const RoyalSectionHeader(title: 'Salary Summary', icon: Icons.payments_rounded),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.25,
                      children: [
                        _salaryTile(fmtUsd(agencySalary + hostSalary), 'Agency Total'),
                        _salaryTile(fmtUsd(hostSalary * 0.36), 'President'),
                        _salaryTile(fmtUsd(hostSalary * 0.64), 'Other Hosts'),
                        _salaryTile(fmtUsd(agencySalary), 'Commission'),
                        _salaryTile(fmtUsd(gold.salaryUsd), 'Gold Salary'),
                        _salaryTile(formatCount(totalReceived), 'Coins'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RoyalCard(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                      child: Column(children: [
                        _link(context, Icons.monetization_on_rounded, 'Received Coins & Level Progress', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _LevelProgressScreen()))),
                        const Divider(height: 1),
                        _link(context, Icons.bar_chart_rounded, 'Agency Gold Salary Levels', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoldSalaryScreen()))),
                        const Divider(height: 1),
                        _link(context, Icons.calendar_month_rounded, 'Agency Living Record', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _AgencyLivingRecordScreen()))),
                        const Divider(height: 1),
                        _link(context, Icons.groups_rounded, 'Members', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _MembersScreen()))),
                        const Divider(height: 1),
                        _link(context, Icons.receipt_long_rounded, 'Official Salary Sheet', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen()))),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    RoyalSectionHeader(title: 'Your Hosts', icon: Icons.mic_rounded, actionLabel: '${agency.hosts.length} Hosts', onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _MembersScreen()))),
                    const SizedBox(height: 8),
                    ...agency.hosts.asMap().entries.map((en) => _hostRow(context, en.key + 1, en.value)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: GoldButton(
                        label: 'Manage Hosts & Members',
                        icon: Icons.add_circle_rounded,
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _MembersScreen())),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _salaryTile(String value, String label) {
    return RoyalCard(
      padding: const EdgeInsets.all(8),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 15))),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
      ]),
    );
  }

  Widget _link(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.goldBright, size: 20),
      title: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 19, color: AppColors.goldLight),
      onTap: onTap,
    );
  }

  Widget _hostRow(BuildContext context, int rank, HostRecord rec) {
    final usd = hostSalaryUsdFor(pkrFromCoins(rec.giftsReceived));
    return RoyalCard(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostLivingRecordScreen(rec: rec))),
      child: Row(children: [
        UserAvatar(user: rec.host, size: 44, showFrame: true),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(rec.host.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            Text('ID: ${rec.host.id} • ${formatCount(rec.giftsReceived)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${rec.hoursLive.toStringAsFixed(0)}h', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 14)),
          Text('Salary: ${fmtUsd(usd)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ]),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Host Center — matched to 14-host-center.webp
// ---------------------------------------------------------------------------
class _HostView extends StatelessWidget {
  final Agency agency;
  final HostRecord rec;
  const _HostView({required this.agency, required this.rec});

  @override
  Widget build(BuildContext context) {
    final pkr = pkrFromCoins(rec.giftsReceived);
    final hostUsd = hostSalaryUsdFor(pkr);
    final agentUsd = agentSalaryUsdFor(pkr);
    final progress = rec.targetProgress;

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Voice · Chat · Earn'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                  children: [
                    const Center(child: RoyalRibbon(text: 'HOST CENTER', leadingIcon: Icons.mic_rounded)),
                    const SizedBox(height: 12),
                    // Host Profile Card matching 14-host-center.webp
                    RoyalCard(
                      gradient: AppColors.cardGlassGradient,
                      child: Row(children: [
                        UserAvatar(user: rec.host, size: 54, showFrame: true),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(rec.host.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
                              child: const Text('Live Host • Verified', style: TextStyle(color: AppColors.textOnGold, fontSize: 10, fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(height: 3),
                            Text('Level ${rec.host.level}  •  Agency: ${agency.name}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5)),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    // Pink Monthly Target Progress Card matching 14-host-center.webp
                    RoyalCard(
                      gradient: AppColors.pinkGradient,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 24),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('Monthly Target', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                              Text('${fmtMoney(rec.targetGoal)} Coins', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                            ]),
                          ),
                          Text('${(progress * 100).round()}%', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 20)),
                        ]),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(value: progress, backgroundColor: Colors.black38, color: AppColors.goldBright, minHeight: 9),
                        ),
                        const SizedBox(height: 4),
                        Text('${fmtMoney(rec.giftsReceived)} / ${fmtMoney(rec.targetGoal)}', style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    // Dual Cards matching 14-host-center.webp: Hours (Blue) & Gifts (Pink)
                    Row(children: [
                      Expanded(
                        child: RoyalCard(
                          gradient: AppColors.cardBlueGradient,
                          padding: const EdgeInsets.all(14),
                          child: Column(children: [
                            const Icon(Icons.mic_rounded, color: AppColors.goldLight, size: 28),
                            const SizedBox(height: 4),
                            const Text('Hours', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            Text('${rec.hoursLive.toStringAsFixed(0)}h', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                            const Text('This Month', style: TextStyle(color: AppColors.goldLight, fontSize: 10.5)),
                          ]),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RoyalCard(
                          gradient: AppColors.cardMagentaGradient,
                          padding: const EdgeInsets.all(14),
                          child: Column(children: [
                            const Icon(Icons.card_giftcard_rounded, color: AppColors.goldBright, size: 28),
                            const SizedBox(height: 4),
                            const Text('Gifts', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            Text(formatCount(rec.giftsReceived), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                            const Text('Total Received', style: TextStyle(color: AppColors.goldLight, fontSize: 10.5)),
                          ]),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    // Salary Overview Card matching 14-host-center.webp
                    RoyalCard(
                      child: Column(children: [
                        const Text('Salary Overview', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 15)),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                          Column(children: [
                            const Text('Host Salary (90%)', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                            Text(fmtUsd(hostUsd), style: const TextStyle(color: AppColors.goldBright, fontWeight: FontWeight.w900, fontSize: 22)),
                          ]),
                          Column(children: [
                            const Text('Total Pool', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                            Text(fmtUsd(hostUsd + agentUsd), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
                          ]),
                        ]),
                        const Divider(height: 18),
                        const Text('Salary Tiers', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 13)),
                        const SizedBox(height: 6),
                        _tierRow('Target 200,000', '→  \$3.57'),
                        _tierRow('Target 400,000', '→  \$7.14'),
                        _tierRow('Target 600,000', '→  \$10.71'),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    RoyalCard(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostDataCenterScreen(rec: rec))),
                      child: const Row(children: [
                        GlossyIcon(icon: Icons.bar_chart_rounded, size: 38, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                        SizedBox(width: 12),
                        Expanded(child: Text('Open Host Data Center', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14))),
                        Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: GoldButton(
                        label: 'View Salary Sheet',
                        icon: Icons.receipt_long_rounded,
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen())),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tierRow(String left, String right) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          const Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 15),
          const SizedBox(width: 6),
          Expanded(child: Text(left, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600))),
          Text(right, style: const TextStyle(color: AppColors.goldLight, fontSize: 13, fontWeight: FontWeight.w900)),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Host Data Center
// ---------------------------------------------------------------------------
class _HostDataCenterScreen extends StatelessWidget {
  final HostRecord rec;
  const _HostDataCenterScreen({required this.rec});

  @override
  Widget build(BuildContext context) {
    final gold = goldLevelFor(rec.giftsReceived);
    return GradientScaffold(
      title: 'Host Data Center',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        RoyalCard(
          gradient: AppColors.goldGradient,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _bigStat('Total live time', '${rec.hoursLive.toStringAsFixed(1)}h'),
            _bigStat('≥ 2 hours', '${(rec.hoursLive / 6.6).floor()} days'),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _tile(fmtUsd(gold.salaryUsd), 'Total Salary')),
          const SizedBox(width: 8),
          Expanded(child: _tile(fmtUsd(gold.salaryUsd), 'Gold Salary')),
          const SizedBox(width: 8),
          Expanded(child: _tile('0', 'Diamond')),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _tile('Lv${gold.level}', 'Coins Level')),
          const SizedBox(width: 8),
          Expanded(child: _tile(fmtMoney(rec.giftsReceived), 'Received Coins')),
        ]),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: GoldButton(label: 'View Gold Salary Levels', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoldSalaryScreen())))),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: GoldButton(label: 'Living Record', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostLivingRecordScreen(rec: rec))))),
      ]),
    );
  }

  Widget _bigStat(String label, String value) => Column(children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textOnGold, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: AppColors.textOnGold)),
      ]);

  Widget _tile(String value, String label) => RoyalCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 16))),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Gold Salary Levels Table
// ---------------------------------------------------------------------------
class GoldSalaryScreen extends StatelessWidget {
  const GoldSalaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Gold Salary',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        RoyalCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
              child: const Row(children: [
                Expanded(child: Text('Level', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textOnGold))),
                Expanded(flex: 2, child: Text('Received Coins', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textOnGold))),
                Expanded(child: Text('Gold Salary', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textOnGold))),
              ]),
            ),
            ...goldSalaryLevels.map((l) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: l.level.isOdd ? Colors.white.withOpacity(0.04) : Colors.transparent,
                    border: Border(bottom: BorderSide(color: AppColors.gold.withOpacity(0.18))),
                  ),
                  child: Row(children: [
                    Expanded(child: Text('${l.level}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800))),
                    Expanded(flex: 2, child: Text(fmtMoney(l.receivedCoins), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white))),
                    Expanded(child: Text(fmtUsd(l.salaryUsd), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w800))),
                  ]),
                )),
          ]),
        ),
      ]),
    );
  }
}

class _LevelProgressScreen extends StatelessWidget {
  const _LevelProgressScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final received = state.myAgency?.totalGifts ?? 0;
    final gold = goldLevelFor(received);
    final next = goldSalaryLevels.where((l) => l.receivedCoins > received).firstOrNull;
    return GradientScaffold(
      title: 'Level Progress',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        RoyalCard(
          gradient: AppColors.cardMagentaGradient,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Agency Received Coins: ${formatCount(received)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5)),
            const SizedBox(height: 4),
            Text('Current Level: Lv ${gold.level}  •  Next Target: ${next == null ? '—' : formatCount(next.receivedCoins)}', style: const TextStyle(color: AppColors.goldLight, fontSize: 12.5)),
          ]),
        ),
        const SizedBox(height: 10),
        ...goldSalaryLevels.take(9).map((l) {
          final p = (received / l.receivedCoins).clamp(0, 1).toDouble();
          return RoyalCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('Lv ${l.level} (${fmtUsd(l.salaryUsd)})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                const Spacer(),
                Text('${fmtMoney(received)} / ${fmtMoney(l.receivedCoins)}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(value: p, backgroundColor: Colors.black38, color: AppColors.goldBright, minHeight: 7),
              ),
            ]),
          );
        }),
      ]),
    );
  }
}

class _AgencyLivingRecordScreen extends StatelessWidget {
  const _AgencyLivingRecordScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final agency = state.myAgency;
    return GradientScaffold(
      title: 'Agency Living Record',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        RoyalCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Agency Daily Summary', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 4),
            Text('Received ${formatCount(agency?.totalGifts ?? 0)} · Live time ${(agency?.totalHours ?? 0).toStringAsFixed(1)}h · ≥ 2h 12 days',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 12),
            _livingTable(const ['Date', 'Received Coins', 'Live Time'], agencyDailySummary.map((r) => [r.date, r.coins, r.duration]).toList()),
          ]),
        ),
      ]),
    );
  }
}

class _HostLivingRecordScreen extends StatelessWidget {
  final HostRecord rec;
  const _HostLivingRecordScreen({required this.rec});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Living Record',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: Text(rec.host.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 19))),
        Center(child: Text('ID: ${rec.host.id}', style: const TextStyle(color: AppColors.goldLight, fontSize: 12.5))),
        const SizedBox(height: 12),
        RoyalCard(
          gradient: AppColors.goldGradient,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _sum('Received coins', formatCount(rec.giftsReceived)),
            _sum('Live time', '${rec.hoursLive.toStringAsFixed(2)}h'),
            _sum('≥ 2 hours', '${(rec.hoursLive / 6.6).floor()} days'),
          ]),
        ),
        const SizedBox(height: 12),
        RoyalCard(
          child: _livingTable(const ['Date', 'Received coins', 'Duration'], hostLivingRecord.map((r) => [r.date, r.coins, r.duration]).toList()),
        ),
      ]),
    );
  }

  Widget _sum(String label, String value) => Column(children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textOnGold, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.textOnGold)),
      ]);
}

Widget _livingTable(List<String> headers, List<List<String>> rows) {
  return Column(children: [
    Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
      child: Row(children: headers.map((h) => Expanded(child: Text(h, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.textOnGold)))).toList()),
    ),
    ...rows.map((r) => Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.gold.withOpacity(0.18)))),
          child: Row(children: r.map((c) => Expanded(child: Text(c, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12.5)))).toList()),
        )),
  ]);
}

class _MembersScreen extends StatefulWidget {
  const _MembersScreen();
  @override
  State<_MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<_MembersScreen> {
  final List<AgencyMember> _members = seedAgencyMembers();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final shown = _members.where((m) => m.name.toLowerCase().contains(_query.toLowerCase()) || m.id.contains(_query)).toList();
    final owner = shown.where((m) => m.isOwner).toList();
    final rest = shown.where((m) => !m.isOwner).toList();
    return GradientScaffold(
      title: 'Agency Members',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          style: const TextStyle(color: Colors.white),
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(hintText: 'Search for name / ID', prefixIcon: Icon(Icons.search_rounded)),
        ),
        if (owner.isNotEmpty) ...[
          const SizedBox(height: 14),
          const RoyalSectionHeader(title: 'Owner', icon: Icons.workspace_premium_rounded),
          ...owner.map(_memberRow),
        ],
        const SizedBox(height: 12),
        const RoyalSectionHeader(title: 'Members', icon: Icons.groups_rounded),
        ...rest.map(_memberRow),
        if (rest.isEmpty) const Padding(padding: EdgeInsets.only(top: 10), child: Text('No more', style: TextStyle(color: AppColors.textMuted))),
      ]),
    );
  }

  Widget _memberRow(AgencyMember m) {
    return RoyalCard(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [avatarColor(m.name), AppColors.deepPurple]),
            border: Border.all(color: AppColors.gold, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Text(m.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
              const SizedBox(width: 5),
              Icon(m.gender == 'F' ? Icons.female : Icons.male, size: 15, color: m.gender == 'F' ? AppColors.pink : AppColors.skyBlue),
              if (m.isAdmin) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(6)),
                  child: const Text('Admin', style: TextStyle(color: AppColors.textOnGold, fontSize: 9, fontWeight: FontWeight.w900)),
                ),
              ],
            ]),
            Text('ID: ${m.id} • Wealth ${m.wealth} • Charm ${m.charm}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        ),
        if (!m.isOwner)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.goldLight),
            onSelected: (v) {
              if (v == 'admin') {
                setState(() => m.isAdmin = !m.isAdmin);
                showToast(context, m.isAdmin ? '${m.name} is now an agency admin' : '${m.name} removed as agency admin');
              } else if (v == 'remove') {
                setState(() => _members.remove(m));
                showToast(context, '${m.name} removed from the agency');
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'admin', child: Text(m.isAdmin ? 'Remove agency admin' : 'Set up agency admin')),
              const PopupMenuItem(value: 'remove', child: Text('Remove from the agency')),
            ],
          ),
      ]),
    );
  }
}
