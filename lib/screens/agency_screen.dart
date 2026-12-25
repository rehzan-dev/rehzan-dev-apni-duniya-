import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/salary.dart';
import '../data/hoby_data.dart';
import 'salary_sheet_screen.dart';
import 'room_rewards_screen.dart';

/// Agency Center + Host Dashboard (client points 26–32, v2.1.0).
/// ALL salary figures come from the OFFICIAL target sheet
/// (lib/data/salary.dart, Level 1–20) — the old Hoby "Gold Salary"
/// demo sheet is deleted. Data-visibility rule stays: a host sees
/// ONLY his own record; the agency owner sees every host.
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
      final rec = agency.hosts.where((h) => h.host.id == me.id).firstOrNull;
      if(rec==null){return const GradientScaffold(title:'Host Center',body:Center(child:Text('No host record available.')));}
      return _HostView(agency: agency, rec: rec);
    }
    return _AgencyView(agency: agency);
  }
}

// ---------------------------------------------------------------------------
// Shared identity widgets (points 30/31)
// ---------------------------------------------------------------------------

/// The agency's room (same DP as in the room — point 30): the room
/// owned by the agency owner, falling back to the first host's room.
Room? _agencyRoom(AppState state, Agency agency) {
  for (final r in state.allRooms) {
    if (r.owner.id == agency.owner.id) return r;
  }
  final hostIds = agency.hosts.map((h) => h.host.id).toSet();
  for (final r in state.allRooms) {
    if (hostIds.contains(r.owner.id)) return r;
  }
  return null;
}

/// Agency DP — exactly the room DP (picked photo, else room cover).
class _AgencyDp extends StatelessWidget {
  final Agency agency;
  final double size;
  const _AgencyDp({required this.agency, this.size = 54});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = _agencyRoom(state, agency);
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.goldBorder, width: 2),
        gradient: AppColors.goldGradient,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: room?.photoBytes != null
            ? Image.memory(room!.photoBytes!, width: size, height: size, fit: BoxFit.cover)
            : room != null
                ? Image.asset(HobyData.coverAssetForRoom(room.id),
                    width: size, height: size, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const AssetIcon(
                        asset: 'assets/generated/icon_agency.webp', size: 40, fallback: Icons.apartment))
                : const AssetIcon(asset: 'assets/generated/icon_agency.webp', size: 40, fallback: Icons.apartment),
      ),
    );
  }
}

Widget _copyChip(BuildContext context, String value, String label) {
  return InkWell(
    onTap: () async {
      await Clipboard.setData(ClipboardData(text: value));
      if (context.mounted) showToast(context, '$label copied: $value');
    },
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(8)),
      child: const Icon(Icons.copy, size: 15, color: AppColors.goldText),
    ),
  );
}

/// MEHWISH Agency card: agency DP + name + Agency ID + copy, and the
/// room name/ID on the same card (point 30 — no payment confusion).
class _AgencyIdentityCard extends StatelessWidget {
  final Agency agency;
  const _AgencyIdentityCard({required this.agency});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = _agencyRoom(state, agency);
    return GoldCard(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _AgencyDp(agency: agency),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(agency.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          const SizedBox(height: 3),
          Row(children: [
            Flexible(child: Text('Agency ID: ${agency.id}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 7),
            _copyChip(context, agency.id, 'Agency ID'),
          ]),
          const SizedBox(height: 4),
          Text('Members: ${agency.hosts.length}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          if (room != null) ...[
            const SizedBox(height: 4),
            Row(children: [
              Flexible(child: Text('${room.name} · Room ID: ${room.id}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 7),
              _copyChip(context, room.id, 'Room ID'),
            ]),
          ],
        ])),
      ]),
    );
  }
}

