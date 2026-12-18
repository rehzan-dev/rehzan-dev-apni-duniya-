import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';

/// v2.1.0 (client points 5-6): every event detail page opens with
/// THAT event's own gift artwork large on top. Lucky Star is rebuilt
/// Hoby-style (dark/golden premium page, crystal star gift, real
/// countdown to AppState.luckyStarEndsAt, Receive headdress,
/// Ranking/Tasks/Rewards golden tabs with real task counters).
/// No invented people are presented as real: ranking slots other
/// than the signed-in user are honest empty slots on a clearly
/// labelled sample board until live users join.
class EventDetailScreen extends StatelessWidget {
  final EventDef event;
  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    if (event.key == 'lucky_star') return const _LuckyStarPage();
    return _GenericEventPage(event: event);
  }
}

/// That event's OWN gift artwork (client point 5).
String eventGiftAsset(String key) => switch (key) {
      'ramadan' => 'assets/generated/event_gift_ramadan.webp',
      'new_year' => 'assets/generated/event_gift_newyear.webp',
      'eid' => 'assets/generated/event_gift_eid.webp',
      'christmas' => 'assets/generated/event_gift_christmas.webp',
      'diwali' => 'assets/generated/event_gift_diwali.webp',
      'world_festivals' => 'assets/generated/event_gift_world.webp',
      'lucky_star' => 'assets/generated/lucky_star_big.webp',
      'customized_gift_battle' => 'assets/generated/reward_custom_gift.webp',
      'royal_glory' => 'assets/generated/gift_crown.webp',
      'weekly_star' || 'global_star' || 'room_star' =>
        'assets/generated/icon_star_laurel.webp',
      'weekly_cp' => 'assets/generated/gift_cp_ring.webp',
      'recharge_activity' => 'assets/generated/coin_pile.webp',
      'pk_battle' || 'game_winner' => 'assets/generated/icon_trophy.webp',
      'premium_id' => 'assets/generated/reward_vipcard.webp',
      'room_party' || 'room_activities' =>
        'assets/generated/cover_party_framed.webp',
      _ => 'assets/generated/icon_gift_gold.webp',
    };

const _darkBg = [Color(0xFF241304), Color(0xFF3D2407), Color(0xFF170C02)];
const _goldText = Color(0xFFFFD98A);
const _creamText = Color(0xFFFFF3D6);

BoxDecoration _goldBorderBox({double radius = 16, Color? color, Gradient? gradient}) {
  return BoxDecoration(
    color: color,
    gradient: gradient,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.goldBorder, width: 1.8),
    boxShadow: [
      BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3)),
    ],
  );
}

/// Own-position bar (Hoby style) with the REAL signed-in user's
/// name, ID and coin balance from state. "20+" = not ranked yet.
Widget _ownBar(BuildContext context, AppState state) {
  final me = state.currentUser;
  return Container(
    margin: const EdgeInsets.fromLTRB(14, 8, 14, 12),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: _goldBorderBox(
      radius: 18,
      gradient: const LinearGradient(colors: [Color(0xFFFFF6DE), Color(0xFFFFE3A3), Color(0xFFEAF6FF)]),
    ),
    child: Row(children: [
      const Text('20+', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF6B4A12))),
      const SizedBox(width: 12),
      if (me != null) UserAvatar(user: me, size: 46, showFrame: true),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(me?.name ?? '—',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: Colors.black)),
          Text('ID: ${me?.id ?? '—'}', style: const TextStyle(color: Color(0xFF7A6A4A), fontSize: 12.5, fontWeight: FontWeight.w600)),
        ]),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(14)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 20, fallback: Icons.monetization_on),
          const SizedBox(width: 5),
          Text(fmtMoney(state.coins), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.black)),
        ]),
      ),
    ]),
  );
}

Widget _sampleBoardNote() {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.goldBorder.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.7)),
    ),
    child: const Text(
      'Sample board — live ranking starts when users join this event. Empty slots are shown as —.',
      textAlign: TextAlign.center,
      style: TextStyle(color: _goldText, fontSize: 11.5, fontWeight: FontWeight.w700),
    ),
  );
}

