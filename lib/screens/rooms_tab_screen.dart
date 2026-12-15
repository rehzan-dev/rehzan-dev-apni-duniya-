import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/animation_catalog.dart';
import '../data/demo_data.dart';
import '../data/hoby_data.dart';
import '../widgets/common.dart';
import '../widgets/popups.dart';
import 'voice_room_screen.dart';
import 'search_screen.dart';
import 'events_screen.dart';
import 'rankings_screen.dart';
import '../services/photo_picker.dart';
import 'family_screen.dart';
import 'vip_screen.dart';
import 'manager_screen.dart';
import 'agency_screen.dart';
import 'recharge_center_screen.dart';
import 'event_detail_screen.dart';

/// Room tab / Home (v1.8.0 redesign per the client's HTML demo +
/// screenshots). Top tabs: Mine / Popular / Events (default Popular).
/// Popular: data-driven auto-scrolling banner carousel (Coin Seller,
/// Asia Faisal, Mr. Ali PK Manager, Join Our Team, events, toppers),
/// Wealth / Family tiles, Hot / New / Country segments, ranked room
/// cards with a gold rank corner + crown. No lucky-gift ticker and no
/// Weekly Reward / balance pills row (the reference has none); the
/// Daily Rewards popup on app open stays. Mine: Your Room card,
/// CREATE MY ROOM, Recently / Following / Joined. Events: the
/// EventsScreen content (Official / Room switch + banners).
class RoomsTabScreen extends StatefulWidget {
  const RoomsTabScreen({super.key});
  @override
  State<RoomsTabScreen> createState() => _RoomsTabScreenState();
}

