import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/salary.dart';
import '../data/demo_data.dart';
import 'salary_sheet_screen.dart';
import 'room_rewards_screen.dart';

/// Agency Center + Host Center, rebuilt to the client's demo (§6.9 / §6.10):
/// target card, salary summary, Gold Salary levels, Living Records,
/// Members with admin/remove actions, Host Data Center.
/// Data-visibility rule stays: a host sees ONLY his own record; the agency
/// owner sees every host under the agency.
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
    if (hostOnly || !me.isAgencyOwner) {
      final rec = agency.hosts.where((h) => h.host.id == me.id).firstOrNull ?? agency.hosts.first;
      return _HostView(agency: agency, rec: rec);
    }
    return _AgencyView(agency: agency);
  }
}

// ---------------------------------------------------------------------------
// Agency owner view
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
    return GradientScaffold(
      title: 'Agency Center',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Agency identity
        Card(child: ListTile(
          leading: const CircleAvatar(backgroundColor: AppColors.purple, child: Icon(Icons.nightlight_round, color: Colors.white)),
          title: Text(agency.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('Members: ${agency.hosts.length + 3}  ·  Agency ID: ${agency.id}'),
          trailing: const Icon(Icons.copy, size: 17, color: AppColors.textMuted),
        )),
        const SizedBox(height: 12),
        // Total Agency Target
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.track_changes, color: AppColors.deepPurple, size: 20),
              SizedBox(width: 7),
              Text('Total Agency Target', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.deepPurple)),
            ]),
            const SizedBox(height: 10),
            const Text('Monthly Agency Coin Target', style: TextStyle(fontSize: 12, color: AppColors.deepPurple)),
            const SizedBox(height: 3),
            Text('${fmtMoney(totalReceived)} / ${fmtMoney(agency.monthlyTarget)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 21, color: AppColors.deepPurple)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, backgroundColor: Colors.white54, color: AppColors.pink, minHeight: 9, borderRadius: BorderRadius.circular(6)),
            const SizedBox(height: 5),
            Row(children: [
              Text('${(progress * 100).round()}% Achieved', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.deepPurple)),
              const Spacer(),
              Text('${fmtMoney(agency.monthlyTarget - totalReceived)} Coins Remaining', style: const TextStyle(fontSize: 12, color: AppColors.deepPurple)),
            ]),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _statBox('${agency.totalHours.toStringAsFixed(1)}h', 'Total Live Time')),
          const SizedBox(width: 8),
          Expanded(child: _statBox('12 Days', '≥ 2 Hours')),
          const SizedBox(width: 8),
          Expanded(child: _statBox('${agency.hosts.length}', 'Total Hosts')),
        ]),
        const SizedBox(height: 14),
        // Salary summary
        const Text('Agency & Host Salary Summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.25,
          children: [
            _salaryTile(fmtUsd(agencySalary + hostSalary), 'Agency Salary'),
            _salaryTile(fmtUsd(hostSalary * 0.36), 'President Salary'),
            _salaryTile(fmtUsd(hostSalary * 0.64), 'Other Host Salary'),
            _salaryTile(fmtUsd(agencySalary), 'President Commission'),
            _salaryTile(fmtUsd(gold.salaryUsd), 'Gold Salary'),
            _salaryTile('—', 'Diamond Salary'),
          ],
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _statBox('0', 'Withdrawn Salary')),
          const SizedBox(width: 8),
          Expanded(child: _statBox('Lv ${gold.level}', 'Agency Gold Level')),
          const SizedBox(width: 8),
          Expanded(child: _statBox(formatCount(totalReceived), 'Total Received Coins')),
        ]),
        const SizedBox(height: 14),
        // Links
        Card(child: Column(children: [
          _link(context, Icons.monetization_on, 'Received Coins & Level Progress', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _LevelProgressScreen()))),
          _link(context, Icons.bar_chart, 'Agency Gold Salary Levels', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoldSalaryScreen()))),
          _link(context, Icons.calendar_month, 'Agency Living Record', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _AgencyLivingRecordScreen()))),
          _link(context, Icons.groups, 'Members', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _MembersScreen()))),
        ])),
        const SizedBox(height: 14),
        // Host details
        const Text('Host Details', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        ...agency.hosts.asMap().entries.map((en) => _hostRow(context, en.key + 1, en.value)),
        const SizedBox(height: 14),
        _RoomRewardsSection(agency: agency),
        const SizedBox(height: 14),
        Card(child: ListTile(
          leading: const Icon(Icons.payments, color: AppColors.goldDark),
          title: const Text('Salary System — official Salary Sheet'),
          subtitle: const Text('Salary pool = 0.5% of the monthly target value, paid in USD (1 USD = 280 PKR). Host 90% / Agent 10%.'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15, color: AppColors.textMuted),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen())),
        )),
      ]),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
      child: Column(children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
      ]),
    );
  }

  Widget _salaryTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
      ]),
    );
  }

  Widget _link(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.purple),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
      onTap: onTap,
    );
  }

  Widget _hostRow(BuildContext context, int rank, HostRecord rec) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('$rank', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMuted)),
            const SizedBox(width: 10),
            UserAvatar(user: rec.host, size: 40),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rec.host.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('ID: ${rec.host.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
            ])),
            const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 17),
            Text(' ${formatCount(rec.giftsReceived)}', style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Text('Total live time: ${rec.hoursLive.toStringAsFixed(1)}h', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const Spacer(),
            Text('≥2 hours: ${(rec.hoursLive / 6.6).floor()} days', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _miniButton('Living Record', () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostLivingRecordScreen(rec: rec))))),
            const SizedBox(width: 8),
            Expanded(child: _miniButton('Host Details', () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostLivingRecordScreen(rec: rec))))),
          ]),
        ]),
      ),
    );
  }

  Widget _miniButton(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(11)),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.deepPurple)),
      ),
    );
  }
}

