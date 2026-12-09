import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../data/demo_data.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import 'chat_screen.dart';
import 'wallet_screen.dart';
import 'room_settings_screen.dart';
import 'room_tools_screen.dart';
import 'gift_boxes_screen.dart';
import 'music_screen.dart';
import 'event_detail_screen.dart';
import 'room_rewards_screen.dart';
import 'pk_flow_screen.dart';
import 'red_packet_screen.dart';
import 'room_manager_screen.dart';
import 'room_members_screen.dart';
import 'room_themes_screen.dart';
import 'games_entry_screen.dart';
import 'blind_box_screen.dart';
import 'gift_records_screen.dart';

/// Voice Room — the core module (Structure Module D).
/// Seat rules enforced by AppState: take/leave seat, host lock, host/self
/// mute, kick, block (removed + cannot re-enter), room chat, gifts to a
/// selected user with animation, background (minimise) mode.
class VoiceRoomScreen extends StatefulWidget {
  const VoiceRoomScreen({super.key});
  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  final _chatCtrl = TextEditingController();
  AppUser? _giftTarget;
  Gift? _animGift;
  bool _showAnim = false;
  bool _showEnter = true; // room-enter effect on entry (Hoby sign_enter)
  bool _showLuckyBag = false;
  int _luckyBagLevel = 1;
  int _chatTab = 0; // 0 All, 1 Chat, 2 Gifts (Hoby-style chat streams)
  String _giftCategory = 'All';