/// Identity table for a person (agency owner point 30 / host point
/// 31): DP, name, ID + copy, country chip, role tag, Sending +
/// Receiving level badges.
class _PersonIdentityCard extends StatelessWidget {
  final AppUser user;
  final String heading;
  final String? roleTag;
  final List<Widget> extraRows;
  const _PersonIdentityCard({
    required this.user,
    required this.heading,
    this.roleTag,
    this.extraRows = const [],
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isMe = state.currentUser?.id == user.id;
    return GoldCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(heading, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          UserAvatar(user: user, size: 54, showFrame: true),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(user.name,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 7),
              CountryBadge(code: user.countryCode, size: 24),
              if (roleTag != null) ...[
                const SizedBox(width: 7),
                RoleTagChip(label: roleTag!),
              ],
            ]),
            const SizedBox(height: 4),
            Row(children: [
              Flexible(child: Text('ID: ${user.id}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 7),
              _copyChip(context, user.id, 'ID'),
            ]),
            const SizedBox(height: 7),
            Wrap(spacing: 10, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('Sending ', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                SmallLevelBadge(level: isMe ? state.wealthLevel : user.wealthLevel, sending: true),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('Receiving ', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                SmallLevelBadge(level: isMe ? state.charmLevel : user.charmLevel, sending: false),
              ]),
            ]),
          ])),
        ]),
        ...extraRows,
      ]),
    );
  }
}

Widget _dataRow(String label, String value, {bool bold = false}) {
  return Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted))),
      Text(value,
          style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color: bold ? AppColors.goldDark : AppColors.textDark)),
    ]),
  );
}

// ---------------------------------------------------------------------------
// Agency owner view
// ---------------------------------------------------------------------------
class _AgencyView extends StatelessWidget {
  final Agency agency;
  const _AgencyView({required this.agency});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser!;
    // The ID that took the agency = the signed-in agency owner.
    final owner = me.isAgencyOwner ? me : agency.owner;
    final totalReceived = agency.totalGifts;
    final achievedPkr = pkrFromCoins(totalReceived);
    final tier = salaryTierFor(achievedPkr);
    final level = tier == null ? 0 : salaryTiers.indexOf(tier) + 1;
    final next = salaryTiers.where((t) => t.targetPkr > achievedPkr).firstOrNull;
    final progress = (totalReceived / agency.monthlyTarget).clamp(0, 1).toDouble();
    // Official sheet only (point 27): per-host tier figures summed.
    final hostSalary = agency.hosts.fold(0.0, (s, h) => s + hostSalaryUsdFor(pkrFromCoins(h.giftsReceived)));
    final agentSalary = agency.hosts.fold(0.0, (s, h) => s + agentSalaryUsdFor(pkrFromCoins(h.giftsReceived)));
    final days2h = state.last15Days().where((e) => e.liveMinutes >= 120).length;
    return GradientScaffold(
      title: 'Agency Center',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Point 30 — agency identity + owner identity table.
        _AgencyIdentityCard(agency: agency),
        const SizedBox(height: 12),
        _PersonIdentityCard(user: owner, heading: 'Agency Owner', roleTag: 'Agency'),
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
          Expanded(child: _statBox('$days2h Days', '≥ 2 Hours (15 days)')),
          const SizedBox(width: 8),
          Expanded(child: _statBox('${agency.hosts.length}', 'Total Hosts')),
        ]),
        const SizedBox(height: 14),
        // Salary summary — ONE equal grid (point 26): Withdrawn
        // Salary + Agency Level are the same size as every other
        // summary table. Official sheet figures only (point 27).
        const Text('Agency & Host Salary Summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.15,
          children: [
            _salaryTile(fmtUsd(hostSalary + agentSalary), 'Agency Salary'),
            _salaryTile(fmtUsd(hostSalary), 'Host Salary'),
            _salaryTile(fmtUsd(agentSalary), 'Agent Commission'),
            _salaryTile(fmtUsd(0), 'Withdrawn Salary'),
            _salaryTile(level == 0 ? '—' : 'Lv $level', 'Agency Level'),
            _salaryTile(formatCount(totalReceived), 'Total Received Coins'),
            _salaryTile('${fmtPkr(achievedPkr)} PKR', 'Target Achieved'),
            _salaryTile(next == null ? '—' : '${fmtPkr(next.targetPkr)} PKR', 'Next Target'),
            _salaryTile(next == null ? '—' : fmtUsd(next.hostUsd), 'Next Host Salary'),
          ],
        ),
        const SizedBox(height: 14),
        // Links (Gold Salary link deleted — point 27)
        GoldCard(padding: EdgeInsets.zero, child: Column(children: [
          _link(context, Icons.monetization_on, 'Received Coins & Level Progress', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _LevelProgressScreen()))),
          _link(context, Icons.calendar_month, 'Agency Living Record', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _AgencyLivingRecordScreen()))),
          _link(context, Icons.groups, 'Members', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _MembersScreen()))),
        ])),
        const SizedBox(height: 14),
        const Text('Host Details', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        ...agency.hosts.asMap().entries.map((en) => _hostRow(context, en.key + 1, en.value)),
        const SizedBox(height: 14),
        _RoomRewardsSection(agency: agency),
        const SizedBox(height: 14),
        GoldCard(padding: EdgeInsets.zero, child: ListTile(
          leading: const Icon(Icons.payments, color: AppColors.goldDark),
          title: const Text('Salary System — official Salary Sheet'),
          subtitle: const Text('Official sheet (2026-12-13): 20 tiers, Exchange 20%, 1 USD = 280 PKR. Agency owner sees the full sheet.'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15, color: AppColors.textMuted),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen())),
        )),
      ]),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldBorder, width: 1.8)),
      child: Column(children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
      ]),
    );
  }

  Widget _salaryTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldBorder, width: 1.8)),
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
    final achievedPkr = pkrFromCoins(rec.giftsReceived);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.goldBorder, width: 2)),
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
            Text('Host Salary: ${fmtUsd(hostSalaryUsdFor(achievedPkr))}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.goldDark)),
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

/// Room Rewards summary for the agency's rooms (read-only, preserved).
/// The agency owner sees every host's rooms; claiming stays on the
/// Room Rewards screen.
class _RoomRewardsSection extends StatelessWidget {
  final Agency agency;
  const _RoomRewardsSection({required this.agency});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hostIds = agency.hosts.map((h) => h.host.id).toSet();
    final rooms = state.allRooms.where((r) => hostIds.contains(r.owner.id)).toList();
    if (rooms.isEmpty) return const SizedBox.shrink();
    final totalClaimed = rooms.fold(0, (s, r) => s + state.roomRewardClaimedCoinsFor(r.id));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Room Rewards', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.goldBorder, width: 2)), child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.card_giftcard, color: AppColors.goldDark),
            const SizedBox(width: 8),
            const Expanded(child: Text('Agency total claimed this week', style: TextStyle(fontWeight: FontWeight.w700))),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.goldBorder, width: 2)),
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
// Host Dashboard (point 31)
// ---------------------------------------------------------------------------
class _HostView extends StatelessWidget {
  final Agency agency;
  final HostRecord rec;
  const _HostView({required this.agency, required this.rec});