/// Room Rewards summary for the agency's rooms (read-only). The agency
/// owner sees every host's rooms; a host sees only their own rooms —
/// the same visibility rule as the rest of this screen. Claiming stays
/// on the Room Rewards screen; this section only summarises. Tapping a
/// room opens its Room Rewards screen.
class _RoomRewardsSection extends StatelessWidget {
  final Agency agency;
  final String? onlyHostId;
  const _RoomRewardsSection({required this.agency, this.onlyHostId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hostIds = agency.hosts.map((h) => h.host.id).toSet();
    final rooms = state.allRooms.where((r) {
      if (!hostIds.contains(r.owner.id)) return false;
      if (onlyHostId != null && r.owner.id != onlyHostId) return false;
      return true;
    }).toList();
    if (rooms.isEmpty) return const SizedBox.shrink();
    final totalClaimed = rooms.fold(0, (s, r) => s + state.roomRewardClaimedCoinsFor(r.id));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Room Rewards', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Card(child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.card_giftcard, color: AppColors.goldDark),
            const SizedBox(width: 8),
            Expanded(child: Text(onlyHostId == null ? 'Agency total claimed this week' : 'Total claimed this week', style: const TextStyle(fontWeight: FontWeight.w700))),
            Text('${fmtMoney(totalClaimed)} coins', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
          ]),
          const SizedBox(height: 4),
          const Text('Weekly room rewards reset every Monday. The reward goes to the room owner only — whoever sends gifts gets nothing.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        ]),
      )),
      const SizedBox(height: 8),
      ...rooms.map((room) {
        final spend = state.roomRewardSpendFor(room.id);
        final current = state.roomRewardCurrentTier(room.id);
        final claimed = state.roomRewardClaimedCoinsFor(room.id);
        return Card(
          margin: const EdgeInsets.only(bottom: 9),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Row(children: [
                UserAvatar(user: room.owner, size: 40),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(room.name, style: const TextStyle(fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('Progress: ${fmtMoney(spend)} / ${fmtMoney(current.targetCoins)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                  const SizedBox(height: 2),
                  Text('Claimed this week: ${fmtMoney(claimed)} coins', style: const TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w700, fontSize: 11.5)),
                ])),
                const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
              ]),
            ),
          ),
        );
      }),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Host view
// ---------------------------------------------------------------------------
class _HostView extends StatelessWidget {
  final Agency agency;
  final HostRecord rec;
  const _HostView({required this.agency, required this.rec});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Host Dashboard',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Your Joined Agency', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: ListTile(
          leading: const CircleAvatar(backgroundColor: AppColors.skyBlue, child: Icon(Icons.apartment, color: Colors.white)),
          title: Text(agency.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('Members: ${agency.hosts.length + 3}  ·  Agency ID: ${agency.id}'),
        )),
        const SizedBox(height: 12),
        Card(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.apartment, color: AppColors.purple, size: 20),
              SizedBox(width: 8),
              Text('Agency Information', style: TextStyle(fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _infoCol('Agency Members', '${agency.hosts.length + 3}'),
                _infoCol('Agency ID', agency.id),
                _infoCol('Country', 'PK'),
              ]),
            ),
            const SizedBox(height: 8),
            const Text('This is the agency you have joined. Your host information is shown separately below.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
        )),
        const SizedBox(height: 12),
        Card(child: Column(children: [
          const ListTile(
            leading: Icon(Icons.mic, color: AppColors.purple),
            title: Text('Host Data Center', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart, color: AppColors.goldDark),
            title: const Text('Open Host Data', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostDataCenterScreen(rec: rec))),
          ),
        ])),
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
            GoldButton(label: 'View Salary Sheet', icon: Icons.receipt_long, compact: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen()))),
          ]),
        )),
        const SizedBox(height: 12),
        _RoomRewardsSection(agency: agency, onlyHostId: rec.host.id),
      ]),
    );
  }

  Widget _infoCol(String label, String value) {
    return Column(children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.deepPurple)),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.deepPurple)),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Host Data Center (demo §6.10.1)
