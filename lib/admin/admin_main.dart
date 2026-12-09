import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'admin_state.dart';

/// Apni Duniya — Official Admin Dashboard (web build).
/// Build: flutter build web -t lib/admin/admin_main.dart
/// Modules follow Structure Section 20 (T1–T17).
void main() {
  runApp(ChangeNotifierProvider(create: (_) => AdminState(), child: const AdminApp()));
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apni Duniya — Admin Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AdminShell(),
    );
  }
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _page = 0;
  static const _items = [
    (Icons.dashboard, 'Dashboard'),
    (Icons.people, 'Users'),
    (Icons.mic, 'Hosts'),
    (Icons.groups, 'Agencies'),
    (Icons.card_giftcard, 'Gifts'),
    (Icons.monetization_on, 'Coin Packages'),
    (Icons.payments, 'Withdrawals'),
    (Icons.flag, 'Reports'),
    (Icons.campaign, 'Broadcast'),
    (Icons.receipt_long, 'Ledger'),
    (Icons.shield, 'Anti-Fraud'),
    (Icons.settings, 'App Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DashboardPage(), const _UsersPage(), const _HostsPage(), const _AgenciesPage(),
      const _GiftsPage(), const _PackagesPage(), const _WithdrawalsPage(), const _ReportsPage(),
      const _BroadcastPage(), const _LedgerPage(), const _AntiFraudPage(), const _SettingsPage(),
    ];
    return Scaffold(
      body: Row(children: [
        Container(
          width: 232,
          decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
          child: SafeArea(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('APNI DUNIYA', style: TextStyle(color: AppColors.textDark, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                  Text('Admin Dashboard', style: TextStyle(color: AppColors.goldDark, fontSize: 12)),
                ]),
              ),
              Expanded(child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (_, i) => ListTile(
                  leading: Icon(_items[i].$1, color: _page == i ? AppColors.goldDark : AppColors.textMuted, size: 20),
                  title: Text(_items[i].$2, style: TextStyle(color: _page == i ? AppColors.textDark : AppColors.textMuted, fontWeight: _page == i ? FontWeight.w700 : FontWeight.normal, fontSize: 14)),
                  selected: _page == i,
                  selectedTileColor: AppColors.lightPink,
                  onTap: () => setState(() => _page = i),
                ),
              )),
              const Padding(padding: EdgeInsets.all(14), child: Text('Super Admin · v1.6.1', style: TextStyle(color: AppColors.textMuted, fontSize: 11))),
            ]),
          ),
        ),
        Expanded(child: IndexedStack(index: _page, children: pages)),
      ]),
    );
  }
}

class _Page extends StatelessWidget {
  final String title;
  final Widget child;
  const _Page(this.title, this.child);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgSoft,
      appBar: AppBar(backgroundColor: Colors.white, foregroundColor: AppColors.textDark, elevation: 1, title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child),
    );
  }
}

Widget _statCard(String label, String value, IconData icon, Color color) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ]),
      ),
    );

class _DashboardPage extends StatelessWidget {
  const _DashboardPage();
  @override
  Widget build(BuildContext context) {
    return _Page('Dashboard', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      GridView.count(
        crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.5,
        children: [
          _statCard('Total Users', '48,290', Icons.people, AppColors.purple),
          _statCard('Online Now', '3,412', Icons.circle, AppColors.success),
          _statCard('Active Rooms', '286', Icons.mic, AppColors.purple),
          _statCard('Hosts / Agencies', '412 / 38', Icons.groups, AppColors.goldDark),
          _statCard("Today's Recharge", 'Rs 184,500', Icons.monetization_on, AppColors.success),
          _statCard('Gifts Sent Today', '96,340', Icons.card_giftcard, AppColors.purple),
          _statCard('Pending Withdrawals', '2', Icons.payments, Colors.orange),
          _statCard('Open Reports', '2', Icons.flag, AppColors.danger),
        ],
      ),
      const SizedBox(height: 16),
      const Card(child: ListTile(
        leading: Icon(Icons.info, color: AppColors.purple),
        title: Text('Sample dashboard figures'),
        subtitle: Text('In production these numbers come live from the backend (users, Agora rooms, wallet ledger).'),
      )),
    ]));
  }
}

