import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'rooms_screen.dart';
import 'room_grid_screen.dart';
import '../data/demo_data.dart';
import 'voice_room_screen.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';
import 'recharge_center_screen.dart';
import 'pk_screen.dart';

/// Home / My Home (Structure Module B) + Rooms discovery (Module C).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    final seller = state.users.first;

    List<Room> rooms = List.of(state.allRooms)..sort((a, b) => b.online.compareTo(a.online));

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: Row(children: [
                UserAvatar(user: me, size: 44, showFrame: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(me.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16), overflow: TextOverflow.ellipsis)),
                      if (me.verified) const Icon(Icons.verified, color: AppColors.gold, size: 16),
                    ]),
                    Row(children: [
                      LevelChip(level: me.level),
                      const SizedBox(width: 6),
                      const Icon(Icons.star, color: AppColors.gold, size: 14),
                      Text(' ${me.points}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ]),
                  ]),
                ),
                InkWell(
                  onTap: () => _languageSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(14)),
                    child: const Row(children: [Icon(Icons.language, color: Colors.white, size: 15), SizedBox(width: 4), Text('EN', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))]),
                  ),
                ),
                IconButton(
                  icon: Badge(isLabelVisible: state.unreadNotifications > 0, label: Text('${state.unreadNotifications}'), child: const Icon(Icons.notifications_outlined, color: Colors.white)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                ),
              ]),
            ),
            // Balance pills (approved design: coin + points pills)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(children: [
                Expanded(child: _balancePill(context, Icons.monetization_on, AppColors.gold, '${formatCount(state.coins)} Coins')),
                const SizedBox(width: 8),
                Expanded(child: _balancePill(context, Icons.diamond, AppColors.skyBlue, '${formatCount(state.diamonds)} Points')),
                const SizedBox(width: 8),
                GoldButton(label: 'Recharge', icon: Icons.add, compact: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen()))),
              ]),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  child: const Row(children: [Icon(Icons.search, color: AppColors.textMuted, size: 19), SizedBox(width: 8), Text('Search users or rooms...', style: TextStyle(color: AppColors.textMuted))]),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Welcome banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20)),
                      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Welcome to Apni Duniya!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                        SizedBox(height: 4),
                        Text('A beautiful world of friendship and happiness', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // Coin seller card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(children: [
                          Row(children: [
                            UserAvatar(user: seller, size: 42),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Flexible(child: Text(seller.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), overflow: TextOverflow.ellipsis)),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(6)),
                                  child: const Text('COIN SELLER', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.deepPurple)),
                                ),
                              ]),
                              const SizedBox(height: 2),
                              const Text('03007715069', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.4), softWrap: false),
                            ])),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Expanded(child: Text('Official coin seller', style: TextStyle(color: AppColors.textMuted, fontSize: 12))),
                            GoldButton(label: 'Recharge', compact: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen()))),
                          ]),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Today's message
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.wb_sunny, color: AppColors.goldDark),
                        title: const Text("Today's Message", style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text('Share love, friendship and happiness. Make new friends and enjoy every moment.'),
                        onTap: () => _dailyMessage(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Category buttons (demo §1: Hot / New / Country open
                    // their own room pages; Game awaits the client's list)
                    Row(children: [
                      _categoryButton(context, Icons.local_fire_department, 'Hot', AppColors.pink, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Hot Rooms', rooms: hotRooms)))),
                      _categoryButton(context, Icons.star, 'New', AppColors.goldDark, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'New Rooms', rooms: newRooms)))),
                      _categoryButton(context, Icons.public, 'Country', AppColors.royalBlue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Country Rooms', rooms: null, countryMode: true)))),
                      _categoryButton(context, Icons.sports_esports, 'Game', AppColors.violet, () => showToast(context, 'Games module — game names to be confirmed by client')),
                    ]),
                    const SizedBox(height: 8),
                    // Top users
                    const Text('Top Users', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 106,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.users.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final u = state.users[i];
                          return SizedBox(
                            width: 72,
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              UserAvatar(user: u, size: 50, showFrame: i < 3),
                              const SizedBox(height: 5),
                              Text(u.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 1),
                              Text('${formatCount(u.points)} points', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                            ]),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Featured live room
                    if (state.allRooms.isNotEmpty) _liveRoomCard(context, state.allRooms.first),
                    const SizedBox(height: 14),
                    // Event banners
                    Row(children: [
                      Expanded(child: _bannerCard(context, Icons.flash_on, 'PK Battle', 'Compete live', AppColors.danger, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PkScreen())))),
                      const SizedBox(width: 10),
                      Expanded(child: _bannerCard(context, Icons.star, 'Weekly Star', 'Top of the week', AppColors.violet, () => showToast(context, 'Weekly Star ranking — see Events tab'))),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: _bannerCard(context, Icons.auto_awesome, 'Lucky Star', 'Play & collect points', AppColors.success, () => showToast(context, 'Lucky Star event — see Events tab'))),
                      const SizedBox(width: 10),
                      Expanded(child: _bannerCard(context, Icons.sports_esports, 'Games', 'Play now', AppColors.purple, () => showToast(context, 'Games module — game names to be confirmed by client'))),
                    ]),
                    const SizedBox(height: 16),
                    // Rooms list
                    Row(children: [
                      const Expanded(child: Text('Voice Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                      TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomsScreen())), child: const Text('See All')),
                    ]),
                    ...rooms.take(4).map((r) => _roomTile(context, r)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _liveRoomCard(BuildContext context, Room room) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.deepPurple, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        UserAvatar(user: room.owner, size: 46, showFrame: true),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))),
            const SizedBox(width: 6),
            const Text('Voice Room Live', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
          const SizedBox(height: 3),
          Text(room.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
          Text('${room.online} listening • ${room.category}', style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
        ])),
        GoldButton(label: 'Join Room', compact: true, onPressed: () async {
          await context.read<AppState>().enterRoom(room);
          if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
        }),
      ]),
    );
  }

  Widget _categoryButton(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.35))),
            child: Column(children: [
              Icon(icon, color: color, size: 21),
              const SizedBox(height: 3),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _balancePill(BuildContext context, IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white38)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 5),
        Flexible(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _bannerCard(BuildContext context, IconData icon, String title, String sub, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(0.35))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(icon, color: color, size: 17), const SizedBox(width: 5), Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 14.5))]),
          const SizedBox(height: 3),
          Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        ]),
      ),
    );
  }

  Widget _roomTile(BuildContext context, Room room) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: UserAvatar(user: room.owner, size: 46),
        title: Text(room.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
        subtitle: Text('ID: ${room.id} · ${room.online} online · ${room.category}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 15, color: AppColors.textMuted),
        onTap: () async {
          await context.read<AppState>().enterRoom(room);
          if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
        },
      ),
    );
  }

  void _dailyMessage(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text("Today's Message"),
      content: const Text('Welcome to Apni Duniya!\n\nShare love, friendship and happiness.\nMake new friends and enjoy every moment.\nStay connected and spread smiles!'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ));
  }

  void _languageSheet(BuildContext context) {
    showModalBottomSheet(context: context, builder: (ctx) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('◎ Language', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ListTile(leading: const Icon(Icons.check, color: AppColors.purple), title: const Text('English'), onTap: () => Navigator.pop(ctx)),
        ListTile(title: const Text('اردو (Urdu)'), subtitle: const Text('Available at launch'), onTap: () => Navigator.pop(ctx)),
      ]),
    ));
  }
}