class _RoomsTabScreenState extends State<RoomsTabScreen> {
  int _tab = 1; // 0 Mine, 1 Popular (default), 2 Events
  int _segment = 0; // 0 Hot, 1 New, 2 Country
  int _mineFilter = 0; // 0 Recently, 1 Following, 2 Joined
  Timer? _bannerTimer;
  final PageController _bannerCtrl = PageController();
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _tab != 1 || !_bannerCtrl.hasClients) return;
      final next = (_bannerIndex + 1) % HobyData.popularBanners.length;
      _bannerCtrl.animateToPage(next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    // v1.8.0 — a requested top tab (e.g. the launch Event popup asks for
    // Events) is applied once, then cleared.
    final requested = state.requestedRoomTab;
    if (requested != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _tab = requested);
        state.clearRequestedRoomTab();
      });
    }
    final rooms = List<Room>.of(state.allRooms)..sort((a, b) => b.online.compareTo(a.online));
    final myRooms = state.allRooms.where((r) => r.owner.id == me.id).toList();

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(children: [
          // Header: Mine / Popular / Events + search + create-room icons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(children: [
              _topTab('Mine', _tab == 0, () => setState(() => _tab = 0)),
              const SizedBox(width: 18),
              _topTab('Popular', _tab == 1, () => setState(() => _tab = 1)),
              const SizedBox(width: 18),
              _topTab('Events', _tab == 2, () => setState(() => _tab = 2)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.deepPurple),
                tooltip: 'Search',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
              ),
              // v1.9.0 — "+" enters MY OWN room (client: three separate
              // functions). No own room yet -> create dialog.
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.pink, size: 28),
                tooltip: 'My Room',
                onPressed: () => _openMyRoom(context, state, myRooms),
              ),
            ]),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
              child: _tab == 2
                  ? const EventsContent()
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 16), children: [
                      if (_tab == 1) ...[
                        // Banner carousel — auto-scrolling + swipeable,
                        // 16:9 so the client banners show uncropped.
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: PageView.builder(
                            controller: _bannerCtrl,
                            itemCount: HobyData.popularBanners.length,
                            onPageChanged: (i) { setState(() => _bannerIndex = i); _startBannerTimer(); },
                            itemBuilder: (_, i) {
                              final banner = HobyData.popularBanners[i];
                              return InkWell(
                                onTap: () => _onBannerTap(context, state, banner, rooms),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 4),
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(17),
                                    child: Stack(fit: StackFit.expand, children: [
                                      GeneratedImage(asset: banner.asset, fallbackIcon: Icons.celebration),
                                      // Label only on the generated banners
                                      // — the three client banners already
                                      // carry their own names/text.
                                      if (banner.showLabel)
                                        Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)]))),
                                      if (banner.showLabel)
                                        Positioned(
                                          left: 14, right: 14, bottom: 12,
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                            Text(banner.title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 6)])),
                                            Text(banner.subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
                                          ]),
                                        ),
                                    ]),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(HobyData.popularBanners.length, (i) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: _bannerIndex == i ? 18 : 7, height: 7,
                              decoration: BoxDecoration(color: _bannerIndex == i ? AppColors.goldDark : AppColors.divider, borderRadius: BorderRadius.circular(4)),
                            ))),
                        const SizedBox(height: 14),
                        // Wealth / Family tiles
                        // v1.9.0 — Wealth = top senders ranking (NOT wallet).
                        Row(children: [
                          Expanded(child: _featureTile(context, 'assets/generated/icon_wealth.webp', Icons.workspace_premium, 'Wealth', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RankingsScreen())))),
                          const SizedBox(width: 10),
                          Expanded(child: _featureTile(context, 'assets/generated/icon_family.webp', Icons.groups, 'Family', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FamilyScreen())))),
                        ]),
                        const SizedBox(height: 16),
                        // Segments: Hot / New / Country
                        Row(children: [
                          _segmentTab('Hot', 0, showFlame: true),
                          _segmentTab('New', 1),
                          _segmentTab('Country', 2),
                        ]),
                        const SizedBox(height: 12),
                        if (_segment == 0) _roomGrid(context, rooms, ranked: true),
                        if (_segment == 1) _roomGrid(context, List<Room>.of(state.allRooms)..sort((a, b) => b.id.compareTo(a.id))),
                        if (_segment == 2)
                          ..._countryGroups(rooms).entries.map((en) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  CountryBadge(code: en.value.$1, size: 26),
                                  const SizedBox(width: 8),
                                  Text(en.key, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                  Text(' · ${en.value.$2.length} rooms', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                ]),
                                const SizedBox(height: 8),
                                _roomGrid(context, en.value.$2),
                                const SizedBox(height: 12),
                              ])),
                      ] else ...[
                        // Mine tab (v1.9.0): Your Agency Room card +
                        // Your Room card + CREATE MY ROOM — three
                        // separate functions (client 2026-12-13).
                        _agencyRoomCard(context, state),
                        const SizedBox(height: 12),
                        _myRoomCard(context, state, myRooms),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: GoldButton(label: 'CREATE MY ROOM', onPressed: () => _createRoomDialog(context, state)),
                        ),
                        const SizedBox(height: 16),
                        // Recently / Following / Joined
                        Row(children: [
                          _mineTab(Icons.history, 'Recently', 0),
                          _mineTab(Icons.favorite, 'Following', 1),
                          _mineTab(Icons.group_add, 'Joined', 2),
                        ]),
                        const SizedBox(height: 12),
                        if (_mineFilter == 0) _roomGrid(context, rooms.take(6).toList()),
                        if (_mineFilter == 1)
                          myRooms.isEmpty
                              ? const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('You have no rooms yet — create one!', style: TextStyle(color: AppColors.textMuted)))))
                              : _roomGrid(context, myRooms),
                        if (_mineFilter == 2)
                          () {
                            final joined = state.enteredRoomIds
                                .map((id) => state.allRooms.where((r) => r.id == id).firstOrNull)
                                .whereType<Room>()
                                .toList();
                            if (joined.isEmpty) {
                              return const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('No rooms joined yet — tap a room to join!', style: TextStyle(color: AppColors.textMuted)))));
                            }
                            return _roomGrid(context, joined);
                          }(),
                      ],
                      const SizedBox(height: 84),
                    ]),
            ),
          ),
        ]),
      ),
    );
  }


  /// Your Agency Room (v1.9.0): joined agency DP + name + ID; tap
  /// enters the agency room — no searching for it again.
  Widget _agencyRoomCard(BuildContext context, AppState state) {
    final agency = state.myAgency;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFF6D8), Color(0xFFF6D58A)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.goldDark, width: 1.6),
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: const GeneratedImage(asset: 'assets/generated/apni_duniya_logo.webp', width: 58, height: 58, fallbackIcon: Icons.groups),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(state.joinedAgencyName,
              style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w900, fontSize: 15),
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text('ID: ${state.joinedAgencyId ?? agency?.id ?? ''}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          GoldButton(
            label: 'Your Agency Room',
            compact: true,
            icon: Icons.meeting_room,
            onPressed: () async {
              final room = state.agencyRoom;
              if (room == null) return;
              await state.enterRoom(room);
              if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
            },
          ),
        ])),
        const Icon(Icons.chevron_right, color: AppColors.goldDark),
      ]),
    );
  }

  /// Your Room card (v1.9.0): title = own room name (tap title to
  /// rename), icon/PK area tap sets room DP, arrow enters own room.
  Widget _myRoomCard(BuildContext context, AppState state, List<Room> myRooms) {
    final me = state.currentUser!;
    final room = state.myRoom;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
      child: Row(children: [
        // Icon / PK area — tap to set room DP.
        InkWell(
          onTap: room == null
              ? () => _createRoomDialog(context, state)
              : () async {
                  final bytes = await pickPhotoBytes();
                  if (bytes != null) {
                    await state.setMyRoomPhoto(bytes);
                    if (context.mounted) showToast(context, 'Room DP updated');
                  }
                },
          child: Stack(children: [
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFF57C00)]), borderRadius: BorderRadius.circular(14)),
              child: room?.photoBytes != null
                  ? ClipRRect(borderRadius: BorderRadius.circular(14),
                      child: Image.memory(room!.photoBytes!, width: 58, height: 58, fit: BoxFit.cover))
                  : const Center(child: AssetIcon(asset: 'assets/generated/icon_room.webp', size: 46, fallback: Icons.home_filled)),
            ),
            Positioned(
              right: 4, bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(7)),
                child: Text(me.countryCode, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.textDark)),
              ),
            ),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Title — tap to rename the room.
          InkWell(
            onTap: room == null ? () => _createRoomDialog(context, state) : () => _renameRoomDialog(context, state),
            child: Row(children: [
              Flexible(child: Text(room?.name ?? 'Your Room',
                  style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w900, fontSize: 15),
                  overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 5),
              const Icon(Icons.edit, size: 14, color: AppColors.goldDark),
            ]),
          ),
          const SizedBox(height: 2),
          Text(room == null ? "Let's party with friends now!" : 'Tap name to rename · tap icon for DP',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ])),
        // Arrow — enter own room.
        InkWell(
          onTap: () => _openMyRoom(context, state, myRooms),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_forward, color: AppColors.goldText, size: 20),
          ),
        ),
      ]),
    );
  }

  void _renameRoomDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController(text: state.myRoom?.name ?? '');
    showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Room Name'),
          content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Room name')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            GoldButton(label: 'Save', compact: true, onPressed: () async {
              await state.renameMyRoom(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showToast(context, 'Room name updated');
            }),
          ],
        ));
  }

  Future<void> _openMyRoom(BuildContext context, AppState state, List<Room> myRooms) async {
    final room = state.myRoom ?? (myRooms.isEmpty ? null : myRooms.first);
    if (room == null) {
      _createRoomDialog(context, state);
      return;
    }
    await state.enterRoom(room);
    if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
  }

  void _onBannerTap(BuildContext context, AppState state, PopularBanner banner, List<Room> rooms) {
    switch (banner.kind) {
      case 'logo':
        break; // Apni Duniya logo banner — brand strip, no destination
      case 'coins':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen(openRechargePage: true)));
      case 'asia':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const VipScreen()));
      case 'pk':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerScreen()));
      case 'join':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen()));
      case 'event':
        if (banner.payload.isNotEmpty) {
          final event = eventCatalog.where((e) => e.key == banner.payload).firstOrNull;
          if (event != null) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)));
            return;
          }
        }
        setState(() => _tab = 2);
      case 'toppers':
        _showToppersDialog(context, rooms);
    }
  }

  void _showToppersDialog(BuildContext context, List<Room> rooms) {
    final top = rooms.take(3).toList();
    final medalColors = [AppColors.goldDark, const Color(0xFF9E9E9E), const Color(0xFF8D6E63)];
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Top 1 · 2 · 3'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < top.length; i++)
          ListTile(
            leading: CircleAvatar(backgroundColor: medalColors[i], child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
            title: Text(top[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${formatCount(top[i].online)} online'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              Navigator.pop(ctx);
              await context.read<AppState>().enterRoom(top[i]);
              if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
            },
          ),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ));
  }

  Widget _topTab(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: active ? AppColors.textDark : AppColors.textMuted)),
        const SizedBox(height: 3),
        Container(height: 3, width: 34, decoration: BoxDecoration(color: active ? AppColors.goldDark : Colors.transparent, borderRadius: BorderRadius.circular(2))),
      ]),
    );
  }

  Widget _segmentTab(String label, int index, {bool showFlame = false}) {
    final selected = _segment == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _segment = index),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (showFlame) ...[const LottieAnim(asset: AnimCatalog.lottieHot, size: 20), const SizedBox(width: 2)],
            Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: selected ? AppColors.textDark : AppColors.textMuted)),
          ]),
          const SizedBox(height: 3),
          Container(height: 3, width: 30, decoration: BoxDecoration(color: selected ? AppColors.goldDark : Colors.transparent, borderRadius: BorderRadius.circular(2))),
        ]),
      ),
    );
  }

  Widget _mineTab(IconData icon, String label, int index) {
    final selected = _mineFilter == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _mineFilter = index),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 16, color: selected ? AppColors.goldDark : AppColors.textMuted),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: selected ? AppColors.textDark : AppColors.textMuted)),
          ]),
          const SizedBox(height: 3),
          Container(height: 3, width: 30, decoration: BoxDecoration(color: selected ? AppColors.goldDark : Colors.transparent, borderRadius: BorderRadius.circular(2))),
        ]),
      ),
    );
  }

  Widget _featureTile(BuildContext context, String asset, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
        child: Row(children: [
          AssetIcon(asset: asset, size: 44, fallback: icon),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textDark))),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ]),
      ),
    );
  }

  Map<String, (String, List<Room>)> _countryGroups(List<Room> rooms) {
    final map = <String, (String, List<Room>)>{};
    for (final r in rooms) {
      final code = r.owner.countryCode;
      map.putIfAbsent(r.countryName, () => (code, <Room>[])).$2.add(r);
    }
    return map;
  }

  /// 2-column gold-frame room card (v1.7.0): cover art, name in white
  /// bold with shadow, country text chip, avatar row + online count.
  /// v1.8.0: on the ranked (Hot) grid a gold rank corner + crown are
  /// added, matching the client's Popular design.
  Widget _roomGrid(BuildContext context, List<Room> rooms, {bool ranked = false}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.82),
      itemCount: rooms.length,
      itemBuilder: (_, i) {
        final room = rooms[i];
        final state = context.read<AppState>();
        final seated = [room.owner, ...state.users.where((u) => u.id != room.owner.id).take(3)];
        return InkWell(
          onTap: () async {
            await state.enterRoom(room);
            if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold, width: 2),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 3))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(fit: StackFit.expand, children: [
                GeneratedImage(asset: HobyData.coverAssetForRoom(room.id), fallbackIcon: Icons.music_note),
                Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)]))),
                if (ranked)
                  Positioned(
                    left: 0, top: 0,
                    child: ClipPath(
                      clipper: _RankCornerClipper(),
                      child: Container(
                        width: 46, height: 46,
                        decoration: const BoxDecoration(gradient: AppColors.goldGradient),
                      ),
                    ),
                  ),
                if (ranked)
                  Positioned(
                    left: 6, top: 3,
                    child: Text('${i + 1}', style: const TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w900, fontSize: 14)),
                  ),
                if (ranked)
                  const Positioned(
                    right: 8, top: 8,
                    child: Icon(Icons.workspace_premium, color: AppColors.gold, size: 20, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]),
                  ),
                Positioned(
                  left: 10, right: 10, bottom: 10,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(room.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(9)),
                        child: Text(room.owner.countryCode, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.textDark)),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SizedBox(
                          height: 20,
                          child: Stack(children: [
                            for (var j = 0; j < seated.length && j < 4; j++)
                              Positioned(left: j * 14, child: UserAvatar(user: seated[j], size: 20)),
                          ]),
                        ),
                      ),
                      const Icon(Icons.group, size: 13, color: Colors.white),
                      const SizedBox(width: 2),
                      Text(formatCount(room.online), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }

  void _createRoomDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController(text: state.myRoom?.name ?? "${state.currentUser!.name.split(' ').first}'s Room");
    String category = 'Chat';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: const Text('Create Room'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Room name')),
        const SizedBox(height: 12),
        DropdownButton<String>(
          value: category, isExpanded: true,
          items: ['Chat', 'Music', 'Games', 'Love'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setD(() => category = v!),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () async {
          final name = ctrl.text.trim();
          Navigator.pop(ctx);
          if (name.isEmpty) return;
          await state.createRoom(name: name, category: category);
          if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
        }, child: const Text('Create')),
      ],
    )));
  }
}

/// Gold rank corner (v1.8.0): a right-triangle clipped from the
/// top-left corner of a room card, like the client's .rank style.
class _RankCornerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