// ---------------------------------------------------------------------------
class _HostDataCenterScreen extends StatelessWidget {
  final HostRecord rec;
  const _HostDataCenterScreen({required this.rec});

  @override
  Widget build(BuildContext context) {
    final gold = goldLevelFor(rec.giftsReceived);
    return GradientScaffold(
      title: 'Data Center',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          const Text('Time', style: TextStyle(fontWeight: FontWeight.w700)),
          const Spacer(),
          Text('${DateTime.now().month.toString().padLeft(2, '0')}/01/${DateTime.now().year}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.goldDark)),
          const Icon(Icons.calendar_month, size: 19, color: AppColors.textMuted),
        ]),
        const SizedBox(height: 12),
        const Row(children: [
          Icon(Icons.mic, color: AppColors.purple, size: 20),
          SizedBox(width: 8),
          Text('Data Details', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        ]),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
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
          Expanded(child: _tile('0', 'Diamond Salary')),
        ]),
        const SizedBox(height: 8),
        _tile('0', 'Withdrawn Salary'),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _tile('Lv${gold.level}', 'Coins Salary Level')),
          const SizedBox(width: 8),
          Expanded(child: _tile(fmtMoney(rec.giftsReceived), 'Received Coins')),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _tile('Lv0', 'Diamond Salary Level')),
          const SizedBox(width: 8),
          Expanded(child: _tile('0', 'Clear Diamond Count')),
        ]),
        const SizedBox(height: 14),
        GoldButton(label: 'View Gold Salary Levels', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoldSalaryScreen()))),
        const SizedBox(height: 10),
        GoldButton(label: 'Living Record', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _HostLivingRecordScreen(rec: rec)))),
      ]),
    );
  }

  Widget _bigStat(String label, String value) {
    return Column(children: [
      Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.deepPurple)),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: AppColors.deepPurple)),
    ]);
  }

  Widget _tile(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.purple.withValues(alpha: 0.1))),
      child: Column(children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Gold Salary Levels table (demo §6.9.2)
// ---------------------------------------------------------------------------
class GoldSalaryScreen extends StatelessWidget {
  const GoldSalaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Gold Salary',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
              child: const Row(children: [
                Expanded(child: Text('Level', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.deepPurple))),
                Expanded(flex: 2, child: Text('Received Coins', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.deepPurple))),
                Expanded(child: Text('Gold Salary', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.deepPurple))),
              ]),
            ),
            ...goldSalaryLevels.map((l) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(color: l.level.isOdd ? const Color(0xFFEFF4FF) : Colors.white, border: const Border(bottom: BorderSide(color: Color(0xFFE8EAF6)))),
                  child: Row(children: [
                    Expanded(child: Text('${l.level}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(flex: 2, child: Text(fmtMoney(l.receivedCoins), textAlign: TextAlign.center)),
                    Expanded(child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFDFF3D8), borderRadius: BorderRadius.circular(8)),
                      child: Text(fmtUsd(l.salaryUsd).replaceAll('\$', ''), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                    )),
                  ]),
                )),
          ]),
        ),
        const SizedBox(height: 10),
        const Text('Gold Salary levels from the client demo. The official Salary Sheet (target-based) is on the Salary Sheet screen — final system to be confirmed by the client.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Received Coins & Level Progress (demo §6.9.1)
// ---------------------------------------------------------------------------
class _LevelProgressScreen extends StatelessWidget {
  const _LevelProgressScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final received = state.myAgency?.totalGifts ?? 0;
    final gold = goldLevelFor(received);
    final next = goldSalaryLevels.where((l) => l.receivedCoins > received).firstOrNull;
    return GradientScaffold(
      title: 'Received Coins & Level Progress',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Agency Received Coins  ${formatCount(received)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 6),
            Text('Current Level  Lv ${gold.level}'),
            Text('Next Target  ${next == null ? '—' : formatCount(next.receivedCoins)}'),
          ]),
        )),
        const SizedBox(height: 10),
        ...goldSalaryLevels.take(9).map((l) {
          final p = (received / l.receivedCoins).clamp(0, 1).toDouble();
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('Lv ${l.level} (${fmtUsd(l.salaryUsd)})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const Spacer(),
                  Text('${fmtMoney(received)} / ${fmtMoney(l.receivedCoins)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: p, backgroundColor: AppColors.purple.withValues(alpha: 0.12), color: AppColors.purple, minHeight: 7, borderRadius: BorderRadius.circular(5)),
              ]),
            ),
          );
        }),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Agency Living Record (demo §6.9.3)
