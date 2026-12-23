import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/hoby_data.dart';
import 'common.dart';
import '../screens/chat_screen.dart';

/// Image from assets/generated/ — graphics are created in parallel by
/// other agents and may not exist yet, so every use falls back to a
/// GlossyIcon and the app still builds/runs without the file.
class GeneratedImage extends StatelessWidget {
  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  const GeneratedImage({super.key, required this.asset, this.width, this.height, this.fit = BoxFit.cover, this.fallbackIcon = Icons.auto_awesome});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      frameBuilder: goldenFrameBuilder,
      errorBuilder: (_, __, ___) => GlossyIcon(icon: fallbackIcon, size: (width ?? 48) < (height ?? 48) ? (width ?? 48) : (height ?? 48)),
    );
  }
}

/// Daily Rewards popup — v1.9.0 golden "Weekly Sign-in" (client
/// 2026-12-13 + reference image): Day 1 = 100 coins, Day 2 = frame,
/// Day 3 = 200, Day 4 = frame, Day 5 = 300, Day 6 = frame,
/// Day 7 = 500 coins (reference; to confirm). Frame rewards land in
/// My Pocket and can be equipped. Shown once per launch if unclaimed.
class DailyRewardsPopup extends StatelessWidget {
  const DailyRewardsPopup({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final claimed = state.signedInToday;
    final nextDay = state.nextSignInDay;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF6D8), Color(0xFFF6D58A), Color(0xFFFFF1C4)],
              ),
              border: Border.all(color: AppColors.goldDark, width: 2.5),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Mascot + title
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Row(children: [
                    const AssetIcon(asset: 'assets/generated/weekly_mascot.webp', size: 92, fallback: Icons.emoji_events),
                    const SizedBox(width: 8),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white, width: 1.5)),
                        child: const Text('Weekly Sign-in', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                      ),
                      const SizedBox(height: 6),
                      const Text('Sign in every day — coins and beautiful frames are waiting!',
                          style: TextStyle(color: Color(0xFF7A5510), fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ])),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                  child: Column(
                    children: [
                      // Days 1-4
                      Row(children: [for (var i = 0; i < 4; i++) Expanded(child: _dayCell(state, i, claimed, nextDay))]),
                      const SizedBox(height: 8),
                      // Days 5-7 (Day 7 wider, the big reward)
                      Row(children: [
                        Expanded(child: _dayCell(state, 4, claimed, nextDay)),
                        Expanded(child: _dayCell(state, 5, claimed, nextDay)),
                        Expanded(flex: 2, child: _dayCell(state, 6, claimed, nextDay)),
                      ]),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: GoldButton(
                          label: claimed ? 'Claimed Today' : 'Sign in',
                          icon: Icons.calendar_month,
                          onPressed: claimed
                              ? null
                              : () {
                                  final reward = state.claimDailyReward();
                                  Navigator.pop(context);
                                  showToast(context, reward == null
                                      ? 'Reward verification pending. No coins added.'
                                      : reward.isFrame
                                          ? 'Daily reward claimed: ${reward.frameName} — find it in My Pocket'
                                          : 'Daily reward claimed: ${reward.coins} coins');
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -10,
            right: -6,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 18, color: AppColors.textDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayCell(AppState state, int i, bool claimed, int nextDay) {
    final day = i + 1;
    final reward = HobyData.signInRewardDays[i];
    final done = claimed ? day <= state.signInStreak : day < nextDay;
    final today = !claimed && day == nextDay;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        gradient: today
            ? AppColors.goldGradient
            : LinearGradient(colors: [Colors.white.withValues(alpha: 0.95), const Color(0xFFFFF3D6)]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: today ? AppColors.goldDark : AppColors.gold, width: today ? 2 : 1.2),
      ),
      child: Column(
        children: [
          Text('${day}Day', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5,
              color: today ? AppColors.goldText : AppColors.goldDark)),
          const SizedBox(height: 4),
          if (reward.isFrame)
            AssetIcon(asset: reward.frameAsset!, size: 40, fallback: Icons.crop_square)
          else
            const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 40, fallback: Icons.monetization_on),
          const SizedBox(height: 3),
          Text(reward.isFrame ? 'Frame' : '${reward.coins}',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                  color: today ? AppColors.goldText : AppColors.textDark)),
          if (done)
            const Icon(Icons.check_circle, size: 15, color: AppColors.success),
        ],
      ),
    );
  }
}