  @override
  Widget build(BuildContext context) {
    final achievedPkr = pkrFromCoins(rec.giftsReceived);
    final tier = salaryTierFor(achievedPkr);
    final level = tier == null ? 0 : salaryTiers.indexOf(tier) + 1;
    final next = salaryTiers.where((t) => t.targetPkr > achievedPkr).firstOrNull;
    return GradientScaffold(
      title: 'Host Dashboard',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Your Joined Agency', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        // Agency DP beside MEHWISH Agency (point 31).
        _AgencyIdentityCard(agency: agency),
        const SizedBox(height: 12),
        GoldCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            AssetIcon(asset: 'assets/generated/icon_agency.webp', size: 26, fallback: Icons.apartment),
            SizedBox(width: 8),
            Text('Agency Information', style: TextStyle(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _infoCol('Agency Members', '${agency.hosts.length}'),
              _infoCol('Agency ID', agency.id),
              _infoCol('Country', 'PK'),
            ]),
          ),
          const SizedBox(height: 8),
          const Text('This is the agency you have joined. Your host information is shown separately below.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ])),
        const SizedBox(height: 12),
        // Host identity table — all host data (point 31).
        _PersonIdentityCard(
          user: rec.host,
          heading: 'Host Information',
          extraRows: [
            _dataRow('Country', '${rec.host.countryName} (${rec.host.countryCode})'),
            _dataRow('Gifts Received', '${fmtMoney(rec.giftsReceived)} coins'),
            _dataRow('Target Achieved', '${fmtPkr(achievedPkr)} PKR'),
            _dataRow('Level', level == 0 ? '—' : 'Lv $level'),
            _dataRow('Next Target', next == null ? 'Highest level achieved' : '${fmtPkr(next.targetPkr)} PKR'),
            _dataRow('Host Salary', fmtUsd(hostSalaryUsdFor(achievedPkr)), bold: true),
            _dataRow('Live Time', '${rec.hoursLive.toStringAsFixed(1)}h'),
            _dataRow('Points Earned', fmtMoney(rec.salaryCoins)),
          ],
        ),
        const SizedBox(height: 12),
        // Host Data Center card (preserved, v2.0.0 req 20).
        GoldCard(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => _HostDataScreen(agency: agency, rec: rec))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              AssetIcon(asset: 'assets/generated/icon_host_center.webp', size: 30, fallback: Icons.mic),
              SizedBox(width: 10),
              Text('Host Data Center', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            ]),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: AppColors.goldBorderLight),
            ),
            Row(children: [
              AssetIcon(asset: 'assets/generated/icon_chart_gold.webp', size: 30, fallback: Icons.bar_chart),
              SizedBox(width: 10),
              Expanded(child: Text('Open Host Data', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5))),
              Icon(Icons.chevron_right, color: AppColors.goldDeep, size: 24),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        const GoldCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(Icons.lock, color: AppColors.purple),
            title: Text('Your data is private'),
            subtitle: Text('As a host you can see only your own record. Your agency can see your live record, targets and hours.'),
          ),
        ),
        const SizedBox(height: 12),
        GoldCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your Salary (official Salary Sheet)', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Gifts this month: ${fmtPkr(achievedPkr)} PKR value · Points earned: ${formatCount(rec.salaryCoins)}'),
          const SizedBox(height: 4),
          Text('Target achieved: ${fmtPkr(achievedPkr)} PKR'),
          const SizedBox(height: 4),
          Text('Host Salary: ${fmtUsd(hostSalaryUsdFor(achievedPkr))}',
              style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldDark, fontSize: 16)),
          const SizedBox(height: 10),
          GoldButton(label: 'View Salary Sheet', icon: Icons.receipt_long, compact: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalarySheetScreen(hostOnly: true)))),
        ])),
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