  @override
  void initState() {
    super.initState();
    // Room-enter effect plays once, then hides.
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _showEnter = false);
    });
  }

  /// Gift tier SVGA for the gift-send effect (Hoby gift levels 1–3).
  String _giftTierSvga(Gift g) {
    if (g.coinPrice < 1000) return AnimCatalog.svgaGiftLevel1;
    if (g.coinPrice < 2000) return AnimCatalog.svgaGiftLevel2;
    return AnimCatalog.svgaGiftLevel3;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) {
      return const Scaffold(body: Center(child: Text('No active room')));
    }
    final me = state.currentUser!;
    final mySeat = state.seats.where((s) => s.user?.id == me.id).firstOrNull;

    final bg = roomBackgrounds[state.roomBgIndex[room.id] ?? 0].$2;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: bg, begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Stack(children: [
            // Layout (v1.6.0 fix): the room content scrolls inside an
            // Expanded area while the mic controls + message bar stay
            // pinned at the bottom — the input row and gift button are
            // always visible and reachable, never cut off.
            Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
                child: Row(children: [
                  IconButton(icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.deepPurple), tooltip: 'Minimise (room stays live)', onPressed: () {
                    state.minimiseRoom();
                    Navigator.pop(context);
                  }),
                  UserAvatar(user: room.owner, size: 38, showFrame: true),
                  const SizedBox(width: 8),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(room.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text('ID: ${room.id} · ${room.online} online · ${room.seatCount} mics', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ])),
                  IconButton(icon: const Icon(Icons.share, color: AppColors.deepPurple), onPressed: () => showToast(context, 'Room link copied')),
                  if (state.iAmHost)
                    IconButton(icon: const Icon(Icons.settings, color: AppColors.deepPurple), tooltip: 'Room Settings', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen()))),
                  IconButton(icon: const Icon(Icons.call_end, color: Colors.redAccent), tooltip: 'Leave room', onPressed: () async {
                    await state.leaveRoom();
                    if (context.mounted) Navigator.pop(context);
                  }),
                ]),
              ),
              // Announcement — lucky-gift broadcast effect (Hoby SVGA,
              // staged) behind the banner.
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                child: Stack(children: [
                  const Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaLuckyBroadcastCustomize, size: 40, fallbackIcon: null)),
                  Row(children: [
                    const Icon(Icons.campaign, color: AppColors.goldDark, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(room.announcement, style: const TextStyle(color: AppColors.textDark, fontSize: 11.5), overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
              ),
              // Room Rewards weekly task — one-tap entry + live progress chip.
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
                        child: const Icon(Icons.card_giftcard, color: AppColors.deepPurple, size: 18),
                      ),
                      const SizedBox(width: 9),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Room Rewards', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 12.5)),
                        Text('Rewards: ${fmtMoney(state.roomRewardSpendFor(room.id))} / ${formatCount(state.roomRewardCurrentTier(room.id).targetCoins)} this week', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(11)),
                        child: const Text('Rewards', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
                    ]),
                  ),
                ),
              ),
              // Seats grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 8, crossAxisSpacing: 6, childAspectRatio: 0.78),
                  itemCount: state.seats.length,
                  itemBuilder: (_, i) => _seatWidget(context, state, state.seats[i]),
                ),
              ),
              // Promo cards (demo §3.1): Weekly Event + Coins chest.
              // In normal flow, right-aligned just above the chat box —
              // never overlapping the chat box borders or the mic seats.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 14, 6),
                child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  InkWell(
                    onTap: () {
                      final def = eventCatalog.firstWhere((x) => x.key == 'weekly_star');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: def)));
                    },
                    child: Container(
                      width: 62,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
                      child: const Column(children: [
                        Icon(Icons.emoji_events, color: AppColors.deepPurple, size: 19),
                        SizedBox(height: 2),
                        Text('WEEKLY EVENT', textAlign: TextAlign.center, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: AppColors.deepPurple)),
                        Text('Join Now', style: TextStyle(fontSize: 8.5, color: AppColors.deepPurple)),
                      ]),
                    ),
                  ),
                  if (state.roomRewardEnabled[room.id] ?? true) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => showToast(context, 'Room Reward — official weekend reward only. Coins sent by Apni Duniya appear here.'),
                      child: Container(
                        width: 62,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                        child: const Column(children: [
                          Icon(Icons.card_giftcard, color: AppColors.goldDark, size: 19),
                          SizedBox(height: 2),
                          Text('COINS', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: AppColors.textDark)),
                        ]),
                      ),
                    ),
                  ],
                ]),
              ),
              // Chat streams (Hoby-style) — All / Chat / Gifts tabs
              // above the chat box; @-mentions render highlighted.
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                child: Row(children: [
                  _chatTabChip(0, 'All'),
                  const SizedBox(width: 6),
                  _chatTabChip(1, 'Chat'),
                  const SizedBox(width: 6),
                  _chatTabChip(2, 'Gifts'),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomMembersScreen())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(11), border: Border.all(color: AppColors.gold.withValues(alpha: 0.5))),
                      child: Row(children: [const Icon(Icons.group, size: 14, color: AppColors.deepPurple), Text(' ${room.online} online', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))]),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 6),
              // Chat — fixed height so the box does not dominate the
              // room with mostly empty white space; the welcome and
              // system messages already seeded on entry show here.
              SizedBox(
                height: 190,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.45))),
                  child: Builder(builder: (_) {
                    final shown = state.roomChat.where((m) {
                      if (_chatTab == 1) return !m.isSystem && !m.isGift;
                      if (_chatTab == 2) return m.isGift;
                      return true;
                    }).toList();
                    if (shown.isEmpty) {
                      return const Center(child: Text('No messages in this stream yet', style: TextStyle(color: AppColors.textMuted, fontSize: 12)));
                    }
                    return ListView.builder(
                      reverse: false,
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      itemCount: shown.length,
                      itemBuilder: (_, i) {
                        final m = shown[i];
                        if (m.isSystem && !m.isGift) {
                          return Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(m.text, style: const TextStyle(color: AppColors.goldDark, fontSize: 12)));
                        }
                        if (m.isGift) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(children: [
                              const Icon(Icons.card_giftcard, size: 14, color: AppColors.goldDark),
                              const SizedBox(width: 5),
                              Expanded(child: _mentionText('${m.sender.name} ${m.text}', isGift: true)),
                            ]),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${m.sender.name}: ', style: const TextStyle(color: AppColors.purple, fontWeight: FontWeight.w700, fontSize: 12.5)),
                            Expanded(child: _mentionText(m.text)),
                          ]),
                        );
                      },
                    );
                  }),
                ),
              ),
                  ]),
                ),
              ),
              // Mic controls (demo Room page): Invite / Mute / Lock /
              // Unmute / Lock All / Unlock All, above the message bar.
              _micControls(context, state, mySeat),
              // Bottom bar — message input pinned at the very bottom.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
                child: Row(children: [
                  if (mySeat != null)
                    IconButton(
                      icon: Icon(mySeat.muted ? Icons.mic_off : Icons.mic, color: mySeat.muted ? Colors.redAccent : AppColors.goldDark),
                      onPressed: () => state.toggleSeatMute(mySeat.index),
                    )
                  else
                    IconButton(icon: const Icon(Icons.mic_none, color: AppColors.textMuted), onPressed: () => showToast(context, 'Tap an empty seat to take the mic')),
                  IconButton(icon: const Icon(Icons.alternate_email, color: AppColors.purple), tooltip: 'Mention someone', onPressed: () => _mentionPicker(context, state)),
                  Expanded(
                    child: TextField(
                      controller: _chatCtrl,
                      style: const TextStyle(color: AppColors.textDark),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(color: AppColors.textMuted),
                        filled: true, fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.6))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      ),
                      onSubmitted: (_) => _sendChat(state),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send, color: AppColors.pink), onPressed: () => _sendChat(state)),
                  IconButton(icon: const Icon(Icons.music_note, color: AppColors.deepPurple), tooltip: 'My Music', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicScreen()))),
                  IconButton(icon: const Icon(Icons.apps, color: AppColors.deepPurple), tooltip: 'Room Tools', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomToolsScreen()))),
                  InkWell(
                    onTap: () => _giftPanel(context, state),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: const BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
                      // Hoby room gift icon (SVGA, staged).
                      child: const SvgaAnim(asset: AnimCatalog.svgaRoomGiftIcon, size: 22, fallbackIcon: Icons.card_giftcard, fallbackColor: AppColors.deepPurple),
                    ),
                  ),
                ]),
              ),
            ]),
            // Room-enter effect (Hoby sign_enter SVGA, staged; glossy
            // fallback until the Flutter upgrade enables SVGA playback).
            // Compact top pill (v1.6.0 fix) — never covers the mic seats.
            if (_showEnter)
              Positioned(
                top: 8, left: 0, right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 3))]),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const SvgaAnim(asset: AnimCatalog.svgaSignEnter, size: 28, fallbackIcon: Icons.auto_awesome, fallbackColor: Colors.white),
                        const SizedBox(width: 8),
                        Text('Welcome to ${room.name}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                      ]),
                    ),
                  ),
                ),
              ),
            // Gift-send effect — tiered by gift level (Hoby gift_level
            // SVGA, staged) over the lucky-gift PAG (plays natively; the
            // cannon Lottie plays on web as its fallback).
            if (_showAnim && _animGift != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Center(child: Stack(alignment: Alignment.center, children: [
                    const PagAnim(asset: AnimCatalog.pagLuckyGiftRes, size: 260, fallbackLottie: AnimCatalog.lottieCannonFire),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1.4),
                      duration: const Duration(milliseconds: 900),
                      builder: (_, scale, __) => Transform.scale(
                        scale: scale,
                        child: SvgaAnim(asset: _giftTierSvga(_animGift!), size: 130, fallbackIcon: giftIcon(_animGift!), fallbackColor: AppColors.goldDark),
                      ),
                    ),
                  ])),
                ),
              ),
            // Lucky-bag effect — level SVGA (staged) + cannon Lottie.
            if (_showLuckyBag)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const LottieAnim(asset: AnimCatalog.lottieCannonHit, size: 170),
                    const SizedBox(height: 6),
                    SvgaAnim(asset: [AnimCatalog.svgaLuckyBag1, AnimCatalog.svgaLuckyBag2, AnimCatalog.svgaLuckyBag3, AnimCatalog.svgaLuckyBag4][_luckyBagLevel - 1], size: 90, fallbackIcon: Icons.card_giftcard, fallbackColor: AppColors.goldDark),
                    Text('Lucky Bag Lv$_luckyBagLevel sent!', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                  ])),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  /// Mic control row (demo Room page): Invite, my Mute/Unmute, host
  /// Lock All / Unlock All. Uses only the existing AppState seat methods.
  Widget _micControls(BuildContext context, AppState state, MicSeat? mySeat) {
    Widget pill(IconData icon, String label, VoidCallback? onTap, {bool rose = false}) {
      return InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            gradient: rose ? AppColors.pinkGradient : AppColors.goldGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.15), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: rose ? Colors.white : AppColors.deepPurple),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: rose ? Colors.white : AppColors.deepPurple)),
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          pill(Icons.person_add, 'Invite', () => showToast(context, 'Room link copied — share it to invite friends')),
          const SizedBox(width: 8),
          if (mySeat != null)
            pill(mySeat.muted ? Icons.mic_off : Icons.mic, mySeat.muted ? 'Unmute' : 'Mute', () => state.toggleSeatMute(mySeat.index), rose: mySeat.muted)
          else
            pill(Icons.mic_none, 'Mute', () => showToast(context, 'Tap an empty seat to take the mic first')),
          if (state.iAmHost) ...[
            const SizedBox(width: 8),
            pill(Icons.lock, 'Lock', () => _lockSeats(state, lock: true)),
            const SizedBox(width: 8),
            pill(Icons.lock_open, 'Unmute', () => _lockSeats(state, lock: false)),
            const SizedBox(width: 8),
            pill(Icons.lock, 'Lock All', () => _lockSeats(state, lock: true)),
            const SizedBox(width: 8),
            pill(Icons.lock_open, 'Unlock All', () => _lockSeats(state, lock: false)),
          ],
          // Hoby-style room entries (v1.6.0)
          const SizedBox(width: 8),
          pill(Icons.card_giftcard, 'Lucky Bag', () => _luckyBagSheet(context, state)),
          const SizedBox(width: 8),
          pill(Icons.redeem, 'Red Packet', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RedPacketScreen()))),
          const SizedBox(width: 8),
          pill(Icons.emoji_events, 'PK', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PkFlowScreen()))),
          const SizedBox(width: 8),
          pill(Icons.sports_esports, 'Games', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen()))),
          const SizedBox(width: 8),
          pill(Icons.palette, 'Themes', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomThemesScreen()))),
          const SizedBox(width: 8),
          pill(Icons.group, 'Members', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomMembersScreen()))),
          if (state.iAmHost) ...[
            const SizedBox(width: 8),
            pill(Icons.admin_panel_settings, 'Manager', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomManagerScreen())), rose: true),
          ],
        ]),
      ),
    );
  }

  /// Lucky Bag sheet (Hoby-style lv1–lv4) — host drops a coin bag
  /// split among receivers; uses the existing sendLuckyBag rule.
  void _luckyBagSheet(BuildContext context, AppState state) {
    int level = 1;
    int receivers = 5;
    const amounts = [100, 500, 1000, 5000];
    showModalBottomSheet(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) => SafeArea(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Expanded(child: Text('Lucky Bag', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
          // Cannon countdown button (Hoby Lottie).
          LottieAnim(asset: AnimCatalog.lottieCannonButtonDown, size: 52),
        ]),
        const Text('Drop a coin bag — the room grabs shares from it.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 12),
        // Cannon effects (Hoby SVGA, staged) under the sheet header.
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SvgaAnim(asset: AnimCatalog.svgaCannonFire, size: 36, fallbackIcon: null),
          SizedBox(width: 10),
          SvgaAnim(asset: AnimCatalog.svgaCannonButtonDown, size: 36, fallbackIcon: null),
          SizedBox(width: 10),
          SvgaAnim(asset: AnimCatalog.svgaCannonHit1, size: 36, fallbackIcon: null),
        ]),
        const SizedBox(height: 8),
        Row(children: [1, 2, 3, 4].map((l) {
          final selected = level == l;
          return Expanded(child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => setSheet(() => level = l),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: selected ? [AppColors.chestGreenGradient, AppColors.blueGradient, AppColors.pinkGradient, AppColors.chestRedGoldGradient][l - 1] : null,
                  color: selected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                ),
                child: Column(children: [
                  Text('Lv$l', style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.textDark)),
                  Text(fmtMoney(amounts[l - 1]), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.goldDark)),
                ]),
              ),
            ),
          ));
        }).toList()),
        const SizedBox(height: 12),
        Row(children: [
          const Text('Receivers: ', style: TextStyle(fontWeight: FontWeight.w700)),
          IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: receivers > 1 ? () => setSheet(() => receivers--) : null),
          Text('$receivers', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: receivers < 20 ? () => setSheet(() => receivers++) : null),
          const Spacer(),
          Text('Each gets ~${fmtMoney(amounts[level - 1] ~/ receivers)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: 'Send Lucky Bag · ${fmtMoney(amounts[level - 1])} coins',
            onPressed: () {
              final err = state.sendLuckyBag(amounts[level - 1], receivers);
              Navigator.pop(ctx);
              if (err == null) {
                setState(() { _luckyBagLevel = level; _showLuckyBag = true; });
                Future.delayed(const Duration(milliseconds: 2200), () {
                  if (mounted) setState(() => _showLuckyBag = false);
                });
              }
              showToast(context, err ?? 'Lucky Bag sent to the room!');
            },
          ),
        ),
      ]),
    ))));
  }

  void _lockSeats(AppState state, {required bool lock}) {
    for (var i = 0; i < state.seats.length; i++) {
      final s = state.seats[i];
      if (lock && s.state == SeatState.empty) state.toggleSeatLock(i);
      if (!lock && s.state == SeatState.locked) state.toggleSeatLock(i);
    }
    showToast(context, lock ? 'All empty seats locked' : 'All seats unlocked');
  }

  void _sendChat(AppState state) {
    if (_chatCtrl.text.trim().isEmpty) return;
    state.sendRoomMessage(_chatCtrl.text);
    _chatCtrl.clear();
  }

  Widget _chatTabChip(int index, String label) {
    final selected = _chatTab == index;
    return InkWell(
      onTap: () => setState(() => _chatTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.textDark)),
      ),
    );
  }

  /// Renders @Name mentions in purple bold; the rest in dark text.
  Widget _mentionText(String text, {bool isGift = false}) {
    final baseStyle = TextStyle(color: isGift ? AppColors.goldDark : AppColors.textDark, fontSize: 12.5);
    const mentionStyle = TextStyle(color: AppColors.purple, fontWeight: FontWeight.w800, fontSize: 12.5);
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in RegExp(r'@\w+').allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start), style: baseStyle));
      spans.add(TextSpan(text: m.group(0), style: mentionStyle));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    if (spans.isEmpty) spans.add(TextSpan(text: text, style: baseStyle));
    return RichText(text: TextSpan(children: spans));
  }

  /// @-mention picker — inserts "@Name " into the message field.
  void _mentionPicker(BuildContext context, AppState state) {
    final people = <AppUser>{
      ...state.seats.where((s) => s.user != null).map((s) => s.user!),
      ...state.users,
    }.toList();
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 6), child: Text('Mention someone', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
      ...people.take(8).map((u) => ListTile(
            leading: UserAvatar(user: u, size: 38),
            title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('ID: ${u.id}'),
            onTap: () {
              _chatCtrl.text = '${_chatCtrl.text}@${u.name.split(' ').first} ';
              _chatCtrl.selection = TextSelection.fromPosition(TextPosition(offset: _chatCtrl.text.length));
              Navigator.pop(ctx);
            },
          )),
    ])));
  }

  Widget _seatWidget(BuildContext context, AppState state, MicSeat seat) {
    Widget inner;
    if (seat.state == SeatState.locked) {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))), child: const Icon(Icons.lock, color: AppColors.textMuted, size: 20)),
        const SizedBox(height: 3),
        const Text('Locked', style: TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
      ]);
    } else if (seat.state == SeatState.occupied && seat.user != null) {
      final u = seat.user!;
      // Mic skin (Hoby-style, v1.6.0): the seat frame takes the
      // selected skin colour; the host keeps the gold frame.
      final skinColor = HobyData.micSkins[state.micSkinIndex].$2;
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: u.id == state.activeRoom!.owner.id ? AppColors.gold : skinColor, width: 2.5),
              boxShadow: seat.speaking ? [const BoxShadow(color: AppColors.gold, blurRadius: 10, spreadRadius: 2)] : [],
            ),
            child: UserAvatar(user: u, size: 44, showFrame: false),
          ),
          Positioned(right: 0, bottom: 0, child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: seat.muted ? Colors.red : AppColors.success, shape: BoxShape.circle),
            child: Icon(seat.muted ? Icons.mic_off : Icons.mic, size: 10, color: Colors.white),
          )),
        ]),
        const SizedBox(height: 3),
        Text(u.name.split(' ').first, style: const TextStyle(color: AppColors.textDark, fontSize: 9.5, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
      ]);
    } else {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.7), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))), child: const Icon(Icons.mic_none, color: AppColors.textMuted, size: 20)),
        const SizedBox(height: 3),
        Text('Mic ${seat.index + 1}', style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
      ]);
    }
    return InkWell(
      onTap: () => _seatTap(context, state, seat),
      onLongPress: state.iAmHost ? () => state.toggleSeatLock(seat.index) : null,
      child: inner,
    );
  }

  void _seatTap(BuildContext context, AppState state, MicSeat seat) {
    final me = state.currentUser!;
    if (seat.state == SeatState.empty) {
      showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.mic, color: AppColors.purple), title: Text('Take Mic ${seat.index + 1}'), onTap: () { state.takeSeat(seat.index); Navigator.pop(ctx); }),
        if (state.iAmHost)
          ListTile(leading: const Icon(Icons.lock, color: AppColors.purple), title: const Text('Lock this seat'), onTap: () { state.toggleSeatLock(seat.index); Navigator.pop(ctx); }),
      ])));
      return;
    }
    if (seat.state == SeatState.locked) {
      if (state.iAmHost) {
        showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: ListTile(
          leading: const Icon(Icons.lock_open, color: AppColors.purple), title: const Text('Unlock this seat'),
          onTap: () { state.toggleSeatLock(seat.index); Navigator.pop(ctx); },
        )));
      } else {
        showToast(context, 'This seat is locked by the host');
      }
      return;
    }
    // occupied
    final u = seat.user!;
    final mine = u.id == me.id;
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: UserAvatar(user: u, size: 40), title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('ID: ${u.id} · Lv.${u.level}')),
      if (!mine) ...[
        ListTile(leading: const Icon(Icons.card_giftcard, color: AppColors.purple), title: const Text('Send Gift'), onTap: () { Navigator.pop(ctx); _giftPanel(context, state, target: u); }),
        ListTile(leading: const Icon(Icons.chat, color: AppColors.purple), title: const Text('Message'), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u))); }),
        ListTile(leading: const Icon(Icons.person_add, color: AppColors.purple), title: const Text('Follow'), onTap: () { Navigator.pop(ctx); showToast(context, 'You are now following ${u.name}'); }),
      ],
      if (mine)
        ListTile(leading: const Icon(Icons.mic_off, color: AppColors.purple), title: const Text('Leave Mic'), onTap: () { state.leaveSeat(); Navigator.pop(ctx); }),
      if (state.iAmHost && !mine) ...[
        ListTile(leading: Icon(seat.muted ? Icons.mic : Icons.mic_off, color: AppColors.purple), title: Text(seat.muted ? 'Unmute Seat' : 'Mute Seat'), onTap: () { state.toggleSeatMute(seat.index); Navigator.pop(ctx); }),
        ListTile(leading: const Icon(Icons.remove_circle_outline, color: Colors.orange), title: const Text('Kick from Mic'), onTap: () { state.kickFromSeat(seat.index); Navigator.pop(ctx); }),
        ListTile(leading: const Icon(Icons.block, color: Colors.red), title: const Text('Block from Room'), onTap: () { state.blockUserFromRoom(u); Navigator.pop(ctx); showToast(context, '${u.name} blocked — removed from the room'); }),
      ],
      if (!mine)
        ListTile(leading: const Icon(Icons.flag, color: AppColors.textMuted), title: const Text('Report User'), onTap: () { Navigator.pop(ctx); showToast(context, 'Report submitted to moderation'); }),
    ])));
  }

  void _giftPanel(BuildContext context, AppState state, {AppUser? target}) {
    _giftTarget = target ?? state.activeRoom!.owner;
    int qty = 1;
    Gift selected = Seed.gifts.first;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('Send Gift to ', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            Text(_giftTarget!.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.purple, fontSize: 16)),
            const SizedBox(width: 8),
            InkWell(
              onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftBoxesScreen())); },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(11)),
                child: const Text('Gift Boxes', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())); },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 16), Text(' ${state.coins}', style: const TextStyle(fontWeight: FontWeight.w700))]),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          // Gift category tabs (Hoby-style) + records / blind box links.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              ...HobyData.giftCategories.keys.map((cat) {
                final selCat = _giftCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => setSheet(() => _giftCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: selCat ? AppColors.pinkGradient : null,
                        color: selCat ? null : Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                      ),
                      child: Text(cat, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: selCat ? Colors.white : AppColors.textDark)),
                    ),
                  ),
                );
              }),
              const SizedBox(width: 4),
              InkWell(
                onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftRecordsScreen())); },
                child: const Row(children: [Icon(Icons.receipt_long, size: 16, color: AppColors.purple), Text(' Records', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.purple))]),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const BlindBoxScreen())); },
                child: const Row(children: [Icon(Icons.card_giftcard, size: 16, color: AppColors.goldDark), Text(' Blind Box', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.goldDark))]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 10, crossAxisSpacing: 8, childAspectRatio: 0.72),
            itemCount: HobyData.giftCategories[_giftCategory]!.length,
            itemBuilder: (_, i) {
              final g = Seed.gifts.firstWhere((x) => x.id == HobyData.giftCategories[_giftCategory]![i]);
              final sel = selected.id == g.id;
              return InkWell(
                onTap: () => setSheet(() => selected = g),
                child: Container(
                  decoration: BoxDecoration(color: sel ? AppColors.purple.withValues(alpha: 0.1) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? AppColors.purple : Colors.black12, width: sel ? 2 : 1)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    GlossyIcon(icon: giftIcon(g), size: 44, gradient: giftGradient(g)),
                    Text(g.name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                    Text('${g.coinPrice} coins', style: const TextStyle(fontSize: 10, color: AppColors.goldDark, fontWeight: FontWeight.w700)),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(children: [
            const Text('Qty:', style: TextStyle(fontWeight: FontWeight.w600)),
            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: qty > 1 ? () => setSheet(() => qty--) : null),
            Text('$qty', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setSheet(() => qty++)),
            const Spacer(),
            GoldButton(label: 'Send · ${selected.coinPrice * qty} coins', onPressed: () {
              final err = state.sendGift(gift: selected, receiver: _giftTarget!, quantity: qty);
              Navigator.pop(ctx);
              if (err != null) {
                showToast(context, err);
              } else {
                state.roomChat.add(RoomChatMessage(state.currentUser!, 'sent ${selected.name} x$qty to ${_giftTarget!.name}', isSystem: true, isGift: true));
                if (selected.hasFullAnimation) {
                  setState(() { _animGift = selected; _showAnim = true; });
                  Future.delayed(const Duration(milliseconds: 1600), () { if (mounted) setState(() => _showAnim = false); });
                }
                showToast(context, 'Gift sent to ${_giftTarget!.name}');
              }
            }),
          ]),
        ]),
      )),
    );
  }
}
