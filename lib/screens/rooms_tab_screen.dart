import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/animation_catalog.dart';
import '../widgets/anim_widgets.dart';
import 'voice_room_screen.dart';
import 'search_screen.dart';
import 'events_screen.dart';
import 'home_screen.dart';

/// Room tab (Hoby-style, v1.6.0) — the app's home tab.
/// Segments: Recommend / My Rooms / Country, plus search, Daily/Weekly
/// ranks, create-room entry and an Events link. The old Home screen's
/// menu, banners and coin-seller card live on via HomeScreen, reachable
/// from the "More" entry in the Room tab's header menu.
class RoomsTabScreen extends StatefulWidget {
  const RoomsTabScreen({super.key});
  @override
  State<RoomsTabScreen> createState() => _RoomsTabScreenState();
}

class _RoomsTabScreenState extends State<RoomsTabScreen> {
  int _segment = 0; // 0 Recommend, 1 My Rooms, 2 Country
  bool _dailyRank = true;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    final rooms = List<Room>.of(state.allRooms)..sort((a, b) => b.online.compareTo(a.online));
    final myRooms = state.allRooms.where((r) => r.owner.id == me.id).toList();
    final ranked = List<AppUser>.of(state.users)..sort((a, b) => b.points.compareTo(a.points));

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(children: [
              UserAvatar(user: me, size: 42, showFrame: true),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 16), overflow: TextOverflow.ellipsis),
                Text('ID: ${me.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
              ])),
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.pink, size: 28),
                tooltip: 'Create Room',
                onPressed: () => _createRoomDialog(context, state),
              ),
              IconButton(
                icon: const Icon(Icons.apps, color: AppColors.deepPurple),
                tooltip: 'Classic Home',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeScreen())),
              ),
              IconButton(
                icon: Badge(isLabelVisible: state.unreadNotifications > 0, label: Text('${state.unreadNotifications}'), child: const Icon(Icons.notifications_outlined, color: AppColors.deepPurple)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsScreen())),
              ),
            ]),
          ),
          // Balance pills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(children: [
              Expanded(child: _pill(context, Icons.monetization_on, AppColors.gold, '${formatCount(state.coins)} Coins')),
              const SizedBox(width: 8),
              Expanded(child: _pill(context, Icons.diamond, AppColors.skyBlue, '${formatCount(state.diamonds)} Points')),
              const SizedBox(width: 8),
              Expanded(child: _pill(context, Icons.auto_awesome, AppColors.purple, '${formatCount(state.rubies)} Rubies')),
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
                // Segments: Recommend / My Rooms / Country
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
                  child: Row(children: [
                    _segmentButton('Recommend', 0),
                    _segmentButton('My Rooms', 1),
                    _segmentButton('Country', 2),
                  ]),
                ),
                const SizedBox(height: 14),
                if (_segment == 0) ...[
                  // Daily / Weekly ranks
                  Row(children: [
                    const Expanded(child: Text('Top Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                    // Hot-rooms flame, second variant (Hoby hot1 Lottie).
                    const LottieAnim(asset: AnimCatalog.lottieHot1, size: 24),
                    const SizedBox(width: 4),
                    _rankChip('Daily', true),
                    const SizedBox(width: 6),
                    _rankChip('Weekly', false),
                  ]),
                  const SizedBox(height: 8),
                  // Rank background effect (Hoby rankBg SVGA, staged).
                  Stack(children: [
                    const Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaRankBg, size: 92, fallbackIcon: null)),
                    SizedBox(
                      height: 92,
                      child: Row(children: [
                        for (int i = 0; i < 3 && i < ranked.length; i++)
                          Expanded(child: _rankCard(ranked[i], i + 1)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  // Events link
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
                      child: const Row(children: [
                        Icon(Icons.celebration, color: AppColors.goldDark, size: 26),
                        SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Events & Rewards', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                          Text('Running events, PK battles and lucky draws', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ])),
                        Icon(Icons.chevron_right, color: AppColors.textMuted),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(children: [
                    Text('Recommended Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    SizedBox(width: 6),
                    // Hot-rooms flame (Hoby hot Lottie).
                    LottieAnim(asset: AnimCatalog.lottieHot, size: 24),
                  ]),
                  const SizedBox(height: 8),
                  ...rooms.map((r) => _roomTile(context, r)),
                ],
                if (_segment == 1) ...[
                  const Text('My Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 12),
                  if (myRooms.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('You have no rooms yet — create one!', style: TextStyle(color: AppColors.textMuted)))))
                  else
                    ...myRooms.map((r) => _roomTile(context, r)),
                  const SizedBox(height: 12),
                  const Text('Recently visited', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...rooms.take(3).map((r) => _roomTile(context, r)),
                ],
                if (_segment == 2) ...[
                  const Text('Rooms by Country', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  ..._countryGroups(rooms).entries.map((en) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ExpansionTile(
                          leading: CountryBadge(code: en.value.$1),
                          title: Text(en.key, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${en.value.$2.length} rooms'),
                          children: en.value.$2.map((r) => _roomTile(context, r, inCard: true)).toList(),
                        ),
                      )),
                ],
                const SizedBox(height: 84),
              ]),
            ),
          ),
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

  Widget _pill(BuildContext context, IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 5),
        Flexible(child: Text(label, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 12), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _segmentButton(String label, int index) {
    final selected = _segment == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _segment = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(gradient: selected ? AppColors.purpleGradient : null, borderRadius: BorderRadius.circular(20), border: selected ? Border.all(color: AppColors.gold.withValues(alpha: 0.7)) : null),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: selected ? AppColors.deepPurple : AppColors.textMuted)),
        ),
      ),
    );
  }

  Widget _rankChip(String label, bool daily) {
    final selected = _dailyRank == daily;
    return InkWell(
      onTap: () => setState(() => _dailyRank = daily),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(gradient: selected ? AppColors.pinkGradient : null, color: selected ? null : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
        child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: selected ? Colors.white : AppColors.textDark)),
      ),
    );
  }

  Widget _rankCard(AppUser user, int rank) {
    final color = rank == 1 ? AppColors.gold : rank == 2 ? const Color(0xFF90A4AE) : const Color(0xFFBCAAA4);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: color, width: 1.6)),
      child: Column(children: [
        UserAvatar(user: user, size: 40, showFrame: rank == 1),
        const SizedBox(height: 4),
        Text('TOP $rank', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10.5, color: color)),
        Text(user.name.split(' ').first, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12), overflow: TextOverflow.ellipsis),
      ]),
    );
  }

  Widget _roomTile(BuildContext context, Room room, {bool inCard = false}) {
    final tile = ListTile(
      leading: UserAvatar(user: room.owner, size: 46, showFrame: true),
      title: Text(room.name, style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('ID: ${room.id} · ${room.online} online · ${room.category} · ${room.countryName}'),
      trailing: GoldButton(label: 'Join', compact: true, onPressed: () async {
        await context.read<AppState>().enterRoom(room);
        if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
      }),
      onTap: () async {
        await context.read<AppState>().enterRoom(room);
        if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
      },
    );
    if (inCard) return tile;
    return Card(margin: const EdgeInsets.only(bottom: 10), child: tile);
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