class _UsersPage extends StatelessWidget {
  const _UsersPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('User Management', Card(child: DataTable(
      columns: const [DataColumn(label: Text('User')), DataColumn(label: Text('ID')), DataColumn(label: Text('Level')), DataColumn(label: Text('Points')), DataColumn(label: Text('Status')), DataColumn(label: Text('Action'))],
      rows: st.users.map((u) {
        final banned = st.bannedUsers.contains(u.id);
        return DataRow(cells: [
          DataCell(Row(children: [UserAvatar(user: u, size: 30), const SizedBox(width: 8), Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600))])),
          DataCell(Text(u.id)),
          DataCell(Text('Lv.${u.level}')),
          DataCell(Text(formatCount(u.points))),
          DataCell(Text(banned ? 'BANNED' : 'Active', style: TextStyle(color: banned ? AppColors.danger : AppColors.success, fontWeight: FontWeight.w700))),
          DataCell(TextButton(onPressed: () => st.toggleBan(u), child: Text(banned ? 'Unban' : 'Ban', style: TextStyle(color: banned ? AppColors.success : AppColors.danger)))),
        ]);
      }).toList(),
    )));
  }
}

class _HostsPage extends StatelessWidget {
  const _HostsPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('Host Management', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ...st.agency.hosts.map((h) => Card(child: ListTile(
            leading: UserAvatar(user: h.host, size: 42),
            title: Text(h.host.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${h.hoursLive.toStringAsFixed(0)}h live · ${formatCount(h.giftsReceived)} gifts · target ${(h.targetProgress * 100).round()}%'),
            trailing: Text('Salary ${formatCount(h.salaryCoins)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
          ))),
      const Card(child: ListTile(leading: Icon(Icons.person_add, color: AppColors.purple), title: Text('Host applications are approved/rejected here in production'))),
    ]));
  }
}

class _AgenciesPage extends StatelessWidget {
  const _AgenciesPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    final a = st.agency;
    return _Page('Agency Management', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Card(child: ListTile(
        leading: const Icon(Icons.groups, color: AppColors.purple, size: 30),
        title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${a.id} · Owner: ${a.owner.name} · ${a.hosts.length} hosts · Monthly target ${formatCount(a.monthlyTarget)}'),
        trailing: Text('Gifts ${formatCount(a.totalGifts)}', style: const TextStyle(fontWeight: FontWeight.w800)),
      )),
      const Card(child: ListTile(leading: Icon(Icons.add_business, color: AppColors.purple), title: Text('Create / approve agencies, assign hosts and set targets — from this module in production'))),
    ]));
  }
}

class _GiftsPage extends StatelessWidget {
  const _GiftsPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('Gift Management', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Align(alignment: Alignment.centerRight, child: GoldButton(label: 'Add Gift', icon: Icons.add, onPressed: () => _addGift(context, st))),
      const SizedBox(height: 10),
      Card(child: DataTable(
        columns: const [DataColumn(label: Text('Gift')), DataColumn(label: Text('Price (coins)')), DataColumn(label: Text('Animation')), DataColumn(label: Text('Action'))],
        rows: st.gifts.map((g) => DataRow(cells: [
          DataCell(Row(children: [Icon(giftIcon(g), size: 18, color: AppColors.purple), const SizedBox(width: 6), Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600))])),
          DataCell(Text('${g.coinPrice}')),
          DataCell(Text(g.hasFullAnimation ? 'Full-screen' : 'Small')),
          DataCell(IconButton(icon: const Icon(Icons.delete, color: AppColors.danger, size: 19), onPressed: () => st.removeGift(g))),
        ])).toList(),
      )),
    ]));
  }

  void _addGift(BuildContext context, AdminState st) {
    final name = TextEditingController();
    final price = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Add Gift'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Gift name')),
        TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (coins)')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final p = int.tryParse(price.text) ?? 0;
          if (name.text.trim().isNotEmpty && p > 0) st.addGift(Gift('g${DateTime.now().millisecondsSinceEpoch}', name.text.trim(), p, p >= 999));
          Navigator.pop(ctx);
        }, child: const Text('Add')),
      ],
    ));
  }
}

