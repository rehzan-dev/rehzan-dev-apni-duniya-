import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../data/seed.dart';
import 'wallet_screen.dart';

/// Relationship / CP — Couple Partner (demo §6.8): partner cards,
/// Search ID, Send CP Gift, Invite CP Partner, Expand CP Slots (60,000).
class CpScreen extends StatefulWidget {
  const CpScreen({super.key});
  @override
  State<CpScreen> createState() => _CpScreenState();
}

class _CpScreenState extends State<CpScreen> {
  AppUser? _partner;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    // v1.7.0: an accepted CP request sets state.cpPartner; fall back
    // to the demo partner only when no CP is set yet.
    _partner ??= state.cpPartner ?? (state.users.length > 1 ? state.users[1] : null);
    final partner = state.cpPartner ?? _partner;
    return GradientScaffold(
      title: 'Couple Partner',
      actions: [
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(16)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 20, fallback: Icons.monetization_on),
              const SizedBox(width: 4),
              Text(fmtMoney(state.coins), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.deepPurple)),
              const Icon(Icons.add, size: 15, color: AppColors.deepPurple),
            ]),
          ),
        ),
      ],
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // v1.9.0 (client) — CP frame with DP on BOTH sides, beautiful
        // ornate border/frame, animated beautiful heart in the middle.
        Container(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFF0F6), Color(0xFFFFE3EE), Color(0xFFFFF6D8)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.gold, width: 2.5),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Stack(children: [
            const Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaProfileCp, size: 120, fallbackIcon: null)),
            Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
                // My DP in ornate frame
                Expanded(child: Column(children: [
                  UserAvatar(user: me, size: 72, showFrame: true,
                      frameAsset: 'assets/generated/frame_hearts.webp'),
                  const SizedBox(height: 6),
                  Text(me.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                  Text('ID: ${me.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ])),
                const SizedBox(width: 6),
                const _PulsingHeart(),
                const SizedBox(width: 6),
                // Partner DP in ornate frame (both sides — client fix)
                if (partner != null)
                  Expanded(child: Column(children: [
                    UserAvatar(user: partner, size: 72, showFrame: true,
                        frameAsset: 'assets/generated/frame_roses.webp'),
                    const SizedBox(height: 6),
                    Text(partner.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                    Text('ID: ${partner.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ]))
                else
                  const Expanded(child: Column(children: [
                    Stack(alignment: Alignment.center, children: [
                      AssetIcon(asset: 'assets/generated/frame_roses.webp', size: 92, fallback: Icons.favorite_border),
                      Icon(Icons.add, color: AppColors.pink, size: 30),
                    ]),
                    SizedBox(height: 6),
                    Text('Invite CP', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                    Text('No partner yet', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ])),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.gold, width: 1.6)),
                child: Text('CP Lv.${state.cpLevel} · ${state.cpPartner == null ? 'Find your Couple Partner' : '365 Days Together'}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        // Partner cards
        Row(children: [
          Expanded(child: _partnerCard(me, true)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: _PulsingHeart(size: 34),
          ),
          Expanded(child: partner == null ? _emptyCard() : _partnerCard(partner, false)),
        ]),
        const SizedBox(height: 14),
        // Search
        Row(children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(hintText: 'Search by User ID', prefixIcon: Icon(Icons.search), filled: true, fillColor: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          GoldButton(label: 'Search', compact: true, onPressed: () {
            final q = _searchCtrl.text.trim();
            final found = state.users.where((u) => u.id == q).firstOrNull;
            if (found == null) {
              showToast(context, 'No user found with ID $q');
            } else {
              setState(() => _partner = found);
              showToast(context, '${found.name} selected as your CP partner');
            }
          }),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(16)),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.favorite, color: Colors.white, size: 18),
            SizedBox(width: 7),
            Flexible(child: Text('Increase Your CP Count Together', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
            SizedBox(width: 7),
            Icon(Icons.favorite, color: Colors.white, size: 18),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _actionButton(Icons.card_giftcard, 'Send CP Gift', () => _sendGiftSheet(context, state, partner))),
          const SizedBox(width: 10),
          Expanded(child: _actionButton(Icons.group_add, 'Invite CP Partner', () => _inviteDialog(context))),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: _actionButton(Icons.diamond, 'Expand CP Slots', () => _expandDialog(context, state)),
        ),
        const SizedBox(height: 14),
        const Center(child: Text('Apni Duniya · Connect • Chat • Enjoy', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
      ]),
    );
  }

  Widget _partnerCard(AppUser u, bool mine) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.pink.withValues(alpha: 0.3))),
      child: Column(children: [
        UserAvatar(user: u, size: 58, showFrame: true),
        const SizedBox(height: 7),
        Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(11)),
          child: Text('CP Lv.${context.watch<AppState>().cpLevel}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 5),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.favorite, color: AppColors.pink, size: 14),
          SizedBox(width: 4),
          Text('365 Days', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }

  Widget _emptyCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.purple.withValues(alpha: 0.2))),
      child: const Column(children: [
        CircleAvatar(radius: 29, backgroundColor: Color(0xFFF3E5F5), child: Icon(Icons.person_add, color: AppColors.purple)),
        SizedBox(height: 7),
        Text('No Partner', style: TextStyle(fontWeight: FontWeight.w800)),
        SizedBox(height: 4),
        Text('Search an ID below', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.pink.withValues(alpha: 0.35))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: AppColors.pink, size: 19),
          const SizedBox(width: 7),
          Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }

  void _sendGiftSheet(BuildContext context, AppState state, AppUser? partner) {
    showModalBottomSheet(context: context, builder: (ctx) => Padding(
      padding: const EdgeInsets.all(18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.card_giftcard, color: AppColors.pink),
          SizedBox(width: 8),
          Text('Send CP Gift', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 4),
        const Text('Select a gift to send to your partner.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 12),
        ...Seed.gifts.map((g) => ListTile(
              leading: ClipRRect(borderRadius:BorderRadius.circular(9),child:Image.asset(g.imageAsset!,width:40,height:40)),
              title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${fmtMoney(g.coinPrice)} coins'),
              trailing: GoldButton(label: 'Send', compact: true, onPressed: () {
                Navigator.pop(ctx);
                if (partner == null) {
                  showToast(context, 'Select a CP partner first');
                  return;
                }
                final err = state.sendGift(gift: g, receiver: partner);
                showToast(context, err ?? 'CP gift sent to ${partner.name}');
              }),
            )),
      ]),
    ));
  }

  void _inviteDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Invite CP Partner'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text("Enter your partner's Apni Duniya ID."),
        const SizedBox(height: 10),
        TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Partner ID', border: OutlineInputBorder())),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          Navigator.pop(ctx);
          showToast(context, ctrl.text.trim().isEmpty ? 'Please enter a User ID first.' : 'CP invitation sent to User ID ${ctrl.text.trim()}');
        }, child: const Text('Send Invite')),
      ],
    ));
  }

  void _expandDialog(BuildContext context, AppState state) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm purchase?'),
      content: const Column(mainAxisSize: MainAxisSize.min, children: [
        Text('You need to purchase a "CP Expansion Card" to increase your CP count.'),
        SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.favorite, color: AppColors.pink),
          SizedBox(width: 8),
          Icon(Icons.monetization_on, color: AppColors.goldDark),
          SizedBox(width: 4),
          Text('60,000', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        ]),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          Navigator.pop(ctx);
          final err = state.spendCoins(60000, 'CP Expansion Card');
          showToast(context, err ?? 'CP Expansion Card purchased — your CP slots increased');
        }, child: const Text('Confirm')),
      ],
    ));
  }
}


/// Beautiful animated heart (v1.9.0) — premium heart-gem art with a
/// gentle heartbeat pulse, replacing the plain heart icon.
class _PulsingHeart extends StatefulWidget {
  final double size;
  const _PulsingHeart({this.size = 58});
  @override
  State<_PulsingHeart> createState() => _PulsingHeartState();
}

class _PulsingHeartState extends State<_PulsingHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..repeat(reverse: true);
  late final Animation<double> _scale =
      Tween<double>(begin: 0.92, end: 1.12).animate(
          CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: AssetIcon(
          asset: 'assets/generated/icon_charm.webp',
          size: widget.size,
          fallback: Icons.favorite),
    );
  }
}
