import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'voice_room_screen.dart';
import 'room_grid_screen.dart';
import 'chat_screen.dart';

/// Rooms module (demo §2.4): Explore tab (Top Rooms podium, Weekly Star
/// podium, Explore Rooms rows, Browse by Country) and Me tab (My Room,
/// Recent / Follow / Following).
class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});
  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _ExploreRoom {
  final String name;
  final String id;
  final String country;
  final String code;
  final int online;
  final String tag;
  final IconData icon;
  const _ExploreRoom(this.name, this.id, this.country, this.code, this.online, this.tag, this.icon);
}

const _exploreRooms = <_ExploreRoom>[
  _ExploreRoom("MEHWISH's Room", '2001001', 'Pakistan', 'PK', 128, 'HOT ROOM', Icons.local_florist),
  _ExploreRoom("Fahad's Lounge", '2001002', 'Pakistan', 'PK', 96, 'HOT ROOM', Icons.star),
  _ExploreRoom("Ali's World", '2001003', 'Pakistan', 'PK', 75, 'TOP ROOM', Icons.diamond),
  _ExploreRoom('Dream World', '2001004', 'Pakistan', 'PK', 22, 'NEW ROOM', Icons.flutter_dash),
  _ExploreRoom('Friendship Club', '2001005', 'India', 'IN', 18, 'NEW ROOM', Icons.local_florist),
  _ExploreRoom('Dubai Friends', '2001006', 'UAE', 'AE', 63, 'COUNTRY ROOM', Icons.nightlight_round),
  _ExploreRoom('Saudi Arabia Lounge', '2001007', 'Saudi Arabia', 'SA', 41, 'COUNTRY ROOM', Icons.wb_sunny),
  _ExploreRoom('Turkey Friends', '2001008', 'Turkey', 'TR', 34, 'COUNTRY ROOM', Icons.favorite),
];

