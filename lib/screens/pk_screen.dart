import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';

/// PK Battle matched to 09-pk-battle.webp: AD header, PK BATTLE • LIVE gold ribbon,
/// countdown timer, side-by-side gold-framed fighters with golden VS badge, split score bar,
/// supporters avatar strip, Trophy/Streak/Pool stats, and Gift/Mic/Rankings action cards.
class PkScreen extends StatelessWidget {
  const PkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hosts = state.users.where((u) => u.isHost).toList();
    final a = hosts.isNotEmpty ? hosts[0] : (state.users.isNotEmpty ? state.users.first : null);
    final b = hosts.length > 4 ? hosts[4] : (state.users.length > 1 ? state.users[1] : null);

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Voice Chat • Earn • Live Battle'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                  children: [
                    const Center(
                      child: RoyalRibbon(
                        text: 'PK BATTLE  •  LIVE',
                        leadingIcon: Icons.emoji_events_rounded,
                        trailingIcon: Icons.flash_on_rounded,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Timer pill matching 09-pk-battle.webp
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGlassGradient,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.goldLight, width: 1.5),
                        ),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.timer_rounded, color: AppColors.goldBright, size: 18),
                          SizedBox(width: 6),
                          Text('04:32', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // VS Arena Card matching 09-pk-battle.webp
                    RoyalCard(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xE62246B8), Color(0xE64B167D), Color(0xE6C41B7E)],
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              if (a != null) Expanded(child: _fighter(a.name, a, '62,450', AppColors.skyBlue)),
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.goldGradient,
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.6), blurRadius: 14)],
                                ),
                                alignment: Alignment.center,
                                child: const Text('VS', style: TextStyle(color: AppColors.textOnGold, fontSize: 22, fontWeight: FontWeight.w900)),
                              ),
                              if (b != null) Expanded(child: _fighter(b.name, b, '38,120', AppColors.pink)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Split glowing score bar
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.goldLight, width: 1.5),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Row(children: [
                                Expanded(
                                  flex: 62,
                                  child: Container(
                                    decoration: const BoxDecoration(gradient: AppColors.blueGradient),
                                    padding: const EdgeInsets.symmetric(vertical: 7),
                                    child: const Center(child: Text('62,450', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13))),
                                  ),
                                ),
                                Expanded(
                                  flex: 38,
                                  child: Container(
                                    decoration: const BoxDecoration(gradient: AppColors.pinkGradient),
                                    padding: const EdgeInsets.symmetric(vertical: 7),
                                    child: const Center(child: Text('38,120', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13))),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Supporters strip matching 09-pk-battle.webp
                    RoyalCard(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        children: [
                          Text('Supporters  •  ${state.users.length * 14} online', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 12.5)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 58,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: state.users.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (_, i) => Column(children: [
                                UserAvatar(user: state.users[i], size: 38, showFrame: true),
                                const SizedBox(height: 2),
                                Text(state.users[i].name.split(' ').first, style: const TextStyle(color: Colors.white70, fontSize: 9.5)),
                              ]),
                            ),
                          ),
                          const Divider(height: 16),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _PkStat(icon: Icons.emoji_events_rounded, label: 'Trophy +500'),
                              _PkStat(icon: Icons.local_fire_department_rounded, label: 'Streak • 12'),
                              _PkStat(icon: Icons.monetization_on_rounded, label: 'Pool: 21,300'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 3 Bottom Action Cards matching 09-pk-battle.webp: Gift / Mic On / Rankings
                    Row(children: [
                      Expanded(child: _pkAction(context, Icons.card_giftcard_rounded, 'Gift', AppColors.cardMagentaGradient, () => showToast(context, 'Enter a live voice room to send PK gifts'))),
                      const SizedBox(width: 8),
                      Expanded(child: _pkAction(context, Icons.mic_rounded, 'Mic On', AppColors.cardBlueGradient, () => showToast(context, 'Voice PK mic is active inside live rooms'))),
                      const SizedBox(width: 8),
                      Expanded(child: _pkAction(context, Icons.leaderboard_rounded, 'Rankings', AppColors.cardGlassGradient, () => showToast(context, 'Top PK hosts are ranked on the live leaderboard'))),
                    ]),
                    const SizedBox(height: 16),
                    const RoyalSectionHeader(title: 'How PK Works', icon: Icons.info_outline_rounded),
                    const SizedBox(height: 8),
                    const RoyalCard(
                      margin: EdgeInsets.only(bottom: 8),
                      child: Row(children: [
                        GlossyIcon(icon: Icons.sports_kabaddi_rounded, size: 38, gradient: AppColors.pinkGradient),
                        SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Two hosts compete live', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          Text('Each host battles from their own room for a fixed time', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ])),
                      ]),
                    ),
                    const RoyalCard(
                      margin: EdgeInsets.only(bottom: 8),
                      child: Row(children: [
                        GlossyIcon(icon: Icons.card_giftcard_rounded, size: 38, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                        SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Gifts = Score', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          Text('Every gift sent during the battle adds to that host\'s score', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ])),
                      ]),
                    ),
                    const RoyalSectionHeader(title: 'Top Supporters', icon: Icons.workspace_premium_rounded),
                    const SizedBox(height: 8),
                    ...state.users.take(3).map((u) => RoyalCard(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(children: [
                            UserAvatar(user: u, size: 42, showFrame: true),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(u.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                              Text('${formatCount(u.points)} points contributed', style: const TextStyle(color: AppColors.goldLight, fontSize: 12)),
                            ])),
                            LevelChip(level: u.level),
                          ]),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fighter(String name, dynamic u, String score, Color accent) => Column(children: [
        UserAvatar(user: u, size: 70, showFrame: true),
        const SizedBox(height: 6),
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12), border: Border.all(color: accent)),
          child: Text(score, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 12.5)),
        ),
      ]);

  Widget _pkAction(BuildContext context, IconData icon, String label, Gradient gradient, VoidCallback onTap) {
    return RoyalCard(
      gradient: gradient,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      onTap: onTap,
      child: Column(children: [
        Icon(icon, color: AppColors.goldBright, size: 24),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
      ]),
    );
  }
}

class _PkStat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _PkStat({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: AppColors.goldBright, size: 15),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
    ]);
  }
}
