import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../widgets/popups.dart';
import '../data/hoby_data.dart';

/// Room Rewards — weekly task (v1.7.0, client meeting 2026-12-10).
/// Tiers are 5M / 10M / 15M / 30M / 60M. ONLY Lv1 has a confirmed
/// percentage: 10% (reward 500,000 coins). Other tiers show
/// "Pending confirmation" and cannot be claimed. Progress resets
/// every Monday; claiming pays into the owner's wallet with a
/// notification. Treasure-chest boxes below use Hoby chest targets
/// (Lv1 400K / Lv2 2M / Lv5 12M; Lv3/Lv4 to be confirmed).
class RoomRewardsScreen extends StatefulWidget {
  final Room room;
  const RoomRewardsScreen({super.key, required this.room});
  @override
  State<RoomRewardsScreen> createState() => _RoomRewardsScreenState();
}

class _RoomRewardsScreenState extends State<RoomRewardsScreen> {
  int _selected = 0; // index into AppState.roomRewardTiers

  @override
  void initState() {
    super.initState();
    // Start on the tier the room is currently working towards.
    final state = context.read<AppState>();
    final spend = state.roomRewardSpendFor(widget.room.id);
    var idx = AppState.roomRewardTiers.length - 1;
    for (var i = 0; i < AppState.roomRewardTiers.length; i++) {
      if (spend < AppState.roomRewardTiers[i].targetCoins) {
        idx = i;
        break;
      }
    }
    _selected = idx;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = widget.room;
    const tiers = AppState.roomRewardTiers;
    final tier = tiers[_selected];
    final spend = state.roomRewardSpendFor(room.id);
    final progress = (spend / tier.targetCoins).clamp(0.0, 1.0);
    final reached = spend >= tier.targetCoins;
    final claimed = state.roomRewardClaimed(room.id, tier.level);
    final iAmOwner = state.currentUser?.id == room.owner.id;

    return GradientScaffold(
      title: 'Room Rewards',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(children: [
          // Room header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
              boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Row(children: [
              UserAvatar(user: room.owner, size: 46, showFrame: true),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(room.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 16), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text('ID: ${room.id}  ·  Members: ${room.online}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
                child: Text('Lv${tier.level} target', style: const TextStyle(color: AppColors.deepPurple, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          // Chest level carousel — left/right arrows browse the 5 levels.
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
              boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _arrow(Icons.chevron_left, _selected > 0 ? () => setState(() => _selected--) : null),
                const SizedBox(width: 10),
                // Lucky-reward circle PAG (plays natively; cannon Lottie
                // on web) glowing behind the chest.
                Stack(alignment: Alignment.center, children: [
                  const PagAnim(asset: AnimCatalog.pagRewardCircle, size: 150, loop: true, fallbackLottie: AnimCatalog.lottieCannonFire),
                  GlossyIcon(icon: Icons.card_giftcard, size: 104, gradient: tier.chestGradient),
                ]),
                const SizedBox(width: 5),
                _arrow(Icons.chevron_right, _selected < tiers.length - 1 ? () => setState(() => _selected++) : null),
              ]),
              const SizedBox(height: 12),
              Text('Level ${tier.level}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w900, fontSize: 20)),
              const SizedBox(height: 2),
              Text(
                tier.confirmedRewardPercent == null
                    ? 'Reward: Pending confirmation'
                    : 'Reward: ${AppState.fmtRewardPercent(tier.confirmedRewardPercent!)}% of ${fmtMoney(tier.targetCoins)} = ${fmtMoney(tier.confirmedRewardCoins!)} coins (confirmed 10%)',
                style: const TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 14),
              // Current progress for the selected level
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text('Current progress: ${fmtMoney(spend)} / ${fmtMoney(tier.targetCoins)}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 12.5))),
                    Text('${(progress * 100).toStringAsFixed(progress * 100 < 1 ? 2 : 1)}%', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, fontSize: 12)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: AppColors.lightPink,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.goldDark),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              // "For Room owner" claim button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(16)),
                child: const Text('For Room owner', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
              const SizedBox(height: 10),
              _claimButton(context, state, tier, reached: reached, claimed: claimed, iAmOwner: iAmOwner),
              if (!iAmOwner)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Only the room owner can claim this reward.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          Text(
            'Spend ${fmtMoney(tier.targetCoins)} Coins weekly to unlock Lv${tier.level} rewards',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'Progress resets every Monday — a new week starts fresh.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          // All 5 tiers with status
          ...tiers.map((t) {
            final tReached = spend >= t.targetCoins;
            final tClaimed = state.roomRewardClaimed(room.id, t.level);
            final selected = t.level == tier.level;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _selected = t.level - 1),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: selected ? AppColors.purple : AppColors.gold.withValues(alpha: 0.6), width: selected ? 2 : 1),
                  ),
                  child: Row(children: [
                    GlossyIcon(icon: Icons.card_giftcard, size: 38, gradient: t.chestGradient),
                    const SizedBox(width: 10),
                    LevelChip(level: t.level),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Target: ${fmtMoney(t.targetCoins)} coins', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(
                        t.confirmedRewardPercent == null
                            ? 'Reward: Pending confirmation'
                            : 'Reward: ${AppState.fmtRewardPercent(t.confirmedRewardPercent!)}% of ${fmtMoney(t.targetCoins)} = ${fmtMoney(t.confirmedRewardCoins!)} coins (confirmed 10%)',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                      ),
                    ])),
                    _statusChip(tClaimed: tClaimed, reached: tReached),
                  ]),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          const Text(
            'Only Lv1 (5M) has a confirmed reward: 10% = 500,000 coins. Other tiers are pending confirmation — client must confirm the percentages and the tier mapping.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 16),
          // Treasure Chest boxes (v1.7.0)
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Treasure Chest', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
          const SizedBox(height: 8),
          ...HobyData.treasureChestBoxes.map((box) => _chestBox(context, state, room, box)),
          const SizedBox(height: 16),
          const SizedBox(height: 16),
          // This week's claims for this room, newest first.
          const Align(
            alignment: Alignment.centerLeft,
            child: Text("This week's claims", style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
          const SizedBox(height: 8),
          ..._claimsSection(state, room),
        ]),
      ),
    );
  }

  Widget _chestBox(BuildContext context, AppState state, Room room, TreasureChestBox box) {
    final spend = state.roomRewardSpendFor(room.id);
    final opened = state.chestOpened(box.level);
    final target = box.targetCoins;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
        ),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: const GeneratedImage(asset: 'assets/generated/chest_art.webp', width: 52, height: 52, fallbackIcon: Icons.card_giftcard)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Chest Lv${box.level}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 2),
            Text(
              target == null
                  ? 'Target to be confirmed'
                  : 'Target: ${fmtMoney(target)} coins · Prize: ${box.prizeCoins == null ? '—' : '${fmtMoney(box.prizeCoins!)} coins'}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
            ),
            Text('Progress: ${fmtMoney(spend)} / ${target == null ? '—' : fmtMoney(target)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
          ])),
          GoldButton(
            label: opened ? 'Opened' : 'Open',
            compact: true,
            icon: Icons.card_giftcard,
            onPressed: opened
                ? null
                : () {
                    // Chest opening needs the active room for weekly spend.
                    final err = state.openTreasureChest(box.level);
                    showToast(context, err ?? 'Chest Lv${box.level} opened — reward is in My Pocket');
                  },
          ),
        ]),
      ),
    );
  }

  Widget _arrow(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
          boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Icon(icon, color: onTap == null ? AppColors.textMuted.withValues(alpha: 0.4) : AppColors.deepPurple, size: 26),
      ),
    );
  }

  Widget _statusChip({required bool tClaimed, required bool reached}) {
    if (tClaimed) {
      return _chip('Claimed', AppColors.success, Colors.white, Icons.check);
    }
    if (reached) {
      return _chip('Claim', AppColors.pink, Colors.white, Icons.card_giftcard);
    }
    return _chip('Locked', AppColors.textMuted, Colors.white, Icons.lock);
  }

  Widget _chip(String label, Color bg, Color fg, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: fg, size: 13),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  List<Widget> _claimsSection(AppState state, Room room) {
    final claims = state.roomRewardClaimsFor(room.id);
    if (claims.isEmpty) {
      return const [
        Text('No rewards claimed yet this week.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
      ];
    }
    return claims.map((c) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Row(children: [
            LevelChip(level: c.level),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${AppState.fmtRewardPercent(c.percent)}% of ${fmtMoney(AppState.roomRewardTiers.firstWhere((t) => t.level == c.level).targetCoins)} = ${fmtMoney(c.coins)} coins',
                  style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 2),
              Text(_fmtClaimTime(c.time), style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
            ])),
            const Icon(Icons.check_circle, color: AppColors.success, size: 20),
          ]),
        ),
      );
    }).toList();
  }

  String _fmtClaimTime(DateTime t) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final ampm = t.hour < 12 ? 'AM' : 'PM';
    return '${months[t.month - 1]} ${t.day} · $hour:${t.minute.toString().padLeft(2, '0')} $ampm';
  }

  Widget _claimButton(BuildContext context, AppState state, RoomRewardTier tier, {required bool reached, required bool claimed, required bool iAmOwner}) {
    if (tier.confirmedRewardPercent == null) {
      return const GoldButton(label: 'Pending confirmation', icon: Icons.hourglass_empty);
    }
    if (claimed) {
      return const GoldButton(label: 'Claimed', icon: Icons.check);
    }
    if (!reached) {
      return GoldButton(label: 'Locked — reach ${fmtMoney(tier.targetCoins)} coins', icon: Icons.lock);
    }
    if (!iAmOwner) {
      return const GoldButton(label: 'For Room owner only', icon: Icons.lock);
    }
    return GoldButton(
      label: tier.confirmedRewardCoins == null ? 'Pending confirmation' : 'Claim ${fmtMoney(tier.confirmedRewardCoins!)} Coins',
      icon: Icons.card_giftcard,
      onPressed: () {
        final err = state.claimRoomReward(widget.room, tier.level);
        if (err != null) {
          showToast(context, err);
        } else {
          // Reward-coin PAG celebration on a successful claim.
          showDialog(context: context, builder: (ctx) => Dialog(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const PagAnim(asset: AnimCatalog.pagRewardCoin, size: 160, fallbackLottie: AnimCatalog.lottieCannonFire),
                const SizedBox(height: 8),
                Text('Reward claimed — ${fmtMoney(tier.confirmedRewardCoins ?? 0)} coins!', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15), textAlign: TextAlign.center),
                Text('(confirmed ${tier.confirmedRewardPercent == null ? '—' : AppState.fmtRewardPercent(tier.confirmedRewardPercent!)}% of the ${fmtMoney(tier.targetCoins)} target) added to your wallet', style: const TextStyle(color: AppColors.textMuted, fontSize: 12), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                GoldButton(label: 'Awesome', onPressed: () => Navigator.pop(ctx)),
              ]),
            ),
          ));
        }
      },
    );
  }
}