/// Host Data Center — host's own record + complete host salary sheet:
/// No. | Target (PKR) | Exchange (PKR) | Exchange (USD) | Host Salary
/// (all columns fit full width — point 32, see SalarySheetTable).
class _HostDataScreen extends StatelessWidget {
  final Agency agency;
  final HostRecord rec;
  const _HostDataScreen({required this.agency, required this.rec});

  @override
  Widget build(BuildContext context) {
    final achievedPkr = pkrFromCoins(rec.giftsReceived);
    final tier = salaryTierFor(achievedPkr);
    final tierNo = tier == null ? 0 : salaryTiers.indexOf(tier) + 1;
    final next = salaryTiers.where((t) => t.targetPkr > achievedPkr).firstOrNull;
    final progress = next == null ? 1.0 : (achievedPkr / next.targetPkr).clamp(0, 1).toDouble();
    return GradientScaffold(
      title: 'Host Data Center',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GoldCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            UserAvatar(user: rec.host, size: 44, showFrame: true),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rec.host.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text('Host ID: ${rec.host.id} · ${agency.name}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
            _AgencyDp(agency: agency, size: 40),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _dataBox(formatCount(rec.giftsReceived), 'Gifts Received (coins)')),
            const SizedBox(width: 8),
            Expanded(child: _dataBox('${rec.hoursLive.toStringAsFixed(1)}h', 'Hours Live')),
            const SizedBox(width: 8),
            Expanded(child: _dataBox(tierNo == 0 ? '—' : 'Lv $tierNo', 'Level')),
          ]),
          const SizedBox(height: 12),
          Text('Gifts this month: ${fmtPkr(achievedPkr)} PKR value · Points earned: ${formatCount(rec.salaryCoins)}',
              style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 10),
          Row(children: [
            const Text('Target Progress', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            const Spacer(),
            Text(
              next == null ? 'Highest tier achieved' : '${fmtPkr(achievedPkr)} / ${fmtPkr(next.targetPkr)} PKR',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ]),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.goldBorderLight.withValues(alpha: 0.45),
            color: AppColors.goldBorder,
            minHeight: 10,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 6),
          Text(
            tier == null
                ? 'Complete the first target (${fmtPkr(salaryTiers.first.targetPkr)} PKR) to unlock your salary tier.'
                : 'Tier No. $tierNo achieved${next == null ? '' : ' · Next target ${fmtPkr(next.targetPkr)} PKR'}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(children: [
            const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 30, fallback: Icons.monetization_on),
            const SizedBox(width: 8),
            const Text('Host Salary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const Spacer(),
            Text(fmtUsd(hostSalaryUsdFor(achievedPkr)),
                style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldDark, fontSize: 19)),
          ]),
        ])),
        const SizedBox(height: 16),
        const Text('Salary Sheet', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 4),
        const Text('1 USD = 280 PKR | No. | Target | Exchange (PKR) | Exchange (USD) | Host Salary',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        const SizedBox(height: 10),
        const SalarySheetTable(hostOnly: true),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: 'Open Host Salary Sheet',
            icon: Icons.receipt_long,
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SalarySheetScreen(hostOnly: true))),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Your data is private — as a host you can see only your own record.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
    );
  }

  Widget _dataBox(String value, String label) => Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.goldBorder, width: 1.8),
        ),
        child: Column(children: [
          FittedBox(fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Received Coins & Level Progress — OFFICIAL target sheet (point 27).
// Level 1–20: Target (PKR) + Host Salary ($) beside it; progress bar
// = real achieved amount vs each level target.
// ---------------------------------------------------------------------------
class _LevelProgressScreen extends StatelessWidget {
  const _LevelProgressScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final received = state.myAgency?.totalGifts ?? 0;
    final achievedPkr = pkrFromCoins(received);
    final tier = salaryTierFor(achievedPkr);
    final level = tier == null ? 0 : salaryTiers.indexOf(tier) + 1;
    final next = salaryTiers.where((t) => t.targetPkr > achievedPkr).firstOrNull;
    return GradientScaffold(
      title: 'Received Coins & Level Progress',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.goldBorder, width: 2)), child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Agency Received Coins  ${fmtMoney(received)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 6),
            Text('Target Achieved  ${fmtPkr(achievedPkr)} PKR'),
            Text('Current Level  ${level == 0 ? '— (below Level 1)' : 'Lv $level'}'),
            Text('Host Salary  ${fmtUsd(hostSalaryUsdFor(achievedPkr))}',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
            Text(next == null
                ? 'Next Target  — (highest level achieved)'
                : 'Next Target  ${fmtPkr(next.targetPkr)} PKR  (${fmtPkr(next.targetPkr - achievedPkr)} PKR remaining)'),
          ]),
        )),
        const SizedBox(height: 10),
        ...salaryTiers.asMap().entries.map((en) {
          final lv = en.key + 1;
          final t = en.value;
          final p = (achievedPkr / t.targetPkr).clamp(0, 1).toDouble();
          final isCurrent = lv == level;
          final done = achievedPkr >= t.targetPkr;
          return Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: isCurrent ? AppColors.goldDeep : AppColors.goldBorder, width: isCurrent ? 2.6 : 2)),
            color: isCurrent ? AppColors.creamBg : null,
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('Level $lv', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                  if (done) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                  ],
                  if (isCurrent) ...[
                    const SizedBox(width: 6),
                    const RoleTagChip(label: 'Current'),
                  ],
                  const Spacer(),
                  Text('Host Salary ${fmtUsd(t.hostUsd)}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark, fontSize: 13)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  Text('Target ${fmtPkr(t.targetPkr)} PKR', style: const TextStyle(fontSize: 12.5)),
                  const Spacer(),
                  Text('${fmtPkr(achievedPkr)} / ${fmtPkr(t.targetPkr)} PKR',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                    value: p,
                    backgroundColor: AppColors.goldBorderLight.withValues(alpha: 0.45),
                    color: done ? AppColors.success : AppColors.goldBorder,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(5)),
              ]),
            ),
          );
        }),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Agency Living Record — full 15 days (point 28), real activity only.
