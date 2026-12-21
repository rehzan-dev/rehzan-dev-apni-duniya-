import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Manager & Official Control Dashboard (v2.0.0, req 19) — client's
/// HTML file `Apni_Duniya_Manager_Official_Dashboard_Agency_Table_
/// Column_Order_Updated__2.html` implemented exactly: Manager Panel /
/// Official Panel switch, 8 manager tiles, 4 official tiles, agency
/// request + complaint forms, performance periods, tables with the
/// exact column order (Agency Name | Agency ID | Host Name | Host ID
/// | Country | Hosts | Date | Status), approve/reject, notifications,
/// host lookup, messages. White + gold theme, black text, golden 3D
/// tile icons (no emoji). Data persists locally in AppState — demo
/// prototype, as the HTML footer states.
///
/// Visible ONLY with PK Manager access (AppState.isPkManager — demo
/// switch in Settings until real manager accounts exist).
class ManagerScreen extends StatefulWidget {
  const ManagerScreen({super.key});
  @override
  State<ManagerScreen> createState() => _ManagerScreenState();
}

class _Tile {
  final String asset;
  final IconData fallback;
  final String title;
  final String subtitle;
  final String section;
  const _Tile(this.asset, this.fallback, this.title, this.subtitle, this.section);
}

const _managerTiles = <_Tile>[
  _Tile('assets/generated/mgr_agency_request.webp', Icons.apartment, 'Agency Request', 'Submit a New Agency Request for a Host', 'agencyForm'),
  _Tile('assets/generated/mgr_report.webp', Icons.trending_up, 'Agency & Host Report', 'This Month, Previous Month, and All-Time Performance', 'performance'),
  _Tile('assets/generated/mgr_my_agencies.webp', Icons.work, 'My Agencies', 'View agency requests submitted by you', 'myAgencies'),
  _Tile('assets/generated/mgr_complaint.webp', Icons.edit_note, 'Complaint Box', 'Submit a Complaint and Send It to the Official', 'complaintForm'),
  _Tile('assets/generated/mgr_complaint_history.webp', Icons.list_alt, 'Complaint History', 'View Complaints and Official Decisions', 'myComplaints'),
  _Tile('assets/generated/mgr_notifications.webp', Icons.notifications, 'Official Notifications', 'Receive Official approval or rejection updates', 'notifications'),
  _Tile('assets/generated/mgr_host_lookup.webp', Icons.search, 'Host Lookup', 'Search your records by Host ID', 'hostLookup'),
  _Tile('assets/generated/mgr_messages.webp', Icons.mail, 'Messages', 'Message / Note for the Official or Host', 'messages'),
];

const _officialTiles = <_Tile>[
  _Tile('assets/generated/mgr_approval.webp', Icons.workspace_premium, 'Agency Approval Requests', 'Agency requests submitted by Managers', 'officialAgencies'),
  _Tile('assets/generated/mgr_ban.webp', Icons.shield, 'Ban Approval Requests', 'Review complaints and ban requests', 'officialComplaints'),
  _Tile('assets/generated/mgr_all_reports.webp', Icons.bar_chart, 'All Manager Reports', 'Agency and host performance across Managers', 'allReports'),
  _Tile('assets/generated/mgr_history.webp', Icons.history, 'Approval History', 'Record of approved and rejected requests', 'history'),
];

class _ManagerScreenState extends State<ManagerScreen> {
  bool _official = false;
  String? _section;
  String _period = 'month'; // month | last | all
  List<Map<String, dynamic>>? _lookupResult;

