import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'voice_room_screen.dart';
import 'chat_screen.dart';

/// Search matched to 23-search.webp: AD header, glowing search bar,
/// Top Users ranked podium rows (Rank 1/2/3 gold-silver-bronze badges + points pills),
/// and Hot Rooms magenta/blue gold-bordered cards.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final users = _q.isEmpty
        ? state.users
        : state.users.where((u) => u.name.toLowerCase().contains(_q.toLowerCase()) || u.id == _q).toList();
    final rooms = _q.isEmpty
        ? state.allRooms
        : state.allRooms.where((r) => r.name.toLowerCase().contains(_q.toLowerCase()) || r.id.contains(_q)).toList();

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Voice-Chat • Earn • Connect'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  autofocus: false,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    hintText: 'Search users or rooms...',
                    prefixIcon: Icon(Icons.search_rounded),
                    suffixIcon: Icon(Icons.diamond_rounded, color: AppColors.skyBlue),
                  ),
                  onChanged: (v) => setState(() => _q = v.trim()),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  children: [
                    const RoyalSectionHeader(title: 'Top Users', icon: Icons.workspace_premium_rounded),
                    const SizedBox(height: 10),
                    if (users.isEmpty)
                      const RoyalCard(child: Text('No users found', style: TextStyle(color: AppColors.textMuted)))
                    else
                      ...users.asMap().entries.map((entry) {
                        final rank = entry.key + 1;
                        final u = entry.value;
                        final medalColor = rank == 1
                            ? AppColors.goldBright
                            : rank == 2
                                ? const Color(0xFFD6E4F0)
                                : rank == 3
                                    ? const Color(0xFFFFB27D)
                                    : AppColors.gold;
                        return RoyalCard(
                          margin: const EdgeInsets.only(bottom: 9),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u))),
                          child: Row(children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: medalColor.withOpacity(0.22),
                                border: Border.all(color: medalColor, width: 1.8),
                              ),
                              alignment: Alignment.center,
                              child: Text('$rank', style: TextStyle(color: medalColor, fontWeight: FontWeight.w900, fontSize: 14)),
                            ),
                            const SizedBox(width: 10),
                            UserAvatar(user: u, size: 44, showFrame: rank <= 3),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
                                Text('${u.countryName} • Level ${u.level} • ID: ${u.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                              ]),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
                              child: Text('+${formatCount(u.points)}', style: const TextStyle(color: AppColors.textOnGold, fontWeight: FontWeight.w900, fontSize: 11.5)),
                            ),
                          ]),
                        );
                      }),
                    const SizedBox(height: 14),
                    const RoyalSectionHeader(title: 'Hot Rooms', icon: Icons.local_fire_department_rounded),
                    const SizedBox(height: 10),
                    if (rooms.isEmpty)
                      const RoyalCard(child: Text('No rooms found', style: TextStyle(color: AppColors.textMuted)))
                    else
                      ...rooms.asMap().entries.map((entry) {
                        final r = entry.value;
                        return RoyalCard(
                          margin: const EdgeInsets.only(bottom: 10),
                          gradient: entry.key.isEven ? AppColors.cardMagentaGradient : AppColors.cardBlueGradient,
                          onTap: () async {
                            await state.enterRoom(r);
                            if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
                          },
                          child: Row(children: [
                            UserAvatar(user: r.owner, size: 48, showFrame: true),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14.5)),
                                const SizedBox(height: 3),
                                Text('${r.online} Listening • Now Live • ID: ${r.id}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5)),
                              ]),
                            ),
                            const LiveBadge(),
                          ]),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