// ---------------------------------------------------------------------------
String _fmtLiveMinutes(int minutes) {
  if (minutes <= 0) return '0m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return h == 0 ? '${m}m' : (m == 0 ? '${h}h' : '${h}h ${m}m');
}

class _AgencyLivingRecordScreen extends StatelessWidget {
  const _AgencyLivingRecordScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final days = state.last15Days();
    final totalLive = days.fold(0, (s, e) => s + e.liveMinutes);
    final totalSending = days.fold(0, (s, e) => s + e.sendingCoins);
    final totalReceiving = days.fold(0, (s, e) => s + e.receivingCoins);
    return GradientScaffold(
      title: 'Agency Living Record',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.goldBorder, width: 1.8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Agency Daily Summary — Last 15 Days', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 12),
            _livingTable(
              const ['Date', 'Live Time', 'Sending (coins)'],
              [
                for (var i = 0; i < days.length; i++)
                  [
                    i == 0 ? '${days[i].dateKey} (Today)' : days[i].dateKey,
                    _fmtLiveMinutes(days[i].liveMinutes),
                    fmtMoney(days[i].sendingCoins),
                  ],
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(11)),
              child: Row(children: [
                const Text('Total (15 days)', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.deepPurple, fontSize: 12.5)),
                const Spacer(),
                Text('${_fmtLiveMinutes(totalLive)} live · ${fmtMoney(totalSending)} sending · ${fmtMoney(totalReceiving)} receiving',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.deepPurple, fontSize: 12)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Host Living Record — same real 15-day activity source.
// ---------------------------------------------------------------------------
class _HostLivingRecordScreen extends StatelessWidget {
  final HostRecord rec;
  const _HostLivingRecordScreen({required this.rec});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final days = state.last15Days();
    return GradientScaffold(
      title: 'Living Record',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: UserAvatar(user: rec.host, size: 56, showFrame: true)),
        const SizedBox(height: 8),
        Center(child: Text(rec.host.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19))),
        Center(child: Text('ID: ${rec.host.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5))),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _sum('Total received coins', formatCount(rec.giftsReceived)),
            _sum('Total live time', '${rec.hoursLive.toStringAsFixed(2)}h'),
            _sum('Host Salary', fmtUsd(hostSalaryUsdFor(pkrFromCoins(rec.giftsReceived)))),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.goldBorder, width: 1.8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Last 15 Days', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 10),
            _livingTable(
              const ['Date', 'Live Time', 'Receiving (coins)'],
              [
                for (var i = 0; i < days.length; i++)
                  [
                    i == 0 ? '${days[i].dateKey} (Today)' : days[i].dateKey,
                    _fmtLiveMinutes(days[i].liveMinutes),
                    fmtMoney(days[i].receivingCoins),
                  ],
              ],
            ),
          ]),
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
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(9)),
      child: Row(children: headers.map((h) => Expanded(child: Text(h, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: AppColors.deepPurple)))).toList()),
    ),
    ...rows.asMap().entries.map((en) => Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            color: en.key.isOdd ? AppColors.creamBg : Colors.white,
            border: const Border(bottom: BorderSide(color: Color(0xFFE8EAF6))),
          ),
          child: Row(children: en.value.map((c) => Expanded(child: Text(c, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)))).toList()),
        )),
  ]);
}

