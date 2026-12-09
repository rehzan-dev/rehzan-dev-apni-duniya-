import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/seed.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// PK flow (Hoby-style, v1.6.0) — Room PK + User PK: create → pick a
/// target → pick a gift stake → battle with timer → win screen.
/// Demo logic: the opponent is simulated (no real opponent yet).
class PkFlowScreen extends StatefulWidget {
  const PkFlowScreen({super.key});
  @override
  State<PkFlowScreen> createState() => _PkFlowScreenState();
}

class _PkFlowScreenState extends State<PkFlowScreen> {
  int _step = 0; // 0 create, 1 battle, 2 win
  String _kind = 'room'; // room = Room PK, user = User PK
  String? _targetId;
  String _stakeGiftId = 'crown';
  String _winner = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'PK Battle',
      body: _step == 0 ? _createStep(context, state) : _step == 1 ? _PkBattleView(onEnd: (winner) => setState(() { _winner = winner; _step = 2; })) : _winStep(context),
    );
  }

  Widget _createStep(BuildContext context, AppState state) {
    final hosts = state.users.where((u) => u.isHost).toList();
    final rooms = state.allRooms;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Start a PK', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
      const SizedBox(height: 4),
      const Text('Two hosts compete on gift score for 5 minutes. Gifts sent during the battle count as score.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
      const SizedBox(height: 14),
      const Text('PK Type', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: _kindCard('room', 'Room PK', 'Battle another room', Icons.meeting_room)),
        const SizedBox(width: 10),
        Expanded(child: _kindCard('user', 'User PK', 'Battle another host', Icons.person)),
      ]),
      const SizedBox(height: 16),
      Text(_kind == 'room' ? 'Choose a room to battle' : 'Choose a host to battle', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      if (_kind == 'room')
        ...rooms.map((r) => _targetTile(r.name, 'ID: ${r.id} · ${r.online} online', r.owner, r.id))
      else
        ...hosts.map((u) => _targetTile(u.name, 'Lv.${u.level} · ${formatCount(u.points)} points', u, u.id)),
      const SizedBox(height: 16),
      const Text('PK Gift (stake)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 4),
      const Text('The winner takes the staked gift.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: Seed.gifts.where((g) => g.coinPrice >= 388).map((g) {
        final selected = _stakeGiftId == g.id;
        return InkWell(
          onTap: () => setState(() => _stakeGiftId = g.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.pinkGradient : null,
              color: selected ? null : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.6)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(giftIcon(g), size: 16, color: selected ? Colors.white : AppColors.goldDark),
              const SizedBox(width: 5),
              Text('${g.name} · ${fmtMoney(g.coinPrice)}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: selected ? Colors.white : AppColors.textDark)),
            ]),
          ),
        );
      }).toList()),
      const SizedBox(height: 18),
      SizedBox(
        width: double.infinity,
        child: GoldButton(
          label: 'Start PK Battle',
          onPressed: _targetId == null ? null : () {
            final stake = Seed.gifts.firstWhere((g) => g.id == _stakeGiftId);
            final opponent = _kind == 'room'
                ? state.allRooms.firstWhere((r) => r.id == _targetId, orElse: () => state.allRooms.first).name
                : state.users.firstWhere((u) => u.id == _targetId, orElse: () => state.users.first).name;
            state.startPk(kind: _kind, opponentName: opponent, stakeGift: stake.name);
            setState(() => _step = 1);
          },
        ),
      ),
      const SizedBox(height: 8),
      const Center(child: Text('Demo: the opponent is simulated — no real opponent yet.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
    ]);
  }

  Widget _kindCard(String kind, String title, String sub, IconData icon) {
    final selected = _kind == kind;
    return InkWell(
      onTap: () => setState(() { _kind = kind; _targetId = null; }),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.purpleGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.gold : AppColors.gold.withValues(alpha: 0.5), width: selected ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AppColors.purple, size: 24),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
          Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        ]),
      ),
    );
  }

  Widget _targetTile(String name, String sub, dynamic user, String id) {
    final selected = _targetId == id;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? AppColors.purple.withValues(alpha: 0.08) : null,
      child: ListTile(
        leading: UserAvatar(user: user, size: 42),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(sub),
        trailing: Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? AppColors.purple : AppColors.textMuted),
        onTap: () => setState(() => _targetId = id),
      ),
    );
  }

  Widget _winStep(BuildContext context) {
    final state = context.read<AppState>();
    final me = state.currentUser!;
    final iWon = _winner == me.name;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 600),
            builder: (_, scale, __) => Transform.scale(
              scale: scale,
              child: GlossyIcon(icon: iWon ? Icons.emoji_events : Icons.sentiment_dissatisfied, size: 100, gradient: iWon ? AppColors.goldGradient : AppColors.blueGradient, color: iWon ? AppColors.deepPurple : Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          // PK win effects: reward-end PAG (plays natively; cannon
          // Lottie on web) + big-bonus / top-1 SVGA (staged).
          if (iWon) ...[
            const PagAnim(asset: AnimCatalog.pagRewardEnd, size: 150, fallbackLottie: AnimCatalog.lottieCannonFire),
            const SvgaAnim(asset: AnimCatalog.svgaBigBonus, size: 90, fallbackIcon: null),
            const SvgaAnim(asset: AnimCatalog.svgaTop1, size: 70, fallbackIcon: null),
            const SizedBox(height: 8),
          ],
          Text(iWon ? 'You Win!' : '$_winner Wins', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24)),
          const SizedBox(height: 6),
          Text(iWon ? 'Congratulations! You take the staked gift.' : 'Better luck next time — battle again!', style: const TextStyle(color: AppColors.textMuted), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          GoldButton(label: 'New PK Battle', onPressed: () => setState(() { _step = 0; _targetId = null; })),
          const SizedBox(height: 10),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Rooms')),
        ]),
      ),
    );
  }
}