class _PackagesPage extends StatelessWidget {
  const _PackagesPage();
  @override
  Widget build(BuildContext context) {
    return _Page('Coin Packages', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Card(child: ListTile(leading: Icon(Icons.warning_amber, color: Colors.orange), title: Text('Sample rates'), subtitle: Text('Final coin rates are a client decision (Structure §23) and are edited here.'))),
      const SizedBox(height: 10),
      Card(child: DataTable(
        columns: const [DataColumn(label: Text('Coins')), DataColumn(label: Text('Price (Rs)'))],
        rows: const [
          DataRow(cells: [DataCell(Text('100')), DataCell(Text('20'))]),
          DataRow(cells: [DataCell(Text('500')), DataCell(Text('100'))]),
          DataRow(cells: [DataCell(Text('1,000')), DataCell(Text('200'))]),
          DataRow(cells: [DataCell(Text('5,000')), DataCell(Text('1,000'))]),
          DataRow(cells: [DataCell(Text('12,000')), DataCell(Text('2,300'))]),
          DataRow(cells: [DataCell(Text('30,000')), DataCell(Text('5,500'))]),
        ],
      )),
    ]));
  }
}

class _WithdrawalsPage extends StatelessWidget {
  const _WithdrawalsPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('Withdrawal Requests', Card(child: DataTable(
      columns: const [DataColumn(label: Text('ID')), DataColumn(label: Text('Name')), DataColumn(label: Text('Amount (diamonds)')), DataColumn(label: Text('Method')), DataColumn(label: Text('Status')), DataColumn(label: Text('Action'))],
      rows: List.generate(st.withdrawals.length, (i) {
        final w = st.withdrawals[i];
        return DataRow(cells: [
          DataCell(Text(w['id'] as String)),
          DataCell(Text(w['name'] as String)),
          DataCell(Text(formatCount(w['amount'] as int))),
          DataCell(Text(w['method'] as String)),
          DataCell(Text(w['status'] as String, style: TextStyle(fontWeight: FontWeight.w700, color: w['status'] == 'Approved' ? AppColors.success : (w['status'] == 'Rejected' ? AppColors.danger : Colors.orange)))),
          DataCell(w['status'] == 'Pending'
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  TextButton(onPressed: () => st.setWithdrawalStatus(i, 'Approved'), child: const Text('Approve', style: TextStyle(color: AppColors.success))),
                  TextButton(onPressed: () => st.setWithdrawalStatus(i, 'Rejected'), child: const Text('Reject', style: TextStyle(color: AppColors.danger))),
                ])
              : const Text('—')),
        ]);
      }),
    )));
  }
}

class _ReportsPage extends StatelessWidget {
  const _ReportsPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('Reports & Moderation', Column(children: List.generate(st.reports.length, (i) {
      final r = st.reports[i];
      return Card(child: ListTile(
        leading: const Icon(Icons.flag, color: AppColors.danger),
        title: Text('${r['against']} — ${r['reason']}', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${r['id']} · Status: ${r['status']}'),
        trailing: r['status'] == 'Open' ? GoldButton(label: 'Resolve', onPressed: () => st.resolveReport(i)) : const Icon(Icons.check_circle, color: AppColors.success),
      ));
    })));
  }
}

class _BroadcastPage extends StatefulWidget {
  const _BroadcastPage();
  @override
  State<_BroadcastPage> createState() => _BroadcastPageState();
}

class _BroadcastPageState extends State<_BroadcastPage> {
  final _ctrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('Global Broadcast', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Send a broadcast to all users (appears in the app under Events → Broadcast)', style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 10),
          TextField(controller: _ctrl, maxLength: 240, maxLines: 3, decoration: const InputDecoration(hintText: 'Broadcast message...')),
          Align(alignment: Alignment.centerRight, child: GoldButton(label: 'Send Broadcast', onPressed: () {
            if (_ctrl.text.trim().isEmpty) return;
            st.sendBroadcast(_ctrl.text.trim());
            _ctrl.clear();
            showToast(context, 'Broadcast sent');
          })),
        ]),
      )),
      const SizedBox(height: 12),
      ...st.broadcasts.map((b) => Card(child: ListTile(leading: const Icon(Icons.campaign, color: AppColors.purple), title: Text(b)))),
    ]));
  }
}

