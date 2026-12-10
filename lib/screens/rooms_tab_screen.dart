import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/animation_catalog.dart';
import '../data/hoby_data.dart';
import '../widgets/common.dart';
import '../widgets/popups.dart';
import 'voice_room_screen.dart';
import 'search_screen.dart';
import 'events_screen.dart';
import 'home_screen.dart';
import 'games_entry_screen.dart';

/// Room tab / Home (v1.7.0 Hoby-style rewrite).
/// Header: Mine / Recommend tabs, home + search icons, dismissible
/// lucky-gift ticker, Weekly Reward pill, search bar, slim balance
/// pills, 3-banner carousel. Recommend segments: Hot / New / Country /
/// Games. Room cards are 2-column gold-frame cards.
class RoomsTabScreen extends StatefulWidget {
  const RoomsTabScreen({super.key});
  @override
  State<RoomsTabScreen> createState() => _RoomsTabScreenState();
}

class _RoomsTabScreenState extends State<RoomsTabScreen> {
  bool _mine = false; // false = Recommend, true = Mine
  int _segment = 0; // 0 Hot, 1 New, 2 Country, 3 Games
  bool _tickerVisible = true;
  int _tickerIndex = 0;
  Timer? _tickerTimer;
  Timer? _bannerTimer;
  final PageController _bannerCtrl = PageController();
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    // Ticker rotates demo messages every ~5s. Ticker content is demo
    // (names from seed users) — comment only, not real events.
    _tickerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && _tickerVisible) setState(() => _tickerIndex++);
    });
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_bannerIndex + 1) % HobyData.homeBanners.length;
      _bannerCtrl.animateToPage(next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    _bannerTimer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    final rooms = List<Room>.of(state.allRooms)..sort((a, b) => b.online.compareTo(a.online));
    final myRooms = state.allRooms.where((r) => r.owner.id == me.id).toList();

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(children: [
          // Header: Mine / Recommend + home + search icons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(children: [
              _topTab('Mine', _mine, () => setState(() => _mine = true)),
              const SizedBox(width: 18),
              _topTab('Recommend', !_mine, () => setState(() => _mine = false)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.home, color: AppColors.deepPurple),
                tooltip: 'Classic Home',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.deepPurple),
                tooltip: 'Search',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.pink, size: 28),
                tooltip: 'Create Room',
                onPressed: () => _createRoomDialog(context, state),
              ),
            ]),
          ),
          // Lucky-gift ticker (dismissible, session only)
          if (_tickerVisible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  const Icon(Icons.card_giftcard, color: AppColors.goldText, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(_tickerText(state), style: const TextStyle(color: AppColors.goldText, fontSize: 11.5, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9)),
                    child: const Text('100 Times', style: TextStyle(color: AppColors.goldDark, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 4),
                  InkWell(onTap: () => setState(() => _tickerVisible = false), child: const Icon(Icons.close, size: 15, color: AppColors.goldText)),
                ]),
              ),
            ),
          // Weekly Reward pill + balance pills
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
            child: Row(children: [
              InkWell(
                onTap: () => showDialog(context: context, builder: (_) => const DailyRewardsPopup()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(16)),
                  child: const Row(children: [
                    Icon(Icons.emoji_events, color: AppColors.goldText, size: 15),
                    SizedBox(width: 5),
                    Text('Weekly Reward', style: TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w800, fontSize: 12)),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _pill(Icons.monetization_on, AppColors.gold, '${formatCount(state.coins)} Coins')),
              const SizedBox(width: 6),
              Expanded(child: _pill(Icons.diamond, AppColors.skyBlue, '${formatCount(state.diamonds)} Points')),
              const SizedBox(width: 6),
              Expanded(child: _pill(Icons.auto_awesome, AppColors.purple, '${formatCount(state.rubies)} Rubies')),
            ]),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                child: const Row(children: [Icon(Icons.search, color: AppColors.textMuted, size: 19), SizedBox(width: 8), Text('Search users or rooms...', style: TextStyle(color: AppColors.textMuted))]),
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 16), children: [
                // Banner carousel
                SizedBox(
                  height: 150,
                  child: PageView.builder(
                    controller: _bannerCtrl,
                    itemCount: HobyData.homeBanners.length,
                    onPageChanged: (i) => setState(() => _bannerIndex = i),
                    itemBuilder: (_, i) {
                      final banner = HobyData.homeBanners[i];
                      return InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsScreen())),
                        child: Container(
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Stack(fit: StackFit.expand, children: [
                              GeneratedImage(asset: banner.$1, fallbackIcon: Icons.celebration),
                              Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)]))),
                              Positioned(
                                left: 14, bottom: 12,
                                child: Text(banner.$2, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 6)])),
                              ),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(HobyData.homeBanners.length, (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _bannerIndex == i ? 18 : 7, height: 7,
                      decoration: BoxDecoration(color: _bannerIndex == i ? AppColors.goldDark : AppColors.divider, borderRadius: BorderRadius.circular(4)),
                    ))),
                const SizedBox(height: 12),
                if (!_mine) ...[
                  // Recommend segments: Hot / New / Country / Games
                  Row(children: [
                    _segmentTab('Hot', 0, showFlame: true),
                    _segmentTab('New', 1),
                    _segmentTab('Country', 2),
                    _segmentTab('Games', 3),
                  ]),
                  const SizedBox(height: 12),
                  if (_segment == 0) _roomGrid(context, rooms),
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
                  if (_segment == 3)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.6),
                      itemCount: HobyData.gameEntries.length,
                      itemBuilder: (_, i) {
                        final g = HobyData.gameEntries[i];
                        return InkWell(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              GlossyIcon(icon: g.$2, size: 34, gradient: AppColors.blueGradient),
                              const SizedBox(height: 6),
                              Text(g.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                              const SizedBox(height: 2),
                              Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(9)), child: const Text('Coming soon', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.goldDark))),
                            ]),
                          ),
                        );
                      },
                    ),
                ] else ...[
                  // Mine tab: My Personal Room + Recent + Follow
                  InkWell(
                    onTap: () async {
                      final mine = myRooms.isNotEmpty ? myRooms.first : state.allRooms.first;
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
                          Text('Your room — enter anytime', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ])),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(13)),
                            child: const Text('Enter', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AppColors.goldText))),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Recent', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  _roomGrid(context, rooms.take(3).toList()),
                  const SizedBox(height: 14),
                  const Text('Follow', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (myRooms.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('You have no rooms yet — create one!', style: TextStyle(color: AppColors.textMuted)))))
                  else
                    _roomGrid(context, myRooms),
                ],
                const SizedBox(height: 84),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  String _tickerText(AppState state) {
    // Demo ticker content — rotating lucky-gift messages.
    final users = state.users;
    if (users.isEmpty) return 'Welcome to Apni Duniya';
    final u = users[_tickerIndex % users.length];
    return '${u.name} send lucky gift Pigeon won a 100X times bonus';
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

  Map<String, (String, List<Room>)> _countryGroups(List<Room> rooms) {
    final map = <String, (String, List<Room>)>{};
    for (final r in rooms) {
      final code = r.owner.countryCode;
      map.putIfAbsent(r.countryName, () => (code, <Room>[])).$2.add(r);
    }
    return map;
  }

  Widget _pill(IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 4),
        Flexible(child: Text(label, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 11), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  /// 2-column gold-frame room card (v1.7.0): cover art, name in white
  /// bold with shadow, country text chip, avatar row + online count.
  Widget _roomGrid(BuildContext context, List<Room> rooms) {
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
                GeneratedImage(asset: HobyData.coverAssetFor(room.category), fallbackIcon: Icons.music_note),
                Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)]))),
                Positioned(
                  left: 10, right: 10, bottom: 10,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(room.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]), maxLines: 2, overflow: TextOverflow.ellipsis),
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
    final ctrl = TextEditingController(text: "${state.currentUser!.name.split(' ').first}'s Room");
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