/// Live PK battle view: 5-minute timer, live scores, gift-to-score.
class _PkBattleView extends StatefulWidget {
  final void Function(String winner) onEnd;
  const _PkBattleView({required this.onEnd});
  @override
  State<_PkBattleView> createState() => _PkBattleViewState();
}

class _PkBattleViewState extends State<_PkBattleView> {
  Timer? _timer;
  Timer? _oppTimer;
  int _secondsLeft = 300;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft -= 1);
      if (_secondsLeft <= 0) _finish();
    });
    _oppTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) context.read<AppState>().pkOpponentTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _oppTimer?.cancel();
    super.dispose();
  }

  void _finish() {
    _timer?.cancel();
    _oppTimer?.cancel();
    widget.onEnd(context.read<AppState>().endPk());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pk = state.activePk;
    if (pk == null) return const Center(child: Text('No active PK'));
    final me = state.currentUser!;
    final total = (pk.myScore + pk.oppScore).clamp(1, 1 << 30);
    final myShare = (pk.myScore / total * 100).round();
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
        child: Column(children: [
          Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.flash_on, color: AppColors.goldDark, size: 18), const SizedBox(width: 6), Text('${pk.kind == 'room' ? 'ROOM' : 'USER'} PK LIVE', style: const TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
          const SizedBox(height: 6),
          Text('$mins:$secs remaining', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _fighter(me.name, pk.myScore, true),
            const Text('VS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            _fighter(pk.opponentName, pk.oppScore, false),
          ]),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(children: [
              Expanded(flex: myShare, child: Container(color: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 6), child: Center(child: Text(fmtMoney(pk.myScore), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))))),
              Expanded(flex: 100 - myShare, child: Container(color: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 6), child: Center(child: Text(fmtMoney(pk.oppScore), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))))),
            ]),
          ),
          const SizedBox(height: 10),
          Text('Stake: ${pk.stakeGift} · Gifts sent during PK count as score', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 16),
      const Text('Send a gift to score', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: Seed.gifts.take(6).map((g) => InkWell(
            onTap: () {
              final err = state.sendGift(gift: g, receiver: me, quantity: 1);
              if (err != null) {
                showToast(context, err);
              } else {
                state.pkAddMyScore(g.coinPrice);
                showToast(context, '${g.name} sent — +${g.coinPrice} score!');
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(giftIcon(g), size: 16, color: AppColors.goldDark),
                const SizedBox(width: 5),
                Text('${g.name} · ${fmtMoney(g.coinPrice)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              ]),
            ),
          )).toList()),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: GoldButton(label: 'End PK Now', onPressed: _finish),
      ),
    ]);
  }

  Widget _fighter(String name, int score, bool isMe) => Column(children: [
        CircleAvatar(radius: 30, backgroundColor: isMe ? AppColors.purple : Colors.redAccent, child: Text(name.isEmpty ? '?' : name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22))),
        const SizedBox(height: 6),
        SizedBox(width: 110, child: Text(name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
        Text(fmtMoney(score), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
      ]);
}