class _LedgerPage extends StatelessWidget {
  const _LedgerPage();
  @override
  Widget build(BuildContext context) {
    return const _Page('Transactions Ledger', Card(child: ListTile(
      leading: Icon(Icons.receipt_long, color: AppColors.purple),
      title: Text('Complete money ledger'),
      subtitle: Text('Every recharge, gift, conversion and withdrawal is recorded with ID, time and both sides of the movement. Filterable and exportable in production. Balances can never be edited directly — adjustments create a new ledger entry.'),
    )));
  }
}

class _AntiFraudPage extends StatelessWidget {
  const _AntiFraudPage();
  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    return _Page('Anti-Fraud & Security', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Card(child: ListTile(leading: Icon(Icons.phonelink_lock, color: AppColors.purple), title: Text('One device — one account'), subtitle: Text('Device binding is enforced at sign-in. A device can hold only one active account.'))),
      const Card(child: ListTile(leading: Icon(Icons.block, color: AppColors.danger), title: Text('Permanent ban'), subtitle: Text('Banned users are blocked by account + device + IP together.'))),
      Card(child: ListTile(leading: const Icon(Icons.router, color: AppColors.purple), title: const Text('Blocked IPs'), subtitle: Text(st.blockedIps.isEmpty ? 'No IPs blocked' : st.blockedIps.join(', ')))),
      Card(child: ListTile(leading: const Icon(Icons.devices, color: AppColors.purple), title: const Text('Blocked devices'), subtitle: Text(st.blockedDevices.isEmpty ? 'No devices blocked' : st.blockedDevices.join(', ')))),
      Card(child: ListTile(leading: const Icon(Icons.people, color: AppColors.purple), title: const Text('Currently banned users'), subtitle: Text(st.bannedUsers.isEmpty ? 'None' : '${st.bannedUsers.length} user(s) banned — manage from Users'))),
    ]));
  }
}

class _SettingsPage extends StatefulWidget {
  const _SettingsPage();
  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  final _host = TextEditingController();
  final _agency = TextEditingController();
  final _seats = TextEditingController();
  final _minW = TextEditingController();
  bool _init = false;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AdminState>();
    if (!_init) {
      _host.text = st.hostSharePct.toStringAsFixed(0);
      _agency.text = st.agencySharePct.toStringAsFixed(0);
      _seats.text = '${st.defaultSeats}';
      _minW.text = '${st.minWithdrawal}';
      _init = true;
    }
    return _Page('App Settings', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Card(child: ListTile(leading: Icon(Icons.warning_amber, color: Colors.orange), title: Text('Client decisions'), subtitle: Text('Commission split, seat rules and limits are set here. Values below are the current samples until the client confirms (Structure §23).'))),
      const SizedBox(height: 12),
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _host, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Host share %')),
          const SizedBox(height: 10),
          TextField(controller: _agency, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Agency share %')),
          const SizedBox(height: 10),
          TextField(controller: _seats, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Default mic seats per room')),
          const SizedBox(height: 10),
          TextField(controller: _minW, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Minimum withdrawal (diamonds)')),
          const SizedBox(height: 14),
          Align(alignment: Alignment.centerRight, child: GoldButton(label: 'Save Settings', onPressed: () {
            st.saveSettings(
              host: double.tryParse(_host.text) ?? st.hostSharePct,
              agency: double.tryParse(_agency.text) ?? st.agencySharePct,
              seats: int.tryParse(_seats.text) ?? st.defaultSeats,
              minWithdraw: int.tryParse(_minW.text) ?? st.minWithdrawal,
            );
            showToast(context, 'Settings saved');
          })),
        ]),
      )),
    ]));
  }
}