// ---------------------------------------------------------------------------
// Members (point 29) — owner + members from REAL state. The owner row
// is pinned and NEVER filtered out by search; adding a member appends
// via state.addAgencyMember and can never hide/change any existing
// name (names always read from the user objects themselves).
// ---------------------------------------------------------------------------
class _MembersScreen extends StatefulWidget {
  const _MembersScreen();
  @override
  State<_MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<_MembersScreen> {
  String _query = '';
  final Set<String> _adminIds = {};

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final agency = state.myAgency;
    final me = state.currentUser;
    if (agency == null || me == null) {
      return const GradientScaffold(title: 'Member', body: Center(child: Text('No agency found')));
    }
    final owner = me.isAgencyOwner ? me : agency.owner;
    // Members = real agency hosts, owner excluded (shown pinned above).
    final members = agency.hosts.map((h) => h.host).where((u) => u.id != owner.id).toList();
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty
        ? members
        : members.where((u) => u.name.toLowerCase().contains(q) || u.id.contains(q)).toList();
    return GradientScaffold(
      title: 'Member',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(hintText: 'Search for name / ID', prefixIcon: Icon(Icons.search), filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 14),
        const Row(children: [Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 19), SizedBox(width: 6), Text('Owner', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))]),
        // Owner ALWAYS shows with his correct name — search never hides him.
        _memberRow(context, owner, isOwner: true),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.groups, color: AppColors.purple, size: 19),
          const SizedBox(width: 6),
          Text('Member (${members.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const Spacer(),
          GoldButton(label: 'Add Member', icon: Icons.person_add, compact: true,
              onPressed: () => _addMemberSheet(context, state, agency, owner)),
        ]),
        ...shown.map((u) => _memberRow(context, u, isOwner: false)),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(q.isEmpty ? 'No members yet' : 'No member matches your search',
                style: const TextStyle(color: AppColors.textMuted)),
          ),
      ]),
    );
  }

  Future<void> _addMemberSheet(BuildContext context, AppState state, Agency agency, AppUser owner) async {
    final memberIds = agency.hosts.map((h) => h.host.id).toSet()..add(owner.id);
    final candidates = state.users.where((u) => !memberIds.contains(u.id)).toList();
    if (candidates.isEmpty) {
      showToast(context, 'No more users to add');
      return;
    }
    final picked = await showModalBottomSheet<AppUser>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.goldBorder, width: 2),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Add Member', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Adding a member never changes the owner or any existing member name.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 10),
          Flexible(
            child: ListView(shrinkWrap: true, children: [
              for (final u in candidates)
                ListTile(
                  leading: UserAvatar(user: u, size: 42),
                  title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('ID: ${u.id}'),
                  trailing: const Icon(Icons.person_add, color: AppColors.goldDark),
                  onTap: () => Navigator.pop(ctx, u),
                ),
            ]),
          ),
        ]),
      ),
    );
    if (picked == null || !context.mounted) return;
    // Append-only: existing names/rows are untouched (point 29).
    final added = state.addAgencyMember(picked);
    if (context.mounted) {
      showToast(context, added ? '${picked.name} added to ${agency.name}' : '${picked.name} is already a member');
    }
  }

  Widget _memberRow(BuildContext context, AppUser u, {required bool isOwner}) {
    final state = context.read<AppState>();
    final isAdmin = _adminIds.contains(u.id);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.goldBorder, width: 2)),
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: UserAvatar(user: u, size: 46, showFrame: isOwner),
        title: Row(children: [
          Flexible(child: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 6),
          if (u.gender.isNotEmpty) ...[
            Icon(u.gender == 'Female' ? Icons.female : Icons.male,
                size: 15, color: u.gender == 'Female' ? AppColors.pink : AppColors.skyBlue),
            const SizedBox(width: 5),
          ],
          CountryBadge(code: u.countryCode, size: 22),
          const SizedBox(width: 6),
          SmallLevelBadge(level: state.currentUser?.id == u.id ? state.wealthLevel : u.wealthLevel, sending: true),
          const SizedBox(width: 4),
          SmallLevelBadge(level: state.currentUser?.id == u.id ? state.charmLevel : u.charmLevel, sending: false),
          if (isOwner) ...[
            const SizedBox(width: 6),
            const RoleTagChip(label: 'Agency'),
          ],
          if (isAdmin) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(6)),
              child: const Text('Agency Admin', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
            ),
          ],
        ]),
        subtitle: Text('ID: ${u.id}'),
        trailing: isOwner
            ? null
            : PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'admin') {
                    setState(() => isAdmin ? _adminIds.remove(u.id) : _adminIds.add(u.id));
                    showToast(context, isAdmin ? '${u.name} removed as agency admin' : '${u.name} is now an agency admin');
                  } else if (v == 'remove') {
                    // Removes only this member; owner + other names untouched.
                    state.myAgency?.hosts.removeWhere((h) => h.host.id == u.id);
                    setState(() => _adminIds.remove(u.id));
                    showToast(context, '${u.name} removed from the agency');
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'admin', child: Text(isAdmin ? 'Remove agency admin' : 'Set up agency admin')),
                  const PopupMenuItem(value: 'remove', child: Text('Remove from the agency')),
                ],
              ),
      ),
    );
  }
}
