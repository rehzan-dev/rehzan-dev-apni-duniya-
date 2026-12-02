import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'voice_room_screen.dart';

/// Rooms Explore with search + filters, and My Room management (Modules C & E).
class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});
  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _filter = 'All';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Voice Rooms',
      body: Column(children: [
        TabBar(
          controller: _tabs,
          labelColor: AppColors.purple,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.gold,
          tabs: const [Tab(text: 'Explore'), Tab(text: 'My Room')],
        ),
        Expanded(child: TabBarView(controller: _tabs, children: [_explore(context), _myRoom(context)])),
      ]),
    );
  }

  Widget _explore(BuildContext context) {
    final state = context.watch<AppState>();
    var rooms = state.allRooms.where((r) =>
        (_filter == 'All' || r.category == _filter || (_filter == 'Country' && r.countryName == 'Pakistan')) &&
        (r.name.toLowerCase().contains(_query.toLowerCase()) || r.id.contains(_query))).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextField(
          decoration: const InputDecoration(hintText: 'Search rooms by name or ID', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(children: ['All', 'Music', 'Chat', 'Games', 'Love', 'Country'].map((f) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(label: Text(f), selected: _filter == f, onSelected: (_) => setState(() => _filter = f)),
        )).toList()),
      ),
      Expanded(
        child: rooms.isEmpty
            ? const Center(child: Text('No rooms found', style: TextStyle(color: AppColors.textMuted)))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: rooms.length,
                itemBuilder: (_, i) {
                  final r = rooms[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: UserAvatar(user: r.owner, size: 48),
                      title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                      subtitle: Text('ID: ${r.id} · ${r.online} online · ${r.category} · ${r.seatCount} mics'),
                      trailing: GoldButton(label: 'Join', onPressed: () async {
                        await state.enterRoom(r);
                        if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
                      }),
                    ),
                  );
                },
              ),
      ),
    ]);
  }

  Widget _myRoom(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser!;
    final myRoom = Room(id: '1000001', name: '${me.name}\'s Room', owner: me, category: 'Chat', online: 0, seatCount: 15);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            UserAvatar(user: me, size: 52, showFrame: true),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(myRoom.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
              Text('ID: ${myRoom.id} · Your personal room', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
          ]),
          const SizedBox(height: 14),
          GoldButton(label: 'Enter My Room', icon: Icons.mic, onPressed: () async {
            await state.enterRoom(myRoom);
            if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
          }),
        ]),
      ),
      const SizedBox(height: 16),
      const Text('Room Settings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      Card(child: Column(children: [
        const ListTile(leading: Icon(Icons.edit, color: AppColors.purple), title: Text('Room Name & Cover'), subtitle: Text('Change room name and cover photo'), trailing: Icon(Icons.chevron_right)),
        const Divider(height: 1),
        const ListTile(leading: Icon(Icons.campaign, color: AppColors.purple), title: Text('Announcement'), subtitle: Text('Welcome text shown to everyone who enters'), trailing: Icon(Icons.chevron_right)),
        const Divider(height: 1),
        ListTile(leading: const Icon(Icons.mic, color: AppColors.purple), title: const Text('Mic Seats'), subtitle: Text('${myRoom.seatCount} seats — seat rules are set by admin'), trailing: const Icon(Icons.chevron_right)),
        const Divider(height: 1),
        const ListTile(leading: Icon(Icons.lock, color: AppColors.purple), title: Text('Privacy'), subtitle: Text('Public room'), trailing: Icon(Icons.chevron_right)),
      ])),
      const SizedBox(height: 12),
      const Text('🕘 Recently Visited', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      ...state.allRooms.take(3).map((r) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: UserAvatar(user: r.owner, size: 42),
              title: Text(r.name, overflow: TextOverflow.ellipsis),
              subtitle: Text('ID: ${r.id} · ${r.online} online'),
              trailing: const Icon(Icons.chevron_right, size: 18),
              onTap: () async {
                await state.enterRoom(r);
                if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
              },
            ),
          )),
    ]);
  }
}
