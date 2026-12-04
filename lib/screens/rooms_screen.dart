import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import '../data/demo_data.dart';
import 'voice_room_screen.dart';
import 'room_grid_screen.dart';
import 'chat_screen.dart';
import 'search_screen.dart';

/// Rooms Explore module matched to 06-rooms-explore.webp: AD header + coins pill,
/// glowing search bar, Hot/New/Country/Game chips, glossy magenta-purple gold-bordered
/// Live Voice Rooms cards, plus Me tab (My Room / Recent / Follow / Following).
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
  _ExploreRoom("Mawish's Room", '2001001', 'Pakistan', 'PK', 128, 'HOT ROOM', Icons.local_florist),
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
    final state = context.watch<AppState>();
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              RoyalBrandHeader(
                subtitle: 'Rooms • Explore & Earn',
                trailing: RoyalCurrencyPill(
                  icon: Icons.monetization_on_rounded,
                  iconColor: AppColors.goldBright,
                  text: '${formatCount(state.coins)} Coins',
                ),
              ),
              // Search bar matching 06-rooms-explore.webp
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGlassGradient,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.goldLight, width: 1.4),
                    ),
                    child: const Row(children: [
                      Icon(Icons.search_rounded, color: AppColors.goldLight, size: 19),
                      SizedBox(width: 8),
                      Text('Search rooms, hosts, topics...', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
              // Explore / Me toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGlassGradient,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.gold.withOpacity(0.75)),
                  ),
                  child: Row(children: [
                    Expanded(child: _tabButton('Explore', true)),
                    Expanded(child: _tabButton('Me', false)),
                  ]),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(child: _explore ? _exploreTab(context) : _meTab(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String label, bool explore) {
    final selected = _explore == explore;
    return InkWell(
      onTap: () => setState(() => _explore = explore),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          borderRadius: BorderRadius.circular(20),
          border: selected ? Border.all(color: AppColors.goldLight, width: 1.2) : null,
        ),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.textMuted)),
      ),
    );
  }

  Widget _exploreTab(BuildContext context) {
    final filtered = _exploreRooms.where((r) {
      if (_filter == 'All') return true;
      if (_filter == 'Hot') return r.tag == 'HOT ROOM';
      if (_filter == 'New') return r.tag == 'NEW ROOM';
      return r.tag == 'COUNTRY ROOM';
    }).toList();
    return ListView(padding: const EdgeInsets.all(14), children: [
      // Filter pills matching 06-rooms-explore.webp
      Row(
        children: ['All', 'Hot', 'New', 'Country'].map((f) {
          final selected = _filter == f;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkWell(
                onTap: () => setState(() => _filter = f),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.pinkGradient : AppColors.cardBlueGradient,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: selected ? AppColors.goldLight : AppColors.gold.withOpacity(0.55), width: 1.3),
                  ),
                  alignment: Alignment.center,
                  child: Text(f, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                ),
              ),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 14),
      const RoyalSectionHeader(title: 'Live Voice Rooms', icon: Icons.mic_rounded),
      const SizedBox(height: 10),
      ...filtered.map((r) => _exploreRow(context, r)),
      const SizedBox(height: 14),
      const RoyalSectionHeader(title: 'Top Rooms Podium', icon: Icons.workspace_premium_rounded),
      const SizedBox(height: 8),
      _podium(const [('Mawish', Icons.local_florist), ('Fahad', Icons.star), ('Ali', Icons.diamond)]),
      const SizedBox(height: 14),
      const RoyalSectionHeader(title: 'Weekly Star Podium', icon: Icons.auto_awesome_rounded),
      const SizedBox(height: 8),
      _podium(const [('Hadi', Icons.star), ('Sana', Icons.favorite), ('Rayan', Icons.auto_awesome)]),
      const SizedBox(height: 14),
      const RoyalSectionHeader(title: 'Browse by Country', icon: Icons.public_rounded),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: countryRooms.entries.map((en) => InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Country Rooms', rooms: null, countryMode: true))),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGlassGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold.withOpacity(0.7)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  CountryBadge(code: en.value.$1, size: 24),
                  const SizedBox(width: 7),
                  Text(en.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
                ]),
              ),
            )).toList(),
      ),
      const SizedBox(height: 16),
      const Center(child: Text('Apni Duniya · Connect Hearts Around The World', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 12))),
    ]);
  }

  Widget _podium(List<(String, IconData)> top) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: _podiumBox(top[1], 2, 74)),
      Expanded(child: _podiumBox(top[0], 1, 92)),
      Expanded(child: _podiumBox(top[2], 3, 74)),
    ]);
  }

  Widget _podiumBox((String, IconData) p, int rank, double height) {
    final color = rank == 1 ? AppColors.goldBright : rank == 2 ? const Color(0xFFD8E4EC) : const Color(0xFFFFB27D);
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        gradient: rank == 1 ? AppColors.cardMagentaGradient : AppColors.cardGlassGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(p.$2, color: color, size: 22),
        Text('TOP $rank', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: color)),
        Text(p.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      ]),
    );
  }

  Widget _exploreRow(BuildContext context, _ExploreRoom r) {
    final state = context.read<AppState>();
    return RoyalCard(
      margin: const EdgeInsets.only(bottom: 10),
      gradient: r.tag == 'HOT ROOM' ? AppColors.cardMagentaGradient : AppColors.cardBlueGradient,
      onTap: () async {
        final room = Room(id: r.id, name: r.name, owner: state.users[r.online % state.users.length], category: 'Chat', countryName: r.country, online: r.online, seatCount: 20);
        await state.enterRoom(room);
        if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
      },
      child: Row(
        children: [
          GlossyIcon(icon: r.icon, size: 54, gradient: AppColors.purpleGradient),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15))),
                const SizedBox(width: 6),
                const LiveBadge(),
              ]),
              const SizedBox(height: 5),
              Row(children: [
                const Icon(Icons.headphones_rounded, color: AppColors.goldLight, size: 14),
                const SizedBox(width: 4),
                Text('${r.online} listeners', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(width: 10),
                const Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 14),
                const SizedBox(width: 3),
                Text('+${30 + (r.online % 30)} coins/hr', style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 5),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.gold.withOpacity(0.5))),
                  child: Text('${r.country} • ${r.tag}', style: const TextStyle(color: AppColors.goldLight, fontSize: 10, fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                Text('ID: ${r.id}', style: const TextStyle(color: Colors.white60, fontSize: 10.5)),
              ]),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _meTab(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser!;
    return ListView(padding: const EdgeInsets.all(14), children: [
      const RoyalSectionHeader(title: 'My Personal Space', icon: Icons.home_rounded),
      const SizedBox(height: 8),
      RoyalCard(
        gradient: AppColors.purpleGradient,
        onTap: () async {
          final mine = state.allRooms.where((r) => r.owner.id == me.id).firstOrNull ?? state.allRooms.first;
          await state.enterRoom(mine);
          if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
        },
        child: Row(children: [
          const GlossyIcon(icon: Icons.workspace_premium_rounded, size: 46, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('My Personal Room', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5)),
              Text('ID: 1000001 · Your Room', style: TextStyle(color: AppColors.goldLight, fontSize: 12)),
            ]),
          ),
          GoldButton(
            label: 'Enter',
            compact: true,
            onPressed: () async {
              final mine = state.allRooms.where((r) => r.owner.id == me.id).firstOrNull ?? state.allRooms.first;
              await state.enterRoom(mine);
              if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
            },
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Row(
        children: ['Recent', 'Follow', 'Following'].map((s) {
          final selected = _meSection == s;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _meSection = s),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.pinkGradient : AppColors.cardGlassGradient,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: selected ? AppColors.goldLight : AppColors.gold.withOpacity(0.5)),
                ),
                child: Text(s, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 10),
      if (_meSection == 'Recent') ..._exploreRooms.take(3).map((r) => _exploreRow(context, r)),
      if (_meSection == 'Follow')
        ...[
          ('Ali Khan', '3001001', 'Pakistan'),
          ('Sara Noor', '3001002', 'Pakistan'),
          ('Fahad', '3001003', 'UAE'),
        ].map((p) => RoyalCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                const GlossyIcon(icon: Icons.person_rounded, size: 42, gradient: AppColors.pinkGradient),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    Text('ID: ${p.$2} · ${p.$3}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ]),
                ),
                const Text('Following', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ]),
            )),
      if (_meSection == 'Following')
        ...[
          ('Ayesha Malik', '3002001'),
          ('Hassan', '3002002'),
          ('Mehak', '3002003'),
        ].map((p) => RoyalCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                const GlossyIcon(icon: Icons.person_rounded, size: 42, gradient: AppColors.blueGradient),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    Text('ID: ${p.$2} · Mutual follow', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ]),
                ),
                GoldButton(
                  label: 'Message',
                  compact: true,
                  onPressed: () {
                    final peer = state.users.where((u) => u.name == p.$1).firstOrNull ?? state.users.first;
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: peer)));
                  },
                ),
              ]),
            )),
    ]);
  }
}
