import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';

/// PK Manager page (client request, 2026-12-08; KolaParty operator page).
///
/// Visible ONLY to a user with PK Manager access (AppState.isPkManager —
/// demo switch in Settings until real manager accounts exist). The
/// manager's job, per the client's voice notes: join agencies, listen to
/// hosts' complaints, ban/unban IDs (blacklist). Page data: agencies
/// joined this month, hosts per agency, sending per agency, and the ban
/// list with banned IDs + numbers.
///
/// All figures here are DEMO sample data from the seeded agency until the
/// live backend is connected — never present them as live. AppUser has
/// no phone field, so banned IDs show "No number on file" instead of an
/// invented number.
class ManagerScreen extends StatefulWidget {
  const ManagerScreen({super.key});
  @override
  State<ManagerScreen> createState() => _ManagerScreenState();
}

/// One sample host complaint (demo data only — not a real report).
class _HostComplaint {
  final String id;
  final String hostName;
  final String hostId;
  final String text;
  final DateTime time;
  const _HostComplaint({required this.id, required this.hostName, required this.hostId, required this.text, required this.time});
}

/// SAMPLE complaints (demo only — the client has not sent real ones).
/// Resolved ones are hidden once the manager marks them resolved.
final _sampleComplaints = <_HostComplaint>[
  _HostComplaint(id: 'c1', hostName: 'Mahwish', hostId: '1004', text: 'A guest keeps sending abusive messages in my room during live.', time: DateTime.now().subtract(const Duration(hours: 2))),
  _HostComplaint(id: 'c2', hostName: 'Ayesha Noor', hostId: '1005', text: 'Gift animations lag and freeze during my live sessions.', time: DateTime.now().subtract(const Duration(hours: 5))),
  _HostComplaint(id: 'c3', hostName: 'Maira Ali', hostId: '1007', text: 'A user is spamming the mic and disturbing the other hosts.', time: DateTime.now().subtract(const Duration(days: 1, hours: 3))),
];