  // Agency request form
  final _hostId = TextEditingController();
  final _country = TextEditingController();
  final _hostName = TextEditingController();
  final _agencyName = TextEditingController();
  final _contact = TextEditingController();
  final _hostCount = TextEditingController();
  final _managerNote = TextEditingController();
  // Complaint form
  final _reporterId = TextEditingController();
  final _reporterName = TextEditingController();
  final _accusedId = TextEditingController();
  final _complaintType = TextEditingController();
  final _complaintDetails = TextEditingController();
  final _evidence = TextEditingController();
  // Host lookup
  final _lookupId = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _hostId, _country, _hostName, _agencyName, _contact, _hostCount,
      _managerNote, _reporterId, _reporterName, _accusedId,
      _complaintType, _complaintDetails, _evidence, _lookupId,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _sectionTitle {
    for (final t in [..._managerTiles, ..._officialTiles]) {
      if (t.section == _section) return t.title;
    }
    return 'Details';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.currentUser == null || !state.isPkManager) {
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          _header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              children: [
                if (_section == null) _home(state) else _workSection(state),
                const SizedBox(height: 22),
                const Text('APNI DUNIYA · Role-based approval workflow · Demo prototype',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF75664D), fontSize: 11)),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ---------------------------------------------------------------- header
  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFD6AD59), width: 2)),
        boxShadow: [BoxShadow(color: Color(0x22B88B33), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(children: [
        Row(children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 19, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('APNI DUNIYA',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1, color: Colors.black)),
              SizedBox(height: 2),
              Text('MANAGER & OFFICIAL CONTROL',
                  style: TextStyle(fontSize: 10, letterSpacing: 0.6, color: Colors.black)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _rolePill('Manager Panel', !_official, () => setState(() {
                _official = false;
                _section = null;
              }))),
          const SizedBox(width: 8),
          Expanded(child: _rolePill('Official Panel', _official, () => setState(() {
                _official = true;
                _section = null;
              }))),
        ]),
      ]),
    );
  }

  Widget _rolePill(String label, bool active, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? const Color(0xFFB98525) : const Color(0xFFC99A3C), width: active ? 2.2 : 1.5),
          boxShadow: active
              ? [const BoxShadow(color: Color(0xFFE8CF91), blurRadius: 0, spreadRadius: 1.5)]
              : [const BoxShadow(color: Color(0x2298701E), blurRadius: 5, offset: Offset(0, 2))],
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: active ? FontWeight.w900 : FontWeight.w700, fontSize: 13.5, color: Colors.black)),
      ),
    );
  }

  // ------------------------------------------------------------------ home
  Widget _home(AppState state) {
    final tiles = _official ? _officialTiles : _managerTiles;
    return Column(children: [
      const AssetIcon(asset: 'assets/generated/icon_crown_gold2.webp', size: 56, fallback: Icons.workspace_premium),
      const SizedBox(height: 4),
      Text(_official ? 'Official Control Dashboard' : 'Manager Dashboard',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 27, color: Colors.black)),
      const SizedBox(height: 4),
      Text(_official ? 'Final approvals, decisions, and control' : 'Manage agencies, hosts, requests, and complaints',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Colors.black)),
      const SizedBox(height: 16),
      _notice(_official
          ? const TextSpan(children: [
              TextSpan(text: 'Official Control: ', style: TextStyle(fontWeight: FontWeight.w900)),
              TextSpan(text: 'Review requests and approve or reject agencies and ban requests.'),
            ])
          : const TextSpan(children: [
              TextSpan(text: 'Manager Permissions: ', style: TextStyle(fontWeight: FontWeight.w900)),
              TextSpan(text: 'The Manager can submit requests and reports. Only the Official can approve agencies and make ban decisions.'),
            ])),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.94,
        children: tiles.map(_tile).toList(),
      ),
    ]);
  }

  Widget _tile(_Tile t) {
    return GoldCard(
      padding: const EdgeInsets.all(14),
      onTap: () => setState(() => _section = t.section),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 62, height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            gradient: const RadialGradient(
              center: Alignment(-0.4, -0.6),
              colors: [Color(0xFFFFFDF1), Color(0xFFFFE6A0), Color(0xFFD8A83E), Color(0xFF9B6818)],
            ),
            border: Border.all(color: const Color(0xFFF0D48B)),
            boxShadow: const [BoxShadow(color: Color(0x5576531D), blurRadius: 8, offset: Offset(0, 4))],
          ),
          padding: const EdgeInsets.all(7),
          child: AssetIcon(asset: t.asset, size: 48, fallback: t.fallback),
        ),
        const SizedBox(height: 10),
        Text(t.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: Colors.black)),
        const SizedBox(height: 4),
        Expanded(
          child: Text(t.subtitle,
              style: const TextStyle(fontSize: 11.5, height: 1.35, color: Colors.black),
              overflow: TextOverflow.fade),
        ),
      ]),
    );
  }

  Widget _notice(TextSpan span) => GoldCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: RichText(
          text: TextSpan(style: const TextStyle(fontSize: 12.5, height: 1.6, color: Colors.black), children: [span]),
        ),
      );

  // -------------------------------------------------------------- sections
  Widget _workSection(AppState state) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _btn('← Back', () => setState(() => _section = null)),
        const SizedBox(width: 12),
        Expanded(child: Text(_sectionTitle,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.black))),
      ]),
      const SizedBox(height: 16),
      switch (_section) {
        'agencyForm' => _agencyForm(state),
        'performance' => _performance(state),
        'myAgencies' => _agencyTable(state.managerAgencyRequests),
        'complaintForm' => _complaintForm(state),
        'myComplaints' => _complaintTable(state.managerComplaints),
        'notifications' => _notifications(state),
        'hostLookup' => _hostLookup(state),
        'messages' => _messages(),
        'officialAgencies' => _agencyTable(state.managerAgencyRequests, official: true, state: state),
        'officialComplaints' => _complaintTable(state.managerComplaints, official: true, state: state),
        'allReports' => _allReports(state),
        'history' => _history(state),
        _ => const SizedBox.shrink(),
      },
    ]);
  }

  Widget _card(String title, Widget child) => GoldCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)),
          const SizedBox(height: 12),
          child,
        ]),
      );

  Widget _field(String label, TextEditingController ctrl, String hint,
      {bool required = true, TextInputType? keyboard, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboard,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13.5, color: Colors.black),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9A8C75), fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFD6AD59), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFB98525), width: 2),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _btn(String label, VoidCallback onTap,
      {bool primary = false, bool danger = false, bool good = false, bool small = false}) {
    final border = danger
        ? const Color(0xFFC97870)
        : good
            ? const Color(0xFF7EAE87)
            : primary
                ? const Color(0xFFB98525)
                : const Color(0xFFC99A3C);
    final fg = danger
        ? const Color(0xFFA33B35)
        : good
            ? const Color(0xFF36784B)
            : Colors.black;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: small
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 7)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: primary ? 2.2 : 1.5),
          boxShadow: const [BoxShadow(color: Color(0x2298701E), blurRadius: 5, offset: Offset(0, 2))],
        ),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: small ? 11.5 : 13.5, color: fg)),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ agency form
  Widget _agencyForm(AppState state) {
    return Column(children: [
      _card('New Agency Request', Column(children: [
        _field('Host ID', _hostId, 'Host ID'),
        _field('Country Code', _country, 'e.g. +92'),
        _field('Host Name', _hostName, 'Host Name'),
        _field('Requested Agency Name', _agencyName, 'Agency Name'),
        _field('Mobile / Contact (Optional)', _contact, 'Contact Number', required: false),
        _field('Number of Hosts in this Agency', _hostCount, 'e.g. 12', keyboard: TextInputType.number),
        _field('Manager Note', _managerNote, 'Additional information for the Official', required: false, maxLines: 3),
        Align(
          alignment: Alignment.centerLeft,
          child: _btn('Send to Official for Approval', () async {
            final required = [_hostId, _country, _hostName, _agencyName, _hostCount];
            if (required.any((c) => c.text.trim().isEmpty)) {
              showToast(context, 'Please fill all required fields.');
              return;
            }
            final n = int.tryParse(_hostCount.text.trim());
            if (n == null || n < 0) {
              showToast(context, 'Please enter a valid host count.');
              return;
            }
            await state.submitAgencyRequest({
              'hostId': _hostId.text.trim(),
              'country': _country.text.trim(),
              'hostName': _hostName.text.trim(),
              'agencyName': _agencyName.text.trim(),
              'contact': _contact.text.trim(),
              'hostCount': n,
              'managerNote': _managerNote.text.trim(),
            });
            for (final c in [_hostId, _country, _hostName, _agencyName, _contact, _hostCount, _managerNote]) {
              c.clear();
            }
            if (!mounted) return;
            showToast(context, 'Agency request sent to the Official.');
            setState(() => _section = 'myAgencies');
          }, primary: true),
        ),
      ])),
      const SizedBox(height: 14),
      _notice(const TextSpan(
          text: 'After submission, the status will remain Pending until the Official makes a decision. The Manager cannot approve an Agency.')),
    ]);
  }

  // --------------------------------------------------------- complaint form
  Widget _complaintForm(AppState state) {
    return Column(children: [
      _card('Submit a New Complaint', Column(children: [
        _field('Complainant ID', _reporterId, 'Complainant ID'),
        _field('Complainant Name', _reporterName, 'Name', required: false),
        _field('Accused User ID', _accusedId, 'Accused User ID'),
        _field('Complaint Type', _complaintType, ''),
        _field('Full Complaint Details', _complaintDetails,
            'What happened? When did it happen? Provide full details.', maxLines: 4),
        _field('Evidence / Record Reference (Optional)', _evidence,
            'Chat, room, date, or evidence reference', required: false, maxLines: 3),
        Align(
          alignment: Alignment.centerLeft,
          child: _btn('Send to Official for Ban Review', () async {
            final required = [_reporterId, _accusedId, _complaintType, _complaintDetails];
            if (required.any((c) => c.text.trim().isEmpty)) {
              showToast(context, 'Please fill all required fields.');
              return;
            }
            await state.submitManagerComplaint({
              'reporterId': _reporterId.text.trim(),
              'reporterName': _reporterName.text.trim(),
              'accusedId': _accusedId.text.trim(),
              'type': _complaintType.text.trim(),
              'details': _complaintDetails.text.trim(),
              'evidence': _evidence.text.trim(),
            });
            for (final c in [_reporterId, _reporterName, _accusedId, _complaintType, _complaintDetails, _evidence]) {
              c.clear();
            }
            if (!mounted) return;
            showToast(context, 'Complaint sent to the Official for review.');
            setState(() => _section = 'myComplaints');
          }, primary: true),
        ),
      ])),
      const SizedBox(height: 14),
      _notice(const TextSpan(
          text: "The Manager can only forward the complaint and ban request to the Official. A ban can take place only after the Official's approval. Incorrect or incomplete complaints may be returned for further review.")),
    ]);
  }

  // ------------------------------------------------------------ performance
  bool _isMonth(Object? iso, int offset) {
    final d = DateTime.tryParse('${iso ?? ''}');
    if (d == null) return false;
    final now = DateTime.now();
    final target = DateTime(now.year, now.month + offset);
    return d.year == target.year && d.month == target.month;
  }

  Widget _performance(AppState state) {
    final approved = state.managerAgencyRequests.where((a) => a['status'] == 'Approved').toList();
    final selected = _period == 'all'
        ? approved
        : approved.where((a) => _isMonth(a['created'], _period == 'last' ? -1 : 0)).toList();
    final total = selected.fold<int>(0, (s, a) => s + ((a['hostCount'] as num?)?.toInt() ?? 0));
    final working = (total * 0.75).round();
    final inactive = total - working;
    final title = _period == 'all' ? 'All-Time Record' : _period == 'last' ? 'Previous Month' : 'This Month';
    return Column(children: [
      _card('Select Period', Wrap(spacing: 8, runSpacing: 8, children: [
        _btn('This Month', () => setState(() => _period = 'month'), primary: _period == 'month'),
        _btn('Previous Month', () => setState(() => _period = 'last'), primary: _period == 'last'),
        _btn('All-Time Record', () => setState(() => _period = 'all'), primary: _period == 'all'),
      ])),
      const SizedBox(height: 14),
      _card('$title — Approved Agencies', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.1,
          children: [
            _stat('${selected.length}', 'Approved Agencies'),
            _stat('$total', 'Hosts in These Agencies'),
            _stat('$working', 'Working Hosts (Estimated)'),
            _stat('$inactive', 'Not Working (Estimated)'),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Important: The request form records the total host count only. Accurate Working / Not Working totals require real host activity or attendance data from a backend. These figures are demo estimates only.',
          style: TextStyle(fontSize: 12.5, height: 1.55, color: Colors.black),
        ),
      ])),
      const SizedBox(height: 14),
      _card('Agency Joining History', _agencyTableBody(selected)),
    ]);
  }

  Widget _stat(String value, String label) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD6AD59), width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.black)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black)),
        ]),
      );

  // ----------------------------------------------------------- notifications
  Widget _notifications(AppState state) {
    final rows = <({String kind, String name, String status, String decision, Object? created})>[
      for (final x in state.managerAgencyRequests.where((a) => a['status'] != 'Pending'))
        (kind: 'Agency', name: '${x['agencyName'] ?? ''}', status: '${x['status']}', decision: '${x['decision'] ?? ''}', created: x['created']),
      for (final x in state.managerComplaints.where((c) => c['status'] != 'Pending Official Review'))
        (kind: 'Complaint', name: 'Accused ID: ${x['accusedId'] ?? ''}', status: '${x['status']}', decision: '${x['decision'] ?? ''}', created: x['created']),
    ];
    if (rows.isEmpty) return _empty('No new approvals or decisions have been received yet.');
    return _card('Official Decisions', Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                Text('${r.kind} · ${r.name}', style: const TextStyle(fontSize: 13.5, color: Colors.black)),
                _statusPill(r.status),
              ]),
              const SizedBox(height: 3),
              Text('${r.decision} — ${_dateOf(r.created)}',
                  style: const TextStyle(fontSize: 11.5, color: Colors.black)),
            ]),
          ),
      ],
    ));
  }

  // ------------------------------------------------------------- host lookup
  Widget _hostLookup(AppState state) {
    return _card('Find Host', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _field('Host ID', _lookupId, 'Host ID'),
      _btn('Search', () {
        final id = _lookupId.text.trim();
        setState(() => _lookupResult =
            state.managerAgencyRequests.where((a) => '${a['hostId']}' == id).toList());
      }, primary: true),
      if (_lookupResult != null) ...[
        const SizedBox(height: 14),
        if (_lookupResult!.isEmpty)
          const Text('No agency request was found for this Host ID.',
              style: TextStyle(fontSize: 13, color: Colors.black))
        else
          _agencyTableBody(_lookupResult!),
      ],
    ]));
  }

  // ---------------------------------------------------------------- messages
  Widget _messages() {
    return _card('Message / Note', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text(
        'In this demo, notes are attached to the relevant request or complaint record. A backend is required for live chat.',
        style: TextStyle(fontSize: 13, height: 1.55, color: Colors.black),
      ),
      const SizedBox(height: 14),
      _btn('View Official Notifications', () => setState(() => _section = 'notifications')),
    ]));
  }

  // -------------------------------------------------------------- all reports
  Widget _allReports(AppState state) {
    final agencies = state.managerAgencyRequests;
    final complaints = state.managerComplaints;
    return Column(children: [
      _card('Manager Performance Summary', GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.1,
        children: [
          _stat('${agencies.where((a) => a['status'] == 'Approved').length}', 'Approved Agencies'),
          _stat('${agencies.where((a) => a['status'] == 'Pending').length}', 'Pending Requests'),
          _stat('${complaints.length}', 'Total Complaints'),
          _stat('${complaints.where((c) => c['banned'] == true).length}', 'Approved Bans'),
        ],
      )),
      const SizedBox(height: 14),
      _agencyTable(agencies, official: true, state: state),
    ]);
  }

  // ------------------------------------------------------------------ history
  Widget _history(AppState state) {
    final a = state.managerAgencyRequests.where((x) => x['status'] != 'Pending').toList();
    final c = state.managerComplaints.where((x) => x['status'] != 'Pending Official Review').toList();
    return Column(children: [
      _card('Agency Decisions', _agencyTableBody(a)),
      const SizedBox(height: 14),
      _card('Complaint Decisions', _complaintTableBody(c)),
    ]);
  }

  // ------------------------------------------------------------------- tables
  Widget _empty(String text) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.black)),
      );

  String _dateOf(Object? iso) {
    final d = DateTime.tryParse('${iso ?? ''}');
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Widget _statusPill(String status) {
    final (bg, fg, border) = switch (status) {
      'Approved' || 'Ban Approved' => (const Color(0xFFF1FBF3), const Color(0xFF267342), const Color(0xFF7EAE87)),
      'Rejected' => (const Color(0xFFFFF2F0), const Color(0xFFA33B35), const Color(0xFFC97870)),
      _ => (const Color(0xFFFFF8E8), const Color(0xFF8A6118), const Color(0xFFDFC27F)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(status, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
    );
  }

  Widget _table(List<String> headers, List<List<Widget>> rows) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFC99A3C), width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFFFFAF0)),
            headingTextStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Colors.black),
            dataTextStyle: const TextStyle(fontSize: 12, color: Colors.black),
            columnSpacing: 18,
            horizontalMargin: 10,
            border: const TableBorder(
              horizontalInside: BorderSide(color: Color(0xFFD6AD59)),
              verticalInside: BorderSide(color: Color(0xFFD6AD59)),
            ),
            columns: [for (final h in headers) DataColumn(label: Text(h))],
            rows: [for (final r in rows) DataRow(cells: [for (final c in r) DataCell(c)])],
          ),
        ),
      ),
    );
  }

  /// Agency table — column order EXACT (client HTML __2):
  /// Agency Name | Agency ID | Host Name | Host ID | Country | Hosts |
  /// Date | Status (+ Decision for the Official).
  Widget _agencyTable(List<Map<String, dynamic>> arr, {bool official = false, AppState? state}) {
    if (arr.isEmpty) return _empty('There are no agency requests yet.');
    return _card(
      official ? 'All Agency Approval Requests' : 'Your Agency Requests',
      _agencyTableBody(arr, official: official, state: state),
    );
  }

  Widget _agencyTableBody(List<Map<String, dynamic>> arr, {bool official = false, AppState? state}) {
    if (arr.isEmpty) return _empty('There are no agency requests yet.');
    return _table(
      ['Agency Name', 'Agency ID', 'Host Name', 'Host ID', 'Country', 'Hosts', 'Date', 'Status', if (official) 'Decision'],
      [
        for (final x in arr)
          [
            Text('${x['agencyName'] ?? ''}'),
            Text('${x['id'] ?? ''}'),
            Text('${x['hostName'] ?? ''}'),
            Text('${x['hostId'] ?? ''}'),
            Text('${x['country'] ?? ''}'),
            Text('${x['hostCount'] ?? 0}'),
            Text(_dateOf(x['created'])),
            _statusPill('${x['status'] ?? 'Pending'}'),
            if (official)
              x['status'] == 'Pending'
                  ? Row(mainAxisSize: MainAxisSize.min, children: [
                      _btn('Approve', () => state?.decideAgencyRequest('${x['id']}', true), good: true, small: true),
                      const SizedBox(width: 6),
                      _btn('Reject', () => state?.decideAgencyRequest('${x['id']}', false), danger: true, small: true),
                    ])
                  : const Text('Decision Saved'),
          ],
      ],
    );
  }

  /// Complaint table — Complaint ID | Complainant | Accused User ID |
  /// Details | Date | Status (+ Official Decision).
  Widget _complaintTable(List<Map<String, dynamic>> arr, {bool official = false, AppState? state}) {
    if (arr.isEmpty) return _empty('There are no complaints yet.');
    return _card(
      official ? 'Ban Approval Review' : 'Your Complaints',
      _complaintTableBody(arr, official: official, state: state),
    );
  }

  Widget _complaintTableBody(List<Map<String, dynamic>> arr, {bool official = false, AppState? state}) {
    if (arr.isEmpty) return _empty('There are no complaints yet.');
    return _table(
      ['Complaint ID', 'Complainant', 'Accused User ID', 'Details', 'Date', 'Status', if (official) 'Official Decision'],
      [
        for (final x in arr)
          [
            Text('${x['id'] ?? ''}'),
            Text('${(x['reporterName'] as String?)?.isNotEmpty == true ? x['reporterName'] : '—'}\n${x['reporterId'] ?? ''}'),
            Text('${x['accusedId'] ?? ''}'),
            SizedBox(
              width: 200,
              child: Text(
                  '${x['type'] ?? ''}\n${x['details'] ?? ''}\nEvidence: ${(x['evidence'] as String?)?.isNotEmpty == true ? x['evidence'] : 'Not provided'}'),
            ),
            Text(_dateOf(x['created'])),
            _statusPill('${x['status'] ?? 'Pending Official Review'}'),
            if (official)
              x['status'] == 'Pending Official Review'
                  ? Row(mainAxisSize: MainAxisSize.min, children: [
                      _btn('Approve Ban', () => state?.decideManagerComplaint('${x['id']}', true), good: true, small: true),
                      const SizedBox(width: 6),
                      _btn('Reject', () => state?.decideManagerComplaint('${x['id']}', false), danger: true, small: true),
                    ])
                  : Text(x['banned'] == true ? 'Ban Approved / Complete' : 'Decision Saved'),
          ],
      ],
    );
  }
}