class _RoomsScreenState extends State<RoomsScreen> {
  bool _explore = true;
  String _meSection = 'Recent';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Explore Rooms',
      body: Column(children: [
        // Explore / Me tabs
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
            child: Row(children: [
              Expanded(child: _tabButton('Explore', true)),
              Expanded(child: _tabButton('Me', false)),
            ]),
          ),
        ),
        Expanded(child: _explore ? _exploreTab(context) : _meTab(context)),
      ]),
    );
  }

  Widget _tabButton(String label, bool explore) {
    final selected = _explore == explore;
    return InkWell(
      onTap: () => setState(() => _explore = explore),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(gradient: selected ? AppColors.purpleGradient : null, borderRadius: BorderRadius.circular(20), border: selected ? Border.all(color: AppColors.gold.withValues(alpha: 0.7)) : null),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: selected ? AppColors.deepPurple : AppColors.textMuted)),
      ),
    );
  }

  Widget _ticker(String text, Gradient gradient, {bool darkText = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(12)),
      child: Text(text, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: darkText ? AppColors.deepPurple : Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5, letterSpacing: 0.5)),
    );
  }

  // ---------------- Explore ----------------
  Widget _exploreTab(BuildContext context) {
    final filtered = _exploreRooms.where((r) {
      if (_filter == 'All') return true;
      if (_filter == 'Hot') return r.tag == 'HOT ROOM';
      if (_filter == 'New') return r.tag == 'NEW ROOM';
      return r.tag == 'COUNTRY ROOM';
    }).toList();
    return ListView(padding: const EdgeInsets.all(14), children: [
      _ticker('GLOBAL STAR   •   WEEKLY CP   •   RECHARGE ACTIVITY   •   PK BATTLE   •   LUCKY STAR', AppColors.pinkGradient),
      const SizedBox(height: 14),
      const Text('Top Rooms — Top 3 Popular Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      _podium(const [('MEHWISH', Icons.local_florist), ('Fahad', Icons.star), ('Ali', Icons.diamond)]),
      const SizedBox(height: 12),
      _ticker('WEEKLY STAR   •   GLOBAL STAR   •   PK BATTLE   •   WEEKLY CP   •   LUCKY STAR', AppColors.blueGradient),
      const SizedBox(height: 14),
      const Text('Weekly Star — Top 3 Stars', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      _podium(const [('Hadi', Icons.star), ('Sana', Icons.favorite), ('Rayan', Icons.auto_awesome)]),
      const SizedBox(height: 14),
      const Text('Explore Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: ['All', 'Hot', 'New', 'Country'].map((f) {
        final selected = _filter == f;
        return ChoiceChip(
          label: Text(f),
          selected: selected,
          selectedColor: AppColors.purple,
          labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600),
          onSelected: (_) => setState(() => _filter = f),
        );
      }).toList()),
      const SizedBox(height: 8),
      ...filtered.map((r) => _exploreRow(context, r)),
      const SizedBox(height: 10),
      const Text('Browse by Country', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: countryRooms.entries.map((en) => InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Country Rooms', rooms: null, countryMode: true))),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                CountryBadge(code: en.value.$1, size: 24),
                const SizedBox(width: 7),
                Text(en.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ]),
            ),
          )).toList()),
      const SizedBox(height: 14),
      const Center(child: Text('Apni Duniya · Connect Hearts Around The World', style: TextStyle(color: AppColors.pink, fontWeight: FontWeight.w700, fontSize: 12.5))),
    ]);
  }

  Widget _podium(List<(String, IconData)> top) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: _podiumBox(top[1], 2, 64)),
      Expanded(child: _podiumBox(top[0], 1, 82)),
      Expanded(child: _podiumBox(top[2], 3, 64)),
    ]);
  }

  Widget _podiumBox((String, IconData) p, int rank, double height) {
    final color = rank == 1 ? AppColors.gold : rank == 2 ? const Color(0xFF90A4AE) : const Color(0xFFBCAAA4);
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: color, width: 2)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(p.$2, color: color, size: 20),
        Text('TOP $rank', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: color)),
        Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      ]),
    );
  }

  Widget _exploreRow(BuildContext context, _ExploreRoom r) {
    final state = context.read<AppState>();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 46, height: 46,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [avatarColor(r.name), avatarColor(r.name).withValues(alpha: 0.6)])),
          child: Icon(r.icon, color: Colors.white, size: 22),
        ),
        title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('ID: ${r.id} · ${r.country} · ${r.online} Online', style: const TextStyle(fontSize: 11.5)),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(8)),
            child: Text(r.tag, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.goldDark)),
          ),
          const SizedBox(height: 4),
          GoldButton(label: 'Join', compact: true, onPressed: () async {
            final room=state.allRooms.where((x)=>x.id==r.id).firstOrNull; if(room==null){showToast(context,'Room unavailable.');return;}
            await state.enterRoom(room);
            if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
          }),
        ]),
      ),
    );
  }

  // ---------------- Me ----------------
  Widget _meTab(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser!;
    return ListView(padding: const EdgeInsets.all(14), children: [
      _ticker('RECHARGE BONUS   •   DAILY REWARDS   •   SPECIAL COINS OFFERS   •   RECHARGE ACTIVITY', AppColors.goldGradient, darkText: true),
      const SizedBox(height: 14),
      const Text('My Room — Your personal space', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      InkWell(
        onTap: () async {
          final mine = state.allRooms.where((r) => r.owner.id == me.id).firstOrNull; if(mine==null){showToast(context,'Create your room first.');return;}
          await state.enterRoom(mine);
          if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
          child: Row(children: [
            const Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 30),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('My Personal Room', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
              Text('ID: 1000001 · Your Room', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(13)),
              child: const Text('Enter', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AppColors.deepPurple)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Row(children: ['Recent', 'Follow', 'Following'].map((s) {
        final selected = _meSection == s;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(s),
            selected: selected,
            selectedColor: AppColors.purple,
            labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600),
            onSelected: (_) => setState(() => _meSection = s),
          ),
        );
      }).toList()),
      const SizedBox(height: 8),
      if (_meSection == 'Recent') ...[
        const Text('Recently visited rooms', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 6),
        ..._exploreRooms.take(3).map((r) => _exploreRow(context, r)),
      ],
      if (_meSection == 'Follow') ...[
        const Text('People you follow', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 6),
        ...[('Ali Khan', '3001001', 'Pakistan'), ('Sara Noor', '3001002', 'Pakistan'), ('Fahad', '3001003', 'UAE')].map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [avatarColor(p.$1), avatarColor(p.$1).withValues(alpha: 0.6)])),
                  alignment: Alignment.center,
                  child: Text(p.$1[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
                title: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('ID: ${p.$2} · ${p.$3}'),
                trailing: const Text('Following', style: TextStyle(color: AppColors.purple, fontWeight: FontWeight.w700, fontSize: 12.5)),
              ),
            )),
      ],
      if (_meSection == 'Following') ...[
        const Text('Mutual follows and friends', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 6),
        ...[('Ayesha Malik', '3002001'), ('Hassan', '3002002'), ('Mehak', '3002003')].map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [avatarColor(p.$1), avatarColor(p.$1).withValues(alpha: 0.6)])),
                  alignment: Alignment.center,
                  child: Text(p.$1[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
                title: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('ID: ${p.$2} · Mutual follow'),
                trailing: GoldButton(label: 'Message', compact: true, onPressed: () {
                  final peer = state.users.where((u) => u.name == p.$1).firstOrNull; if(peer==null){showToast(context,'User unavailable.');return;}
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: peer)));
                }),
              ),
            )),
      ],
    ]);
  }
}
