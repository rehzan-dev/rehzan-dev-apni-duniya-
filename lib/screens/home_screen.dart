import 'package:material_ui/material_ui.dart';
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
import 'gift_boxes_screen.dart';
import 'messages_screen.dart';
import 'agency_screen.dart';
import 'settings_screen.dart';
import 'me_screen.dart';
import 'mall_screen.dart';
import 'honor_screen.dart';
import 'levels_screen.dart';
import 'exchange_screen.dart';
import 'wallet_screen.dart';
import 'music_screen.dart';
import 'events_screen.dart';
import 'manager_screen.dart';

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
    final seller = state.users.where((x)=>x.isCoinSeller).firstOrNull;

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
                      Flexible(child: Text(me.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 16), overflow: TextOverflow.ellipsis)),
                      if (me.verified) const Icon(Icons.verified, color: AppColors.goldDark, size: 16),
                    ]),
                    Row(children: [
                      LevelChip(level: me.level),
                      const SizedBox(width: 6),
                      const Icon(Icons.star, color: AppColors.goldDark, size: 14),
                      Text(' ${me.points}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    ]),
                  ]),
                ),
                InkWell(
                  onTap: () => _languageSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
                    child: const Row(children: [Icon(Icons.language, color: AppColors.deepPurple, size: 15), SizedBox(width: 4), Text('EN', style: TextStyle(color: AppColors.textDark, fontSize: 12, fontWeight: FontWeight.w600))]),
                  ),
                ),
                IconButton(
                  icon: Badge(isLabelVisible: state.unreadNotifications > 0, label: Text('${state.unreadNotifications}'), child: const Icon(Icons.notifications_outlined, color: AppColors.deepPurple)),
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
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            // Logo banner: the FULL logo artwork, never
                            // cropped — BoxFit.contain on a soft pastel
                            // background at a fixed height.
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                height: 190,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.lightPink.withValues(alpha: 0.5),
                                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
                                ),
                                alignment: Alignment.center,
                                child: Image.asset('assets/generated/apni_duniya_logo.webp', height: 190, fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Welcome banner
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Welcome to Apni Duniya!', style: TextStyle(color: AppColors.textDark, fontSize: 18, fontWeight: FontWeight.w800)),
                                SizedBox(height: 4),
                                Text('A beautiful world of friendship and happiness', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                              ]),
                            ),
                            const SizedBox(height: 12),
                            // 3x3 glossy menu grid (demo Home).
                            _menuGrid(context, state),
                            const SizedBox(height: 12),
                            // Coin seller card
                            if(seller!=null) Card(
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
                                          child: const Text('COIN SELLER', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.goldText)),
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
                          ]),
                        ),
                      ),
                      // Category tabs (demo §1: Hot / New / Country open
                      // their own room pages; Game awaits the client's
                      // list). Pinned to the top of the scroll area once
                      // reached, so the row is never left half-clipped
                      // under the search area while scrolling.
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _PinnedHeaderDelegate(
                          height: 78,
                          child: Container(
                            color: AppColors.bgSoft,
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                            child: Row(children: [
                              _categoryButton(context, Icons.local_fire_department, 'Hot', AppColors.pink, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Hot Rooms', rooms: hotRooms)))),
                              _categoryButton(context, Icons.star, 'New', AppColors.goldDark, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'New Rooms', rooms: newRooms)))),
                              _categoryButton(context, Icons.public, 'Country', AppColors.royalBlue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Country Rooms', rooms: null, countryMode: true)))),
                              _categoryButton(context, Icons.sports_esports, 'Game', AppColors.purple, () => showToast(context, 'Games module — game names to be confirmed by client')),
                            ]),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            // Top users
                            const Text('Top Users', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 8),
                            // All top users in one non-scrollable row so
                            // every avatar is fully visible at once — a
                            // horizontal scroll always left the last one
                            // half-cut at the right edge.
                            SizedBox(
                              height: 100,
                              child: Row(
                                children: [
                                  for (int i = 0; i < state.users.length; i++)
                                    Expanded(
                                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                                        UserAvatar(user: state.users[i], size: 46, showFrame: i < 3),
                                        const SizedBox(height: 5),
                                        Text(state.users[i].name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 1),
                                        Text('${formatCount(state.users[i].points)} points', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted)),
                                      ]),
                                    ),
                                ],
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
                              Expanded(child: _bannerCard(context, Icons.star, 'Weekly Star', 'Top of the week', AppColors.purple, () => showToast(context, 'Weekly Star ranking — see Events tab'))),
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
                            // Bottom spacer so the last content clears the
                            // sticky bottom navigation bar.
                            const SizedBox(height: 84),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3x3 glossy menu grid (demo Home): My Room, PK Match, Gift Center,
  /// Messages, Recharge, Profile, Agency, Settings, More.
  Widget _menuGrid(BuildContext context, AppState state) {
    final me = state.currentUser!;
    Future<void> enterMyRoom() async {
      final mine = state.allRooms.where((r) => r.owner.id == me.id).firstOrNull; if(mine==null){showToast(context,'Create your room first.');return;}
      await state.enterRoom(mine);
      if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
    }

    final tiles = <(String, IconData, Gradient, VoidCallback)>[
      ('My Room', Icons.mic, AppColors.pinkGradient, enterMyRoom),
      ('PK Match', Icons.emoji_events, AppColors.goldGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PkScreen()))),
      ('Gift Center', Icons.card_giftcard, AppColors.blueGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftBoxesScreen()))),
      ('Messages', Icons.chat_bubble, AppColors.pinkGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen()))),
      ('Recharge', Icons.monetization_on, AppColors.goldGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen()))),
      ('Profile', Icons.person, AppColors.blueGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Scaffold(body: MeScreen())))),
      ('Agency', Icons.groups, AppColors.pinkGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen()))),
      ('Settings', Icons.settings, AppColors.goldGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
      ('More', Icons.apps, AppColors.blueGradient, () => _moreSheet(context)),
      // PK Manager entry — only visible to users with PK Manager access.
      if (state.isPkManager)
        ('Manager', Icons.admin_panel_settings, AppColors.goldGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerScreen()))),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.15),
      itemCount: tiles.length,
      itemBuilder: (_, i) {
        final t = tiles[i];
        return InkWell(
          onTap: t.$4,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.65)),
              boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.10), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              GlossyIcon(icon: t.$2, size: 42, gradient: t.$3, color: t.$3 == AppColors.goldGradient ? AppColors.goldText : Colors.white),
              const SizedBox(height: 6),
              Text(t.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.textDark)),
            ]),
          ),
        );
      },
    );
  }

  void _moreSheet(BuildContext context) {
    final items = <(String, IconData, Widget)>[
      ('Events', Icons.celebration, const EventsScreen()),
      ('Mall', Icons.storefront, const MallScreen()),
      ('Honor', Icons.emoji_events, const HonorScreen()),
      ('Levels', Icons.bar_chart, const LevelsScreen()),
      ('Exchange', Icons.swap_horiz, const ExchangeScreen()),
      ('Wallet', Icons.account_balance_wallet, const WalletScreen()),
      ('My Music', Icons.music_note, const MusicScreen()),
    ];
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('More', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...items.map((it) => ListTile(
              leading: Icon(it.$2, color: AppColors.purple),
              title: Text(it.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
              onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => it.$3)); },
            )),
      ]),
    )));
  }

  Widget _liveRoomCard(BuildContext context, Room room) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.65))),
      child: Row(children: [
        UserAvatar(user: room.owner, size: 46, showFrame: true),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))),
            const SizedBox(width: 6),
            const Text('Voice Room Live', style: TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
          const SizedBox(height: 3),
          Text(room.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
          Text('${room.online} listening • ${room.category}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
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
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withValues(alpha: 0.35))),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 5),
        Flexible(child: Text(label, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 12.5), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _bannerCard(BuildContext context, IconData icon, String title, String sub, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withValues(alpha: 0.35))),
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

/// Fixed-height delegate for a pinned sliver header (Home tab row).
class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;
  const _PinnedHeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) => oldDelegate.height != height;
}
