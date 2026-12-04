import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/salary.dart';
import 'salary_sheet_screen.dart';

/// Agency Center + Host Center (Structure Section 19).
/// Data-visibility rule: host sees ONLY his own record; the agency owner
/// sees every host under the agency (live records, targets, hours).
class AgencyScreen extends StatelessWidget {
  final bool hostOnly;
  const AgencyScreen({super.key, this.hostOnly = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final agency = state.myAgency;
    final me = state.currentUser!;
    if (agency == null) {
      return const GradientScaffold(title: 'Agency', body: Center(child: Text('No agency found')));
    }
    // Host view: only own record
    if (hostOnly || !me.isAgencyOwner) {
      final rec = agency.hosts.where((h) => h.host.id == me.id).firstOrNull ?? agency.hosts.first;
      return GradientScaffold(
        title: 'Host Center',
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _hostCard(rec, isMine: true),
          const SizedBox(height: 12),
          const Card(child: ListTile(
            leading: Icon(Icons.lock, color: AppColors.purple),
            title: Text('Your data is private'),
            subtitle: Text('As a host you can see only your own record. Your agency can see your live record, targets and hours.'),
          )),
          const SizedBox(height: 12),
          Card(child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Your Salary (official Salary Sheet)', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Gifts this month: ${fmtPkr(pkrFromCoins(rec.giftsReceived))} PKR value · Points earned: ${formatCount(rec.salaryCoins)}'),
              const SizedBox(height: 4),
              Text('Host salary (90%): ${fmtUsd(hostSalaryUsdFor(pkrFromCoins(rec.giftsReceived)))}   ·   Agent (10%): ${fmtUsd(agentSalaryUsdFor(pkrFromCoins(rec.giftsReceived)))}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.goldDark)),
              const SizedBox(height: 10),
              GoldButton(label: 'View Salary Sheet', icon: Icons.receipt_long, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen()))),
            ]),
          )),
        ]),
      );
    }
    // Agency owner view: all hosts + agency totals
    return GradientScaffold(
      title: 'Agency Center',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.groups, color: AppColors.gold, size: 26),
              const SizedBox(width: 10),
              Expanded(child: Text(agency.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800))),
              Text(agency.id, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _total('Hosts', '${agency.hosts.length}'),
              _total('Total Hours', agency.totalHours.toStringAsFixed(0)),
              _total('Gifts Received', formatCount(agency.totalGifts)),
              _total('Agency Commission', fmtUsd(agency.hosts.fold(0.0, (s, h) => s + agentSalaryUsdFor(pkrFromCoins(h.giftsReceived))))),
            ]),
            const SizedBox(height: 12),
            const Text('Monthly Target Progress', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: (agency.totalGifts / agency.monthlyTarget).clamp(0, 1).toDouble(),
              backgroundColor: Colors.white24, color: AppColors.gold, minHeight: 8, borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 4),
            Text('${formatCount(agency.totalGifts)} / ${formatCount(agency.monthlyTarget)} coins', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('My Hosts — Live Records', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ...agency.hosts.map((h) => _hostCard(h)),
        const SizedBox(height: 8),
        Card(child: ListTile(
          leading: const Icon(Icons.payments, color: AppColors.goldDark),
          title: const Text('Salary System — official Salary Sheet'),
          subtitle: const Text('Salary pool = 0.5% of the monthly target value, paid in USD (1 USD = 280 PKR). Host 90% / Agent 10%. Hosts earn points at 20% exchange of gift value.'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15, color: AppColors.textMuted),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen())),
        )),
      ]),
    );
  }

  Widget _total(String label, String value) => Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
      ]);

  Widget _hostCard(HostRecord rec, {bool isMine = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            UserAvatar(user: rec.host, size: 44),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Text(rec.host.name, style: const TextStyle(fontWeight: FontWeight.w800)), if (isMine) const Text('  (You)', style: TextStyle(color: AppColors.purple, fontWeight: FontWeight.w700))]),
              Text('ID: ${rec.host.id} · ${rec.hoursLive.toStringAsFixed(0)} hours live', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(fmtUsd(hostSalaryUsdFor(pkrFromCoins(rec.giftsReceived))), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
              const Text('host salary (USD)', style: TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
            ]),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Text('Target: ', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            Text('${formatCount(rec.giftsReceived)} / ${formatCount(rec.targetGoal)} coins', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('${(rec.targetProgress * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.purple)),
          ]),
          const SizedBox(height: 5),
          LinearProgressIndicator(value: rec.targetProgress, backgroundColor: AppColors.purple.withOpacity(0.12), color: AppColors.purple, minHeight: 7, borderRadius: BorderRadius.circular(5)),
        ]),
      ),
    );
  }
}