// ---------------------------------------------------------------------------
// Lucky Star (Hoby-style rebuild, client point 6)
// ---------------------------------------------------------------------------

class _LuckyStarPage extends StatefulWidget {
  const _LuckyStarPage();
  @override
  State<_LuckyStarPage> createState() => _LuckyStarPageState();
}

class _LuckyStarPageState extends State<_LuckyStarPage> {
  Timer? _timer;
  int _tab = 0; // 0 Ranking, 1 Tasks, 2 Rewards

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final left = state.luckyStarEndsAt.difference(DateTime.now());
    final safeLeft = left.isNegative ? Duration.zero : left;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: _darkBg, begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: Column(children: [
            // Header: back, title, coin balance
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Row(children: [
                _circleButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                const Expanded(
                  child: Text('LUCKY STAR',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _goldText, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: _goldBorderBox(radius: 16, color: const Color(0xFF2E1B06)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 18, fallback: Icons.monetization_on),
                    const SizedBox(width: 5),
                    Text(fmtMoney(state.coins), style: const TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 13)),
                  ]),
                ),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 10), children: [
                // Big crystal Lucky Star gift (same gift as in the room)
                Stack(alignment: Alignment.center, children: [
                  Container(
                    width: 300, height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        AppColors.goldBorder.withValues(alpha: 0.38),
                        AppColors.goldBorder.withValues(alpha: 0.0),
                      ]),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset('assets/generated/lucky_star_big.webp',
                        width: 268, height: 268, fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.star, size: 180, color: AppColors.goldBorder)),
                  ),
                  Positioned(
                    right: 0, top: 118,
                    child: InkWell(
                      onTap: () => _rulesDialog(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: const BoxDecoration(
                          gradient: AppColors.goldPillGradient,
                          borderRadius: BorderRadius.horizontal(left: Radius.circular(16)),
                        ),
                        child: const Text('Rules', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13)),
                      ),
                    ),
                  ),
                ]),
                const Text('Send the Lucky Star gift in any room to climb the ranking.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _creamText, fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                // Real countdown to state.luckyStarEndsAt
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _timeBox(safeLeft.inDays, 'Days'),
                  _timeBox(safeLeft.inHours % 24, 'Hour'),
                  _timeBox(safeLeft.inMinutes % 60, 'Minutes'),
                  _timeBox(safeLeft.inSeconds % 60, 'Seconds'),
                ]),
                const SizedBox(height: 16),
                _headdressCard(context, state),
                const SizedBox(height: 16),
                // Ranking / Tasks / Rewards golden tabs
                Row(children: [
                  _goldTab('Ranking', 0),
                  const SizedBox(width: 10),
                  _goldTab('Tasks', 1),
                  const SizedBox(width: 10),
                  _goldTab('Rewards', 2),
                ]),
                const SizedBox(height: 14),
                if (_tab == 0) _rankingTab(),
                if (_tab == 1) _tasksTab(context, state),
                if (_tab == 2) _rewardsTab(),
              ]),
            ),
            _ownBar(context, state),
          ]),
        ),
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF2E1B06),
          border: Border.all(color: AppColors.goldBorder, width: 1.8),
        ),
        child: Icon(icon, color: _goldText, size: 19),
      ),
    );
  }

  Widget _timeBox(int v, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Column(children: [
        Container(
          width: 58, height: 58,
          alignment: Alignment.center,
          decoration: _goldBorderBox(
            radius: 14,
            gradient: const LinearGradient(colors: [Color(0xFFFFE9BE), Color(0xFFE8B45A)]),
          ),
          child: Text(v.toString().padLeft(2, '0'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF5A3A08))),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: _creamText, fontSize: 11.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _headdressCard(BuildContext context, AppState state) {
    final received = state.headdressReceived;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset('assets/generated/lucky_headdress.webp',
              width: 76, height: 76, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.workspace_premium, size: 60, color: AppColors.goldBorder)),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Wearing this headdress will make you a lucky person',
                style: TextStyle(color: _creamText, fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.35)),
            SizedBox(height: 4),
            Text('7 Days', style: TextStyle(color: _goldText, fontSize: 16, fontWeight: FontWeight.w900)),
          ]),
        ),
        const SizedBox(width: 10),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: received
              ? null
              : () {
                  state.receiveHeaddress();
                  showToast(context, 'Lucky Star Headdress received — 7 days, added to My Pocket');
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(
              gradient: received ? null : AppColors.goldPillGradient,
              color: received ? const Color(0xFF4A3410) : null,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldDeep, width: 1.4),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (received) ...[
                const Icon(Icons.check, size: 16, color: _goldText),
                const SizedBox(width: 4),
              ],
              Text(received ? 'Received' : 'Receive',
                  style: TextStyle(color: received ? _goldText : Colors.black, fontWeight: FontWeight.w900, fontSize: 14)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _goldTab(String label, int index) {
    final selected = _tab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: _goldBorderBox(
            radius: 16,
            gradient: selected ? AppColors.goldPillGradient : null,
            color: selected ? null : const Color(0xFF2E1B06),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (selected) ...[
              const Icon(Icons.star, size: 15, color: Color(0xFF5A3A08)),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: TextStyle(
                    color: selected ? Colors.black : _creamText,
                    fontWeight: FontWeight.w900, fontSize: 15)),
          ]),
        ),
      ),
    );
  }

  // ---- Ranking: Top1 center big winged frame, Top2/3 sides, 4-20 list.
  // Other slots are honest empty sample slots (no invented people).
  Widget _rankingTab() {
    return Column(children: [
      _sampleBoardNote(),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
        decoration: _goldBorderBox(
          radius: 20,
          gradient: const LinearGradient(
            colors: [Color(0xFF5A3A10), Color(0xFF8A5E1C), Color(0xFF3D2407)],
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
          ),
        ),
        child: Column(children: [
          _topSlot(1, big: true),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _topSlot(2)),
            const SizedBox(width: 12),
            Expanded(child: _topSlot(3)),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      for (var rank = 4; rank <= 20; rank++) _rankRow(rank),
    ]);
  }

  Widget _topSlot(int rank, {bool big = false}) {
    final avatarSize = big ? 104.0 : 80.0;
    final bannerColors = switch (rank) {
      1 => const [Color(0xFFFFF3D6), Color(0xFFF2C66D)],
      2 => const [Color(0xFFF4F7FF), Color(0xFFC9D6F2)],
      _ => const [Color(0xFFFFF0F3), Color(0xFFF2C4CE)],
    };
    return Column(children: [
      SizedBox(
        width: avatarSize * 1.55, height: avatarSize * 1.18,
        child: Stack(alignment: Alignment.center, children: [
          Container(
            width: avatarSize, height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2E1B06),
              border: Border.all(color: AppColors.goldBorder, width: 2.5),
            ),
            child: Icon(Icons.person, size: avatarSize * 0.52, color: _goldText.withValues(alpha: 0.65)),
          ),
          IgnorePointer(
            child: Image.asset('assets/generated/frame_wings.webp',
                width: avatarSize * 1.55, height: avatarSize * 1.18, fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox()),
          ),
        ]),
      ),
      Transform.translate(
        offset: const Offset(0, -10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF7A4A12), Color(0xFF5A3408)]),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.goldBorder, width: 1.4),
          ),
          child: Text('TOP $rank', style: const TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.6)),
        ),
      ),
      Container(
        width: big ? 190 : double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: bannerColors, begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(28)),
          border: Border.all(color: AppColors.goldBorder, width: 1.6),
        ),
        child: Column(children: [
          Text('—', style: TextStyle(fontWeight: FontWeight.w900, fontSize: big ? 17 : 15, color: Colors.black)),
          const Text('ID: —', style: TextStyle(color: Color(0xFF7A6A4A), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('—', style: TextStyle(fontWeight: FontWeight.w900, fontSize: big ? 16 : 14, color: Colors.black)),
            const SizedBox(width: 5),
            const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 18, fallback: Icons.monetization_on),
          ]),
        ]),
      ),
    ]);
  }

  Widget _rankRow(int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: _goldBorderBox(radius: 16, color: const Color(0xFF2E1B06)),
      child: Row(children: [
        SizedBox(
          width: 34,
          child: Text(rank.toString().padLeft(2, '0'),
              style: const TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 15)),
        ),
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF4A3410),
            border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.8), width: 1.5),
          ),
          child: Icon(Icons.person, size: 22, color: _goldText.withValues(alpha: 0.65)),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('—', style: TextStyle(color: _creamText, fontWeight: FontWeight.w800, fontSize: 14.5)),
            Text('ID: —', style: TextStyle(color: Color(0xFFC9B083), fontSize: 11.5, fontWeight: FontWeight.w600)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: const Color(0xFF4A3410), borderRadius: BorderRadius.circular(12)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('—', style: TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 13)),
            SizedBox(width: 5),
            AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 17, fallback: Icons.monetization_on),
          ]),
        ),
      ]),
    );
  }

  // ---- Tasks: real counters from state, claim only when complete.
  Widget _tasksTab(BuildContext context, AppState state) {
    return Column(children: [
      _taskCard(
        context, state,
        taskId: 'reward10',
        title: 'Get 1000 times the reward',
        giftAsset: 'assets/generated/reward_custom_gift.webp',
        progress: state.rewardBoxWins, target: 10,
        grants: 'Lucky Star Room Card',
      ),
      _taskCard(
        context, state,
        taskId: 'lucky500',
        title: 'Send LuckyStar',
        giftAsset: 'assets/generated/lucky_star_big.webp',
        progress: state.luckyStarGiftsSent, target: 500,
        grants: 'Lucky Star Entry',
      ),
      _taskCard(
        context, state,
        taskId: 'mic1000',
        title: 'Send Golden Microphone',
        giftAsset: 'assets/generated/gift_microphone.webp',
        progress: state.goldenMicGiftsSent, target: 1000,
        grants: 'Golden Microphone Frame',
      ),
      const Text('Progress counts your real gifts and reward wins in the app.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFC9B083), fontSize: 11.5, fontWeight: FontWeight.w600)),
    ]);
  }

  Widget _taskCard(
    BuildContext context, AppState state, {
    required String taskId,
    required String title,
    required String giftAsset,
    required int progress,
    required int target,
    required String grants,
  }) {
    final claimed = state.claimedEventTasks.contains(taskId);
    final complete = progress >= target;
    final shown = progress > target ? target : progress;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(giftAsset, width: 56, height: 56, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.star, size: 44, color: AppColors.goldBorder)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 15.5)),
              const SizedBox(height: 3),
              Text('$shown/$target', style: const TextStyle(color: _goldText, fontWeight: FontWeight.w800, fontSize: 13)),
            ]),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: (!complete || claimed)
                ? null
                : () {
                    final ok = state.claimEventTask(taskId);
                    showToast(context, ok
                        ? '$grants (7 days) added to My Pocket'
                        : 'Task is not complete yet');
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: (complete && !claimed) ? AppColors.goldPillGradient : null,
                color: (complete && !claimed) ? null : const Color(0xFF4A3410),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldDeep, width: 1.4),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (claimed) ...[
                  const Icon(Icons.check, size: 15, color: _goldText),
                  const SizedBox(width: 4),
                ],
                Text(claimed ? 'Claimed' : 'Claim',
                    style: TextStyle(
                        color: (complete && !claimed) ? Colors.black : _goldText,
                        fontWeight: FontWeight.w900, fontSize: 13.5)),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: target == 0 ? 0 : shown / target,
            minHeight: 9,
            backgroundColor: const Color(0xFF4A3410),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.goldBorder),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          _rewardItem('assets/generated/reward_entry.webp', 'Entry'),
          _rewardItem('assets/generated/reward_frame.webp', 'Frame'),
          _rewardItem('assets/generated/reward_roomcard.webp', 'Room Card'),
          _rewardItem('assets/generated/reward_vipcard.webp', 'VIP'),
        ]),
        const SizedBox(height: 8),
        Text('Claim grants: $grants · 7 Days',
            style: const TextStyle(color: Color(0xFFC9B083), fontSize: 11.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _rewardItem(String asset, String label) {
    return Expanded(
      child: Column(children: [
        Container(
          width: 58, height: 58,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFF3D2407),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.75), width: 1.4),
          ),
          child: Image.asset(asset, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.card_giftcard, color: AppColors.goldBorder)),
        ),
        const SizedBox(height: 5),
        Text(label, textAlign: TextAlign.center,
            style: const TextStyle(color: _creamText, fontSize: 11, fontWeight: FontWeight.w800)),
        const Text('7 Days', style: TextStyle(color: _goldText, fontSize: 10.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  // ---- Rewards: TOP1 / TOP2 / TOP3 only.
  Widget _rewardsTab() {
    return Column(children: [
      for (final rank in [1, 2, 3])
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const AssetIcon(asset: 'assets/generated/icon_trophy.webp', size: 30, fallback: Icons.emoji_events),
              const SizedBox(width: 9),
              Text('TOP $rank', style: const TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 0.6)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              _rewardItem('assets/generated/reward_entry.webp', 'Entry'),
              _rewardItem('assets/generated/reward_frame.webp', 'Frame'),
              _rewardItem('assets/generated/reward_vipcard.webp', 'VIP Card'),
              _rewardItem('assets/generated/reward_custom_gift.webp', 'Customized Gift'),
            ]),
          ]),
        ),
      const Text('Rewards are granted at the end of the event to the Top 1, Top 2 and Top 3 users. Each item lasts 7 Days.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFC9B083), fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.4)),
    ]);
  }

  void _rulesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2E1B06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.goldBorder, width: 1.8),
        ),
        title: const Text('Lucky Star Rules', style: TextStyle(color: _goldText, fontWeight: FontWeight.w900)),
        content: const Text(
          'Send the Lucky Star gift (100 coins) and the Golden Microphone gift (1000 coins) in any room to climb the ranking.\n\n'
          'Tasks: get the reward 10 times, send Lucky Star 500 times, and send Golden Microphone 1000 times. Each completed task can be claimed once for a 7-day item in My Pocket.\n\n'
          'Receive the Lucky Star headdress for 7 days from this page.\n\n'
          'At the end of the event, the Top 1, Top 2 and Top 3 users receive the entry, frame, VIP card and customized gift for 7 days.\n\n'
          'The ranking board is a sample board until live users join this event.',
          style: TextStyle(color: _creamText, fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: _goldText, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Generic event page (all other events): own gift large on top,
// honest sample ranking, tasks and Top 1-3 rewards with artwork.
// ---------------------------------------------------------------------------

class _GenericEventPage extends StatefulWidget {
  final EventDef event;
  const _GenericEventPage({required this.event});
  @override
  State<_GenericEventPage> createState() => _GenericEventPageState();
}

class _GenericEventPageState extends State<_GenericEventPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final e = widget.event;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: _darkBg, begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Row(children: [
                InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2E1B06),
                      border: Border.all(color: AppColors.goldBorder, width: 1.8),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, color: _goldText, size: 19),
                  ),
                ),
                Expanded(
                  child: Text(e.title,
                      textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _goldText, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: _goldBorderBox(radius: 16, color: const Color(0xFF2E1B06)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 18, fallback: Icons.monetization_on),
                    const SizedBox(width: 5),
                    Text(fmtMoney(state.coins), style: const TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 13)),
                  ]),
                ),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), children: [
                // That event's OWN gift artwork, large on top (point 5).
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  decoration: _goldBorderBox(radius: 22, color: const Color(0xFF2E1B06)),
                  child: Column(children: [
                    Text(e.tag.toUpperCase(),
                        style: const TextStyle(color: _goldText, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2)),
                    const SizedBox(height: 6),
                    Text(e.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _creamText, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                    const SizedBox(height: 4),
                    Text(e.subtitle, textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFC9B083), fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(eventGiftAsset(e.key),
                          width: 230, height: 230, fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(e.icon, size: 150, color: AppColors.goldBorder)),
                    ),
                    const SizedBox(height: 12),
                    Text(e.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _creamText, fontSize: 12.5, height: 1.4)),
                  ]),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  for (var i = 0; i < e.tabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => setState(() => _tab = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: _goldBorderBox(
                            radius: 15,
                            gradient: _tab == i ? AppColors.goldPillGradient : null,
                            color: _tab == i ? null : const Color(0xFF2E1B06),
                          ),
                          child: Text(e.tabs[i],
                              textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: _tab == i ? Colors.black : _creamText,
                                  fontWeight: FontWeight.w900, fontSize: 13.5)),
                        ),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 14),
                _tabPanel(context, state, e),
              ]),
            ),
            _ownBar(context, state),
          ]),
        ),
      ),
    );
  }

  Widget _tabPanel(BuildContext context, AppState state, EventDef e) {
    final tab = e.tabs[_tab];
    if (tab == 'Tasks' || tab == 'Battle Tasks') return _tasksPanel(e);
    if (tab == 'Rewards') return _rewardsPanel();
    if (tab == 'My Recharge') return _myRechargePanel();
    if (tab == 'Calendar') return _calendarPanel(context);
    return _rankingPanel(e);
  }

  Widget _rankingPanel(EventDef e) {
    return Column(children: [
      _sampleBoardNote(),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const AssetIcon(asset: 'assets/generated/icon_trophy.webp', size: 28, fallback: Icons.emoji_events),
            const SizedBox(width: 8),
            Expanded(child: Text(e.rankingHeading,
                style: const TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 15))),
          ]),
          const SizedBox(height: 14),
          for (var rank = 1; rank <= 10; rank++)
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF3D2407),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.55)),
              ),
              child: Row(children: [
                SizedBox(width: 32, child: Text(rank.toString().padLeft(2, '0'),
                    style: const TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 14.5))),
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF4A3410),
                    border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.8), width: 1.5),
                  ),
                  child: Icon(Icons.person, size: 21, color: _goldText.withValues(alpha: 0.65)),
                ),
                const SizedBox(width: 11),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('—', style: TextStyle(color: _creamText, fontWeight: FontWeight.w800, fontSize: 14)),
                  Text('ID: —', style: TextStyle(color: Color(0xFFC9B083), fontSize: 11, fontWeight: FontWeight.w600)),
                ])),
                const Text('—', style: TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(width: 5),
                const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 17, fallback: Icons.monetization_on),
              ]),
            ),
        ]),
      ),
    ]);
  }

  Widget _tasksPanel(EventDef e) {
    final tasks = eventTasks(e);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          AssetIcon(asset: 'assets/generated/icon_task.webp', size: 28, fallback: Icons.checklist),
          SizedBox(width: 8),
          Text('Tasks', style: TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        const SizedBox(height: 12),
        ...tasks.map((t) => Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFF3D2407),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.55)),
              ),
              child: Row(children: [
                const Icon(Icons.star, color: AppColors.goldBorder, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(t, style: const TextStyle(color: _creamText, fontWeight: FontWeight.w700, fontSize: 13.5))),
              ]),
            )),
        const Text('Complete tasks by taking part in rooms during this event.',
            style: TextStyle(color: Color(0xFFC9B083), fontSize: 11.5, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _rewardsPanel() {
    Widget item(String asset, String label) => Expanded(
          child: Column(children: [
            Container(
              width: 58, height: 58,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF3D2407),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.75), width: 1.4),
              ),
              child: Image.asset(asset, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.card_giftcard, color: AppColors.goldBorder)),
            ),
            const SizedBox(height: 5),
            Text(label, textAlign: TextAlign.center,
                style: const TextStyle(color: _creamText, fontSize: 11, fontWeight: FontWeight.w800)),
            const Text('7 Days', style: TextStyle(color: _goldText, fontSize: 10.5, fontWeight: FontWeight.w700)),
          ]),
        );
    return Column(children: [
      for (final rank in [1, 2, 3])
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const AssetIcon(asset: 'assets/generated/icon_trophy.webp', size: 30, fallback: Icons.emoji_events),
              const SizedBox(width: 9),
              Text('TOP $rank', style: const TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 17)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              item('assets/generated/reward_entry.webp', 'Entry'),
              item('assets/generated/reward_frame.webp', 'Frame'),
              item('assets/generated/reward_vipcard.webp', 'VIP Card'),
              item('assets/generated/reward_custom_gift.webp', 'Customized Gift'),
            ]),
          ]),
        ),
      const Text('Rewards are granted at the end of the event to the Top 1, Top 2 and Top 3 users. Each item lasts 7 Days.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFC9B083), fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.4)),
    ]);
  }

  Widget _myRechargePanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 28, fallback: Icons.monetization_on),
          SizedBox(width: 8),
          Text('My Monthly Recharge', style: TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        SizedBox(height: 14),
        Center(child: Text('Rs 0', style: TextStyle(color: _goldText, fontWeight: FontWeight.w900, fontSize: 26))),
        Center(child: Text('Your monthly recharge total', style: TextStyle(color: Color(0xFFC9B083), fontSize: 12))),
        SizedBox(height: 10),
        Text('Monthly recharge ranking — Not ranked yet',
            style: TextStyle(color: Color(0xFFC9B083), fontSize: 12.5, fontWeight: FontWeight.w600)),
        SizedBox(height: 6),
        Text('Recharge activity rewards and eligible milestones will appear here.',
            style: TextStyle(color: Color(0xFFC9B083), fontSize: 12)),
      ]),
    );
  }

  Widget _calendarPanel(BuildContext context) {
    const ramadan = EventDef('ramadan', 'Festival Event', 'RAMADAN MUBARAK', 'Blessed month of Ramadan', Icons.nightlight_round, 'gold', ['Activities', 'Tasks', 'Rewards'], 'A Ramadan celebration space with its own golden lantern gift, activities and rewards for the community.', 'Worldwide Top Ranking');
    const newYear = EventDef('new_year', 'Festival Event', 'HAPPY NEW YEAR', 'Celebrate the new year together', Icons.celebration, 'gold', ['Activities', 'Tasks', 'Rewards'], 'A New Year celebration space with its own golden fireworks gift, activities and rewards for the community.', 'Worldwide Top Ranking');
    final fests = <(String, EventDef)>[
      ('Ramadan Mubarak', ramadan),
      ('Eid Celebration', eventCatalog.firstWhere((x) => x.key == 'eid')),
      ('Christmas', eventCatalog.firstWhere((x) => x.key == 'christmas')),
      ('Diwali', eventCatalog.firstWhere((x) => x.key == 'diwali')),
      ('Happy New Year', newYear),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _goldBorderBox(radius: 18, color: const Color(0xFF2E1B06)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          AssetIcon(asset: 'assets/generated/icon_calendar_gold.webp', size: 28, fallback: Icons.public),
          SizedBox(width: 8),
          Text('Festival Calendar', style: TextStyle(color: _creamText, fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        const SizedBox(height: 8),
        const Text('Choose a festival to view its community activities and its own gift.',
            style: TextStyle(color: Color(0xFFC9B083), fontSize: 12.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ...fests.map((f) => InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: f.$2))),
              child: Container(
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3D2407),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.55)),
                ),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(eventGiftAsset(f.$2.key), width: 48, height: 48, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.celebration, color: AppColors.goldBorder)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(f.$1, style: const TextStyle(color: _creamText, fontWeight: FontWeight.w800, fontSize: 14))),
                  const AssetIcon(asset: 'assets/generated/icon_chevron_gold.webp', size: 30, fallback: Icons.chevron_right),
                ]),
              ),
            )),
      ]),
    );
  }
}