class _ManagerScreenState extends State<ManagerScreen> {
  bool _thisMonth = true;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null || !state.isPkManager) {
      return const GradientScaffold(
        title: 'PK Manager',
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This page is only available to PK Managers.\n\nDemo: turn on "PK Manager access" in Settings to preview it.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ),
        ),
      );
    }

    final agencies = state.managerAgencies;
    final hosts = agencies.expand((a) => a.hosts).toList();
    final sendingThisMonth = agencies.fold(0, (s, a) => s + a.totalGifts);
    // Last month has no data in the demo seed — SAMPLE figure (85% of
    // this month), clearly marked, until the backend provides history.
    final sendingLastMonth = (sendingThisMonth * 0.85).round();
    final showSending = _thisMonth ? sendingThisMonth : sendingLastMonth;
    final openComplaints = _sampleComplaints.where((c) => !state.resolvedComplaintIds.contains(c.id)).toList();

    return GradientScaffold(
      title: 'PK Manager',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Header: who the manager is
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              UserAvatar(user: me, size: 52, showFrame: true),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hello, PK ${me.name}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 3),
                Text('PK Manager · UID ${me.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              ])),
              const GlossyIcon(icon: Icons.admin_panel_settings, size: 46, gradient: AppColors.goldGradient, color: AppColors.deepPurple),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        // This Month / Last Month toggle
        Row(children: [
          Expanded(child: _monthPill('This Month', _thisMonth, () => setState(() => _thisMonth = true))),
          const SizedBox(width: 8),
          Expanded(child: _monthPill('Last Month', !_thisMonth, () => setState(() => _thisMonth = false))),
        ]),
        const SizedBox(height: 4),
        Text(_thisMonth ? '01 – end of this month' : '01 – end of last month', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        const SizedBox(height: 12),
        // Stats row
        Row(children: [
          Expanded(child: _statBox('${agencies.length}', 'Agencies joined')),
          const SizedBox(width: 8),
          Expanded(child: _statBox('${hosts.length}', 'Hosts')),
          const SizedBox(width: 8),
          Expanded(child: _statBox(formatCount(showSending), 'Total sending')),
        ]),
        const SizedBox(height: 6),
        Text(
          _thisMonth ? 'Sending this month: ${fmtMoney(showSending)} coins' : 'Sending last month (sample): ${fmtMoney(showSending)} coins',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w700, fontSize: 12.5),
        ),
        const SizedBox(height: 16),
        // Agencies + their hosts, with Ban / Unban
        const Text('Agencies', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        if (agencies.isEmpty)
          const Card(child: ListTile(title: Text('No agencies yet.')))
        else
          ...agencies.map((agency) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: const CircleAvatar(backgroundColor: AppColors.purple, child: Icon(Icons.apartment, color: Colors.white)),
                  title: Text(agency.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('Hosts: ${agency.hosts.length} · Sending: ${fmtMoney(agency.totalGifts)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  children: agency.hosts.map((rec) => _hostRow(context, state, rec)).toList(),
                ),
              )),
        const SizedBox(height: 14),
        // Ban list
        Row(children: [
          const Text('Ban List', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const Spacer(),
          Text('${state.bannedUserIds.length} banned', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        ..._banListRows(context, state),
        const SizedBox(height: 14),
        // Host complaints
        Row(children: [
          const Text('Host Complaints', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const Spacer(),
          Text('${state.resolvedComplaintIds.length} resolved', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        if (openComplaints.isEmpty)
          const Card(child: ListTile(
            leading: Icon(Icons.check_circle, color: AppColors.success),
            title: Text('No open complaints.'),
            subtitle: Text('All sample complaints are resolved.'),
          ))
        else
          ...openComplaints.map((c) => Card(
                margin: const EdgeInsets.only(bottom: 9),
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      UserAvatar(user: AppUser(id: c.hostId, name: c.hostName, avatarSeed: c.hostName), size: 36),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.hostName, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text('ID: ${c.hostId} · ${_fmtTime(c.time)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                      ])),
                    ]),
                    const SizedBox(height: 8),
                    Text(c.text, style: const TextStyle(color: AppColors.textDark, fontSize: 13)),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GoldButton(
                        label: 'Mark resolved',
                        icon: Icons.check,
                        compact: true,
                        onPressed: () async {
                          await state.resolveComplaint(c.id);
                          if (context.mounted) showToast(context, 'Complaint marked resolved');
                        },
                      ),
                    ),
                  ]),
                ),
              )),
        const SizedBox(height: 16),
        const Text(
          'Demo figures — sample data from the seeded agency. Agencies, stats and complaints are placeholders until the live backend is connected.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ]),
    );
  }

  Widget _monthPill(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.goldGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.65)),
        ),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: selected ? AppColors.deepPurple : AppColors.textMuted)),
      ),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
      child: Column(children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.textDark))),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
      ]),
    );
  }

  Widget _hostRow(BuildContext context, AppState state, HostRecord rec) {
    final banned = state.isUserBanned(rec.host.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(children: [
        UserAvatar(user: rec.host, size: 40),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(rec.host.name, style: const TextStyle(fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
            if (banned) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(8)),
                child: const Text('Banned', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ],
          ]),
          const SizedBox(height: 2),
          Text('ID: ${rec.host.id} · Sending: ${fmtMoney(rec.giftsReceived)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        ])),
        _banButton(context, state, rec.host),
      ]),
    );
  }

  List<Widget> _banListRows(BuildContext context, AppState state) {
    final ids = state.bannedUserIds;
    if (ids.isEmpty) {
      return const [
        Card(child: ListTile(
          leading: Icon(Icons.shield_outlined, color: AppColors.purple),
          title: Text('No banned IDs.'),
          subtitle: Text('Banned hosts appear here with their ID and number.'),
        )),
      ];
    }
    return ids.map((id) {
      // AppUser has no phone field — show the ID and note the number is
      // not on file instead of inventing one.
      final user = state.users.firstWhere((u) => u.id == id, orElse: () => AppUser(id: id, name: 'User $id'));
      return Card(
        margin: const EdgeInsets.only(bottom: 9),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(children: [
            UserAvatar(user: user, size: 40),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('ID: ${user.id} · No number on file', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
            ])),
            _banButton(context, state, user),
          ]),
        ),
      );
    }).toList();
  }

  Widget _banButton(BuildContext context, AppState state, AppUser user) {
    final banned = state.isUserBanned(user.id);
    return InkWell(
      onTap: () async {
        if (banned) {
          await state.unbanUser(user.id);
          if (context.mounted) showToast(context, '${user.name} unbanned');
        } else {
          await state.banUser(user.id);
          if (context.mounted) showToast(context, '${user.name} added to the ban list');
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(color: banned ? AppColors.success : AppColors.danger, borderRadius: BorderRadius.circular(12)),
        child: Text(banned ? 'Unban' : 'Ban', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
      ),
    );
  }

  String _fmtTime(DateTime t) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final ampm = t.hour < 12 ? 'AM' : 'PM';
    final time = '$hour:${t.minute.toString().padLeft(2, '0')} $ampm';
    if (t.year == now.year && t.month == now.month && t.day == now.day) return 'Today · $time';
    return '${months[t.month - 1]} ${t.day} · $time';
  }
}
