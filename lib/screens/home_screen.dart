import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'rooms_screen.dart';
import 'room_grid_screen.dart';
import '../data/demo_data.dart';
import 'voice_room_screen.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';
import 'recharge_center_screen.dart';
import 'pk_screen.dart';

/// Home / My Home matched to 05-home.webp: AD top bar with Coins & Diamond pills,
/// Hero AD Apni Duniya & Coin Seller / Recharge Bonus banner, Top Users crowned strip,
/// 4 colored category pills (Hot / New / Country / Game), and Live Voice Rooms grid.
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
    final rooms = List.of(state.allRooms)..sort((a, b) => b.online.compareTo(a.online));

    return RoyalBackground(
      child: SafeArea(
        child: Column(
          children: [
            // Top bar matching 05-home.webp: AD Logo + Coins pill + Diamond pill + Bell + Avatar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
              child: Row(
                children: [
                  const AdCrownLogo(size: 38),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RoyalCurrencyPill(
                      icon: Icons.monetization_on_rounded,
                      iconColor: AppColors.goldBright,
                      text: formatCount(state.coins),
                      gradient: AppColors.cardMagentaGradient,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen())),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RoyalCurrencyPill(
                      icon: Icons.diamond_rounded,
                      iconColor: AppColors.skyBlue,
                      text: '${formatCount(state.diamonds)} Pts',
                      gradient: AppColors.cardBlueGradient,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => _languageSheet(context),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGlassGradient,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.gold.withOpacity(0.75)),
                      ),
                      child: const Text('EN', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Badge(
                      isLabelVisible: state.unreadNotifications > 0,
                      backgroundColor: AppColors.pink,
                      label: Text('${state.unreadNotifications}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                      child: const Icon(Icons.notifications_rounded, color: AppColors.goldLight, size: 22),
                    ),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                  ),
                  UserAvatar(user: me, size: 34, showFrame: true),
                ],
              ),
            ),
            // Search trigger bar
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGlassGradient,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.gold.withOpacity(0.8), width: 1.3),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AppColors.goldLight, size: 19),
                      SizedBox(width: 8),
                      Text('Search rooms, hosts, or users...', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                children: [
                  // Hero AD Apni Duniya + Coin Seller + Recharge Bonus Banner (matching 05-home.webp)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF1E8E), Color(0xFF7B1FE0), Color(0xFF2456E6)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.goldLight, width: 2),
                      boxShadow: [BoxShadow(color: AppColors.pink.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 5))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const AdCrownLogo(size: 56),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                ShaderMask(
                                  shaderCallback: (b) => const LinearGradient(colors: [Colors.white, Color(0xFFFFEE9C)]).createShader(b),
                                  child: const Text('Apni Duniya', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                                ),
                                const Text('Connect • Chat • Enjoy', style: TextStyle(color: AppColors.goldLight, fontSize: 12, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Row(children: [
                                  const Icon(Icons.verified, color: AppColors.goldBright, size: 14),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Coin Seller: ${seller.name} (03007715069)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ]),
                              ]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.deepPurple.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.gold, width: 1.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.card_giftcard_rounded, color: AppColors.goldBright, size: 22),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Recharge Bonus', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 13)),
                                  Text('Sell & Buy Coins Instantly • 24/7 Support', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
                                ]),
                              ),
                              GoldButton(
                                label: 'Claim Now',
                                compact: true,
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen())),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Top Users horizontal strip matching 05-home.webp
                  RoyalSectionHeader(
                    title: 'Top Users',
                    icon: Icons.workspace_premium_rounded,
                    actionLabel: 'See All',
                    onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 98,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.users.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final u = state.users[i];
                        return SizedBox(
                          width: 68,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                alignment: Alignment.topCenter,
                                clipBehavior: Clip.none,
                                children: [
                                  UserAvatar(user: u, size: 52, showFrame: true),
                                  if (i < 3)
                                    const Positioned(
                                      top: -8,
                                      child: Icon(Icons.workspace_premium, color: AppColors.goldBright, size: 18),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              Text(formatCount(u.points), style: const TextStyle(color: AppColors.goldLight, fontSize: 10, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  // 4 Colored Category Pills matching 05-home.webp: Hot / New / Country / Game
                  Row(
                    children: [
                      _categoryPill(context, Icons.local_fire_department_rounded, 'Hot', AppColors.pinkGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Hot Rooms', rooms: hotRooms)))),
                      const SizedBox(width: 8),
                      _categoryPill(context, Icons.auto_awesome_rounded, 'New', AppColors.purpleGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'New Rooms', rooms: newRooms)))),
                      const SizedBox(width: 8),
                      _categoryPill(context, Icons.public_rounded, 'Country', AppColors.blueGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomGridScreen(title: 'Country Rooms', rooms: null, countryMode: true)))),
                      const SizedBox(width: 8),
                      _categoryPill(context, Icons.sports_esports_rounded, 'Game', AppColors.cardGlassGradient, () => showToast(context, 'Games module — game names to be confirmed by client')),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Live Voice Rooms Grid matching 05-home.webp
                  RoyalSectionHeader(
                    title: 'Live Voice Rooms',
                    icon: Icons.mic_rounded,
                    actionLabel: 'See All',
                    onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomsScreen())),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.92,
                    ),
                    itemCount: rooms.take(6).length,
                    itemBuilder: (_, i) => _roomGridCard(context, rooms[i]),
                  ),
                  const SizedBox(height: 14),
                  // Event Banners (PK Battle / Weekly Star / Lucky Star / Today's Message)
                  Row(
                    children: [
                      Expanded(child: _bannerCard(context, Icons.flash_on_rounded, 'PK Battle', 'Compete live', AppColors.cardMagentaGradient, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PkScreen())))),
                      const SizedBox(width: 10),
                      Expanded(child: _bannerCard(context, Icons.wb_sunny_rounded, "Today's Message", 'Spread smiles', AppColors.cardBlueGradient, () => _dailyMessage(context))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryPill(BuildContext context, IconData icon, String label, Gradient gradient, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.goldLight, width: 1.3),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.goldLight, size: 15),
              const SizedBox(width: 3),
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roomGridCard(BuildContext context, Room room) {
    return RoyalCard(
      padding: const EdgeInsets.all(10),
      gradient: AppColors.cardGlassGradient,
      onTap: () async {
        await context.read<AppState>().enterRoom(room);
        if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const LiveBadge(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(8)),
                child: Text(room.category, style: const TextStyle(color: AppColors.goldLight, fontSize: 9.5, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const Spacer(),
          Center(child: UserAvatar(user: room.owner, size: 60, showFrame: true)),
          const Spacer(),
          Text(
            room.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.headphones_rounded, color: AppColors.goldBright, size: 13),
              const SizedBox(width: 4),
              Text('${room.online} listeners', style: const TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bannerCard(BuildContext context, IconData icon, String title, String sub, Gradient gradient, VoidCallback onTap) {
    return RoyalCard(
      gradient: gradient,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          GlossyIcon(icon: icon, size: 38, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.goldLight, fontSize: 11)),
            ]),
          ),
        ],
      ),
    );
  }

  void _dailyMessage(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Today's Message"),
        content: const Text('Welcome to Apni Duniya!\n\nShare love, friendship and happiness.\nMake new friends and enjoy every moment.\nStay connected and spread smiles!'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close', style: TextStyle(color: AppColors.goldLight)))],
      ),
    );
  }

  void _languageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Language', style: TextStyle(color: AppColors.goldLight, fontSize: 17, fontWeight: FontWeight.w800)),
          ListTile(leading: const Icon(Icons.check, color: AppColors.goldBright), title: const Text('English', style: TextStyle(color: Colors.white)), onTap: () => Navigator.pop(ctx)),
          ListTile(title: const Text('اردو (Urdu)', style: TextStyle(color: Colors.white)), subtitle: const Text('Available at launch', style: TextStyle(color: AppColors.textMuted)), onTap: () => Navigator.pop(ctx)),
        ]),
      ),
    );
  }
}