/// Event popup (v1.7.0): own art + own event title, Learn More goes to
/// the Event tab. Shown once per launch after the Daily Rewards popup.
class EventPopup extends StatelessWidget {
  final VoidCallback onLearnMore;
  const EventPopup({super.key, required this.onLearnMore});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  child: GeneratedImage(asset: 'assets/generated/event_popup.webp', width: double.infinity, height: 180, fallbackIcon: Icons.card_giftcard),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                  child: Column(
                    children: [
                      const Text('Treasure Chest Week', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.goldDark), textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      const Text('Open treasure chests in your room and win coin rewards all week.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5), textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: GoldButton(
                          label: 'Learn More',
                          onPressed: () {
                            Navigator.pop(context);
                            onLearnMore();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -10,
            right: -6,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 18, color: AppColors.textDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tags shown on a user profile card, derived from existing flags
/// (client meeting 2026-12-10 §7): Host / Agency / PK Manager /
/// Official. No emojis — text chips only.
List<String> profileTags(AppState state, AppUser user) {
  final tags = <String>[];
  if (user.isHost) tags.add('Host');
  if (user.isAgencyOwner) tags.add('Agency');
  if (state.isPkManager && state.currentUser?.id == user.id) tags.add('PK Manager');
  if (user.verified) tags.add('Official');
  return tags;
}

/// Profile card popup (v1.7.0): tapping any user (seat, member list,
/// chat name) opens this — avatar, name, ID, tag chips, bio rows
/// (From / Room / Agency / Level / Received / Sent), Send / Message /
/// Follow buttons, and CP status when set.
void showUserProfileCard(BuildContext context, AppUser user, {VoidCallback? onSendGift}) {
  final state = context.read<AppState>();
  final tags = profileTags(state, user);
  final roomName = state.activeRoom?.name ?? '—';
  final agency = user.agencyName;
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                UserAvatar(user: user, size: 64, showFrame: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17), overflow: TextOverflow.ellipsis),
                      Text('ID: ${user.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 5,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
                            child: Text(user.countryCode, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.goldText)),
                          ),
                          ...tags.map((t) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.purple.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                                child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.purple)),
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _bioRow('From', user.countryName),
            _bioRow('Room', roomName),
            _bioRow('Agency', agency),
            _bioRow('Level', 'Lv.${user.level} · Wealth Lv.${state.currentUser?.id == user.id ? state.wealthLevel : user.wealthLevel} · Charm Lv.${state.currentUser?.id == user.id ? state.charmLevel : user.charmLevel}'),
            _bioRow('Received / Sent', '${formatCount(user.points)} / —'),
            if (state.cpPartner?.id == user.id)
              _bioRow('CP', '${user.name} · Level ${state.cpLevel}'),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: GoldButton(label: 'Send', icon: Icons.card_giftcard, compact: true, onPressed: () {
                  Navigator.pop(ctx);
                  onSendGift?.call();
                })),
                const SizedBox(width: 8),
                Expanded(child: GoldButton(label: 'Message', icon: Icons.chat, compact: true, onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: user)));
                })),
                const SizedBox(width: 8),
                Expanded(child: GoldButton(label: 'Follow', icon: Icons.person_add, compact: true, onPressed: () {
                  Navigator.pop(ctx);
                  showToast(context, 'You are now following ${user.name}');
                })),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _bioRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5))),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5), overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}