// ---------------------------------------------------------------------------
class _AgencyLivingRecordScreen extends StatelessWidget {
  const _AgencyLivingRecordScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final agency = state.myAgency;
    return GradientScaffold(
      title: 'Agency Living Record',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Agency Daily Summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 6),
            Text('Total received coins ${formatCount(agency?.totalGifts ?? 0)} · Total live time ${(agency?.totalHours ?? 0).toStringAsFixed(1)}h · ≥ 2 hours 12 days',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 12),
            _livingTable(const ['Date', 'Received Coins', 'Live Time'], agencyDailySummary.map((r) => [r.date, r.coins, r.duration]).toList()),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Host Living Record (demo §6.9.5)
// ---------------------------------------------------------------------------
class _HostLivingRecordScreen extends StatelessWidget {
  final HostRecord rec;
  const _HostLivingRecordScreen({required this.rec});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Living Record',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: Text(rec.host.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19))),
        Center(child: Text('ID: ${rec.host.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5))),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _sum('Total received coins', formatCount(rec.giftsReceived)),
            _sum('Total live time', '${rec.hoursLive.toStringAsFixed(2)}h'),
            _sum('≥ 2 hours', '${(rec.hoursLive / 6.6).floor()} days'),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.12))),
          child: _livingTable(const ['Date', 'Received coins', 'Duration on mic'], hostLivingRecord.map((r) => [r.date, r.coins, r.duration]).toList()),
        ),
      ]),
    );
  }

  Widget _sum(String label, String value) {
    return Column(children: [
      Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.deepPurple)),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: AppColors.deepPurple)),
    ]);
  }
}

Widget _livingTable(List<String> headers, List<List<String>> rows) {
  return Column(children: [
    Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(9)),
      child: Row(children: headers.map((h) => Expanded(child: Text(h, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.deepPurple)))).toList()),
    ),
    ...rows.map((r) => Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE8EAF6), style: BorderStyle.solid))),
          child: Row(children: r.map((c) => Expanded(child: Text(c, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)))).toList()),
        )),
  ]);
}

// ---------------------------------------------------------------------------
// Members (demo §6.9.4) — owner + members, ⋮ menu: set agency admin / remove
// ---------------------------------------------------------------------------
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
      title: 'Member',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(hintText: 'Search for name / ID', prefixIcon: Icon(Icons.search), filled: true, fillColor: Colors.white),
        ),
        if (owner.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Row(children: [Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 19), SizedBox(width: 6), Text('Owner', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))]),
          ...owner.map(_memberRow),
        ],
        const SizedBox(height: 12),
        const Row(children: [Icon(Icons.groups, color: AppColors.purple, size: 19), SizedBox(width: 6), Text('Member', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))]),
        ...rest.map(_memberRow),
        if (rest.isEmpty) const Padding(padding: EdgeInsets.only(top: 10), child: Text('No more', style: TextStyle(color: AppColors.textMuted))),
      ]),
    );
  }

  Widget _memberRow(AgencyMember m) {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Container(
          width: 46, height: 46,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [avatarColor(m.name), avatarColor(m.name).withValues(alpha: 0.6)])),
          alignment: Alignment.center,
          child: Text(m.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
        ),
        title: Row(children: [
          Flexible(child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 6),
          Icon(m.gender == 'F' ? Icons.female : Icons.male, size: 15, color: m.gender == 'F' ? AppColors.pink : AppColors.skyBlue),
          const SizedBox(width: 5),
          const CountryBadge(code: 'PK', size: 22),
          const SizedBox(width: 6),
          const Icon(Icons.military_tech, size: 15, color: AppColors.goldDark),
          Text(' ${m.wealth}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(width: 5),
          const Icon(Icons.diamond, size: 14, color: AppColors.skyBlue),
          Text(' ${m.charm}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          if (m.isAdmin) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(6)),
              child: const Text('Agency Admin', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
            ),
          ],
        ]),
        subtitle: Text('ID: ${m.id}'),
        trailing: m.isOwner
            ? null
            : PopupMenuButton<String>(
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
      ),
    );
  }
}
