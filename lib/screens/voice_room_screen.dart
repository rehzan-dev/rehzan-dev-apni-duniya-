import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import 'chat_screen.dart';
import 'wallet_screen.dart';
import 'room_settings_screen.dart';
import 'music_screen.dart';
import 'room_rewards_screen.dart';
import 'pk_flow_screen.dart';
import 'red_packet_screen.dart';
import 'room_manager_screen.dart';
import 'room_members_screen.dart';
import 'room_themes_screen.dart';
import 'games_entry_screen.dart';
import 'blind_box_screen.dart';
import '../widgets/popups.dart';
import 'message_center_screen.dart';
import 'events_screen.dart';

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
  final _chatFocus = FocusNode();
  final _micScrollCtrl = ScrollController(); // mic-action row (defect 1)
  final _giftTabScrollCtrl = ScrollController(); // gift-panel category tabs (v1.7.2 defect 4)
  bool _micCanScroll = false; // v1.7.2: mic row overflows → chevrons enabled
  bool _micAtStart = true;
  bool _micAtEnd = false;
  AppUser? _giftTarget;
  Gift? _animGift;
  bool _showAnim = false;
  bool _showEnter = true; // room-enter effect on entry (Hoby sign_enter)
  bool _showLuckyBag = false;
  int _luckyBagLevel = 1;
  int _chatTab = 0; // 0 All, 1 Chat, 2 Gifts, 3 Notify (client LEFT design)
  String _giftCategory = 'Gift';
  int _giftPage = 0;
  int _giftQty = 1;
  bool _showBackpack = false;

  @override
  void dispose() {
    _chatCtrl.dispose();
    _chatFocus.dispose();
    _micScrollCtrl.removeListener(_updateMicScrollState);
    _micScrollCtrl.dispose();
    _giftTabScrollCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // v1.7.2: keep the mic-row chevrons in sync with the scroll position.
    _micScrollCtrl.addListener(_updateMicScrollState);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateMicScrollState());
    // v2.0.0: enter-room chat line (reference: "jutt sahib Enter Room").
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final st = context.read<AppState>();
      final me = st.currentUser;
      if (me != null && !st.roomChat.any((m) => m.isSystem && m.text == '${me.name} Enter Room')) {
        st.roomChat.add(RoomChatMessage(me, '${me.name} Enter Room', isSystem: true));
        setState(() {});
      }
    });
    // Room-enter effect plays once, then hides (~2.5s).
    Future.delayed(const Duration(milliseconds: 2500), () {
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
    final seatCount = state.seats.length > 20 ? 20 : state.seats.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFFD6E8), Color(0xFFFFF0F6)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Stack(children: [
            // v2.0.0 req 15: pink palace background (client LEFT design),
            // full-bleed cover + soft light overlay for readability.
            const Positioned.fill(
              child: GeneratedImage(asset: 'assets/generated/room_bg_pink.webp', fallbackIcon: Icons.castle),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x2EFFFFFF), Color(0x14FFFFFF), Color(0x38FFD6E8)])),
              ),
            ),
            LayoutBuilder(builder: (context, box) {
              final compact = box.maxHeight < 500;
              return Column(children: [
              // Header: host DP (gold ring) + name/ID on translucent
              // white pill; golden circle actions on the right.
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                child: Row(children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.goldBorder, width: 1.4),
                      ),
                      child: Row(children: [
                        Container(
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.goldBorder, width: 2)),
                          child: UserAvatar(user: room.owner, size: 36, showFrame: true),
                        ),
                        const SizedBox(width: 7),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          Text(room.name, style: const TextStyle(color: Color(0xFF3A2410), fontWeight: FontWeight.w900, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('ID: ${room.id} · Lv:${room.level}', style: const TextStyle(color: Color(0xFF7A5A2E), fontSize: 10.5, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ])),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _goldCircle(
                    tooltip: 'Follow room',
                    onTap: () => showToast(context, 'You are now following ${room.name}'),
                    child: const AssetIcon(asset: 'assets/generated/icon_heart_gold.webp', size: 26, fallback: Icons.favorite),
                  ),
                  const SizedBox(width: 5),
                  _goldCircle(
                    tooltip: 'Share room',
                    onTap: () => showToast(context, 'Room link copied'),
                    child: const Icon(Icons.share, size: 18, color: Color(0xFF5A3A00)),
                  ),
                  if (state.iAmHost) ...[
                    const SizedBox(width: 5),
                    _goldCircle(
                      tooltip: 'Room Settings',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen())),
                      child: const Icon(Icons.settings, size: 18, color: Color(0xFF5A3A00)),
                    ),
                  ],
                  const SizedBox(width: 5),
                  _goldCircle(
                    tooltip: 'Room menu',
                    onTap: () => _roomMenuSheet(context, state),
                    child: const Icon(Icons.more_horiz, size: 18, color: Color(0xFF5A3A00)),
                  ),
                  const SizedBox(width: 5),
                  _goldCircle(
                    tooltip: 'Minimise (room stays live)',
                    onTap: () {
                      state.minimiseRoom();
                      Navigator.pop(context);
                    },
                    child: const Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF5A3A00)),
                  ),
                  const SizedBox(width: 5),
                  _goldCircle(
                    tooltip: 'Leave room',
                    onTap: () async {
                      await state.leaveRoom();
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Icon(Icons.power_settings_new, size: 18, color: Color(0xFFB71C1C)),
                  ),
                ]),
              ),
              if (!compact) ...[
              // Announcement chip — translucent white, golden border.
              Container(
                margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.78), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldBorder, width: 1.3)),
                child: Row(children: [
                  const Icon(Icons.campaign, color: AppColors.goldDeep, size: 16),
                  const SizedBox(width: 7),
                  Expanded(child: Text(room.announcement, style: const TextStyle(color: Color(0xFF3A2410), fontSize: 11.5, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              ),
              // Trophy + Room Rewards chips (both open Room Rewards).
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
                child: Row(children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.78), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldBorder, width: 1.3)),
                        child: Row(children: [
                          const Icon(Icons.emoji_events, color: AppColors.goldDeep, size: 18),
                          const SizedBox(width: 6),
                          Expanded(child: Text('${formatCount(room.totalCoins)} coins', style: const TextStyle(color: Color(0xFF3A2410), fontWeight: FontWeight.w900, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(gradient: AppColors.goldPillGradient, borderRadius: BorderRadius.circular(10)), child: Text('${room.online} online', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black))),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.78), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldBorder, width: 1.3)),
                        child: Row(children: [
                          const GeneratedImage(asset: 'assets/generated/chest_art.webp', width: 26, height: 26, fallbackIcon: Icons.card_giftcard),
                          const SizedBox(width: 6),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            const Text('Room Rewards', style: TextStyle(color: Color(0xFF3A2410), fontWeight: FontWeight.w900, fontSize: 11.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('${fmtMoney(state.roomRewardSpendFor(room.id))} / ${formatCount(state.roomRewardCurrentTier(room.id).targetCoins)} this week', style: const TextStyle(color: Color(0xFF7A5A2E), fontSize: 10, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ])),
                          const Icon(Icons.chevron_right, color: AppColors.goldDeep, size: 18),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
              // Seats: 20 golden chairs, 5 columns x 4 rows (No.1–No.20).
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: (box.maxHeight - 478).clamp(88.0, 364.0)),
                  child: GridView.builder(
                  padding: const EdgeInsets.only(top: 10),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 4, crossAxisSpacing: 4, mainAxisExtent: 86),
                  itemCount: seatCount,
                  itemBuilder: (_, i) => _seatWidget(context, state, state.seats[i]),
                )),
              ),
              ],
              // Chat tabs: All / Chat / Gifts / Notify golden pills.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: Row(children: [
                  _chatTabChip(0, 'All'),
                  const SizedBox(width: 6),
                  _chatTabChip(1, 'Chat'),
                  const SizedBox(width: 6),
                  _chatTabChip(2, 'Gifts'),
                  const SizedBox(width: 6),
                  _chatTabChip(3, 'Notify'),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomMembersScreen())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldBorder, width: 1.2)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.group, size: 14, color: AppColors.goldDeep), Text(' ${room.online}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF3A2410)))]),
                    ),
                  ),
                ]),
              ),
              // Chat area with floating Lucky Wheel / chest / gamepad
              // column over its right side (client LEFT design).
              Expanded(
                child: Stack(children: [
                  Positioned.fill(
                    child: Builder(builder: (_) {
                      final shown = state.roomChat.where((m) {
                        if (_chatTab == 1) return !m.isSystem && !m.isGift;
                        if (_chatTab == 2) return m.isGift;
                        if (_chatTab == 3) return m.isSystem && !m.isGift;
                        return true;
                      }).toList();
                      if (shown.isEmpty) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            margin: const EdgeInsets.fromLTRB(12, 8, 96, 0),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(color: const Color(0xFF3A2410).withValues(alpha: 0.45), borderRadius: BorderRadius.circular(16)),
                            child: const Text('No messages in this stream yet', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 8, 96, 8),
                        itemCount: shown.length,
                        itemBuilder: (_, i) => _chatRow(shown[i]),
                      );
                    }),
                  ),
                  Positioned(
                    right: 10,
                    top: 6, bottom: 0,
                    child: SingleChildScrollView(child: Column(children: [
                      _floatCard(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsScreen())),
                        child: const Column(mainAxisSize: MainAxisSize.min, children: [
                          AssetIcon(asset: 'assets/generated/icon_lucky_wheel.webp', size: 32, fallback: Icons.casino),
                          Text('Lucky Wheel', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Color(0xFF3A2410))),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      _floatCard(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const GeneratedImage(asset: 'assets/generated/chest_art.webp', width: 30, height: 30, fallbackIcon: Icons.card_giftcard),
                          const SizedBox(height: 3),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (state.roomRewardSpendFor(room.id) / state.roomRewardCurrentTier(room.id).targetCoins).clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: AppColors.lightPink,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.goldDeep),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text('Weekly Reward', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Color(0xFF3A2410))),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      _floatCard(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())),
                        child: const Column(mainAxisSize: MainAxisSize.min, children: [
                          AssetIcon(asset: 'assets/generated/icon_gamepad.webp', size: 32, fallback: Icons.sports_esports),
                          Text('Games', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Color(0xFF3A2410))),
                        ]),
                      ),
                    ])),
                  ),
                ]),
              ),
              // Mic-action pills row (Invite/Mute/Lock/Lucky Bag/…).
              if (!compact) _micControls(context, state, mySeat),
              // Slim message input row above the golden control bar.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 7, 12, 0),
                child: Row(children: [
                  _goldCircle(
                    size: 36,
                    tooltip: 'Mention someone',
                    onTap: () => _mentionPicker(context, state),
                    child: const Icon(Icons.alternate_email, size: 18, color: Color(0xFF5A3A00)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _chatCtrl,
                      focusNode: _chatFocus,
                      style: const TextStyle(color: Color(0xFF3A2410), fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Type a message…',
                        hintStyle: const TextStyle(color: Color(0xFF9A7A4E), fontSize: 13),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.85),
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: AppColors.goldBorder, width: 1.3)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: AppColors.goldBorder, width: 1.3)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: AppColors.goldDeep, width: 1.8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      ),
                      onSubmitted: (_) => _sendChat(state),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _goldCircle(
                    size: 36,
                    tooltip: 'Send',
                    onTap: () => _sendChat(state),
                    child: const Icon(Icons.send, size: 17, color: Color(0xFF5A3A00)),
                  ),
                ]),
              ),
              if (!compact)
              // Golden bottom control bar (client LEFT design): chat,
              // mute, emoji, BIG gift centre, speaker, mail, menu.
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _bottomBtn('assets/generated/icon_chat_gold.webp', Icons.chat_bubble, 'Chat', () => _chatFocus.requestFocus()),
                  Stack(clipBehavior: Clip.none, children: [
                    _bottomBtn(
                      'assets/generated/icon_mute_gold.webp',
                      Icons.mic_off,
                      mySeat != null && mySeat.muted ? 'Unmute' : 'Mute',
                      () {
                        if (mySeat != null) {
                          state.toggleSeatMute(mySeat.index);
                        } else {
                          showToast(context, 'Tap an empty seat to take the mic');
                        }
                      },
                    ),
                    if (mySeat != null && mySeat.muted)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: const Icon(Icons.mic_off, size: 11, color: Colors.white),
                        ),
                      ),
                  ]),
                  _bottomBtn('assets/generated/icon_emoji_gold.webp', Icons.emoji_emotions, 'Emoji', () => _emojiPickerSheet(context, state)),
                  // BIG centre gift in purple-gold circle.
                  Tooltip(
                    message: 'Send gift',
                    child: InkWell(
                      onTap: () => _giftPanel(context, state),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB388FF), Color(0xFF7B1FA2)]),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.goldBorder, width: 2.4),
                          boxShadow: [BoxShadow(color: const Color(0xFF7B1FA2).withValues(alpha: 0.45), blurRadius: 10, offset: const Offset(0, 3))],
                        ),
                        child: const Center(child: AssetIcon(asset: 'assets/generated/icon_gift_big.webp', size: 46, fallback: Icons.card_giftcard)),
                      ),
                    ),
                  ),
                  _bottomBtn('assets/generated/icon_speaker_gold.webp', Icons.volume_up, 'Music', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicScreen()))),
                  Stack(clipBehavior: Clip.none, children: [
                    _bottomBtn('assets/generated/icon_mail_gold.webp', Icons.mail, 'Messages', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen()))),
                    if (state.unreadNotifications > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white, width: 1.2)),
                          child: Text('${state.unreadNotifications}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                        ),
                      ),
                  ]),
                  _bottomBtn('assets/generated/icon_menu_gold.webp', Icons.menu, 'More actions', () => _moreActionSheet(context, state)),
                ]),
              ),
            ]);
            }),
            // Entry effect overlay (animated golden welcome banner,
            // SVGA sign_enter) — floats over the chips for ~2.5s,
            // never covers the header or seats, layout does not jump.
            if (_showEnter)
              Positioned(
                top: 54,
                left: 14,
                right: 14,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutBack,
                  builder: (_, t, child) => Opacity(opacity: t.clamp(0.0, 1.0), child: Transform.scale(scale: 0.8 + 0.2 * t, child: child)),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldPillGradient,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.goldDeep, width: 1.4),
                        boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.45), blurRadius: 10, offset: const Offset(0, 3))],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const SvgaAnim(asset: AnimCatalog.svgaSignEnter, size: 26, fallbackIcon: Icons.auto_awesome, fallbackColor: Color(0xFF5A3A00)),
                        const SizedBox(width: 8),
                        Flexible(child: Text('Welcome to ${room.name}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13), overflow: TextOverflow.ellipsis)),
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

  /// Golden circle action button (header / input row).
  Widget _goldCircle({required Widget child, required VoidCallback onTap, String? tooltip, double size = 34}) {
    final btn = InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: AppColors.goldPillGradient,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.goldDeep, width: 1.3),
          boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Center(child: child),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip, child: btn);
  }

  /// Golden bottom-bar button using the generated 3D icon art.
  Widget _bottomBtn(String asset, IconData fallback, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.35), blurRadius: 7, offset: const Offset(0, 2))]),
          child: AssetIcon(asset: asset, size: MediaQuery.sizeOf(context).width < 360 ? 37 : 44, fallback: fallback),
        ),
      ),
    );
  }

  /// Floating right-column card (Lucky Wheel / chest / gamepad).
  Widget _floatCard({required Widget child, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.goldBorder, width: 1.5),
          boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.3), blurRadius: 7, offset: const Offset(0, 2))],
        ),
        child: child,
      ),
    );
  }

  /// One chat message: avatar + name + text on a dark translucent
  /// pill, white text (client LEFT design). System/welcome and gift
  /// lines use the same pill; @mentions stay highlighted.
  Widget _chatRow(RoomChatMessage m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 5, 11, 5),
          decoration: BoxDecoration(
            color: const Color(0xFF3A2410).withValues(alpha: m.isGift ? 0.62 : 0.48),
            borderRadius: BorderRadius.circular(17),
            border: m.isGift ? Border.all(color: AppColors.goldBorder, width: 1.1) : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.goldBorder, width: 1.4)),
              child: UserAvatar(user: m.sender, size: 26),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: m.isSystem || m.isGift
                    ? _mentionText(m.text, isGift: m.isGift)
                    : RichText(
                        text: TextSpan(children: [
                          TextSpan(text: '${m.sender.name}  ', style: const TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.w900, fontSize: 12.5)),
                          ..._mentionSpans(m.text),
                        ]),
                      ),
              ),
            ),
            if (m.isGift) ...[
              const SizedBox(width: 5),
              const Padding(padding: EdgeInsets.only(top: 2), child: AssetIcon(asset: 'assets/generated/icon_gift_big.webp', size: 20, fallback: Icons.card_giftcard)),
            ],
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
            gradient: rose ? AppColors.pinkGradient : AppColors.goldPillGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: rose ? AppColors.pink : AppColors.goldDeep, width: 1.2),
            boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.3), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: rose ? Colors.white : Colors.black),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: rose ? Colors.white : Colors.black)),
          ]),
        ),
      );
    }

    // v1.7.2 fix (defect 1): the row is horizontally scrollable with
    // a thick gold scrollbar thumb AND tap-to-scroll chevron buttons
    // at both edges — every pill stays reachable by tap or drag;
    // nothing is deleted to make it fit. The 4px default thumb was
    // invisible on the dark room background, and a mouse-wheel scroll
    // cannot move a horizontal list, which is why QA saw no scrollbar
    // and no drag movement; the chevrons remove that dependence.
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(children: [
        _micScrollChevron(Icons.chevron_left, -1),
        const SizedBox(width: 4),
        Expanded(
          child: Theme(
            data: Theme.of(context).copyWith(
              scrollbarTheme: ScrollbarThemeData(
                thumbColor: WidgetStateProperty.all(AppColors.gold),
              ),
            ),
            child: Scrollbar(
              controller: _micScrollCtrl,
              thumbVisibility: true,
              thickness: 6,
              radius: const Radius.circular(3),
              child: SingleChildScrollView(
              controller: _micScrollCtrl,
              scrollDirection: Axis.horizontal,
              physics: const AlwaysScrollableScrollPhysics(),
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
          ),
          ),
        ),
        const SizedBox(width: 4),
        _micScrollChevron(Icons.chevron_right, 1),
      ]),
    );
  }

  /// v1.7.2: tap-to-scroll chevron for the mic-action row. Tapping
  /// moves the row ~220px toward [dir] (-1 left, +1 right); the
  /// button dims when the row cannot move further that way.
  Widget _micScrollChevron(IconData icon, int dir) {
    final atEdge = dir < 0 ? _micAtStart : _micAtEnd;
    final disabled = !_micCanScroll || atEdge;
    return Opacity(
      opacity: disabled ? 0.35 : 1,
      child: InkWell(
        onTap: disabled
            ? null
            : () {
                final max = _micScrollCtrl.position.maxScrollExtent;
                final target = (_micScrollCtrl.offset + dir * 220).clamp(0.0, max);
                _micScrollCtrl.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
              },
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(gradient: AppColors.goldPillGradient, shape: BoxShape.circle, border: Border.all(color: AppColors.goldDeep, width: 1.2)),
          child: Icon(icon, size: 20, color: Colors.black),
        ),
      ),
    );
  }

  /// v1.7.2: tracks whether the mic-action row overflows and where
  /// it sits, so the chevrons dim at the ends. Called from the
  /// controller listener and once after first layout.
  void _updateMicScrollState() {
    if (!mounted || !_micScrollCtrl.hasClients) return;
    final max = _micScrollCtrl.position.maxScrollExtent;
    final off = _micScrollCtrl.position.pixels;
    final canScroll = max > 0;
    final atStart = off <= 1;
    final atEnd = off >= max - 1;
    if (canScroll != _micCanScroll || atStart != _micAtStart || atEnd != _micAtEnd) {
      setState(() {
        _micCanScroll = canScroll;
        _micAtStart = atStart;
        _micAtEnd = atEnd;
      });
    }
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 360 ? 10 : 15, vertical: 6),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.goldPillGradient : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldDeep, width: 1.3),
          boxShadow: selected ? [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2))] : null,
        ),
        child: Align(alignment: Alignment.center, widthFactor: 1, heightFactor: 1, child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: selected ? Colors.black : const Color(0xFF6B4A12)))),
      ),
    );
  }

  /// @Name mention spans — highlighted on the dark chat pill.
  List<TextSpan> _mentionSpans(String text, {bool isGift = false}) {
    final baseStyle = TextStyle(color: isGift ? const Color(0xFFFFE082) : Colors.white, fontSize: 12.5, fontWeight: isGift ? FontWeight.w800 : FontWeight.w500);
    const mentionStyle = TextStyle(color: Color(0xFFFF8FAB), fontWeight: FontWeight.w900, fontSize: 12.5);
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in RegExp(r'@\w+').allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start), style: baseStyle));
      spans.add(TextSpan(text: m.group(0), style: mentionStyle));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    if (spans.isEmpty) spans.add(TextSpan(text: text, style: baseStyle));
    return spans;
  }

  Widget _mentionText(String text, {bool isGift = false}) {
    return RichText(text: TextSpan(children: _mentionSpans(text, isGift: isGift)));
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

  /// Dark pill label under each golden chair (No.N / name / Locked).
  Widget _seatLabel(Widget child) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 86),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: AppColors.launch.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(9)),
      child: child,
    );
  }

  Widget _chair() => const AssetIcon(asset: 'assets/generated/chair_gold.webp', size: 50, fallback: Icons.chair);

  Widget _seatWidget(BuildContext context, AppState state, MicSeat seat) {
    Widget inner;
    if (seat.state == SeatState.locked) {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(alignment: Alignment.center, children: [
          _chair(),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(gradient: AppColors.goldPillGradient, shape: BoxShape.circle, border: Border.all(color: AppColors.goldDeep, width: 1.2)),
            child: const Icon(Icons.lock, color: Color(0xFF5A3A00), size: 15),
          ),
        ]),
        const SizedBox(height: 2),
        _seatLabel(const Text('Locked', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800))),
      ]);
    } else if (seat.state == SeatState.occupied && seat.user != null) {
      final u = seat.user!;
      final isHost = u.id == state.activeRoom!.owner.id;
      final displayName = u.name.trim().isEmpty ? 'User' : u.name.trim().split(' ').first;
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          _chair(),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.goldBorder, width: 2.4),
              boxShadow: seat.speaking
                  ? [const BoxShadow(color: AppColors.gold, blurRadius: 12, spreadRadius: 3)]
                  : [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 5, offset: const Offset(0, 2))],
            ),
            child: UserAvatar(user: u, size: 38, showFrame: false),
          ),
          if (isHost)
            const Positioned(top: -11, child: AssetIcon(asset: 'assets/generated/icon_crown_gold2.webp', size: 20, fallback: Icons.workspace_premium)),
          Positioned(right: 2, bottom: 0, child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: seat.muted ? Colors.red : AppColors.success, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1)),
            child: Icon(seat.muted ? Icons.mic_off : Icons.mic, size: 10, color: Colors.white),
          )),
        ]),
        const SizedBox(height: 2),
        _seatLabel(Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text('No.${seat.index + 1} ', style: const TextStyle(color: Color(0xFFFFE082), fontSize: 9.5, fontWeight: FontWeight.w800)),
            Flexible(child: Text(displayName, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis, maxLines: 1)),
          ]),
          Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.favorite, size: 9, color: Color(0xFFFF5C8A)),
            const SizedBox(width: 2),
            Text(formatCount(u.points), style: const TextStyle(color: Color(0xFFFFE082), fontSize: 9, fontWeight: FontWeight.w800)),
          ]),
        ])),
      ]);
    } else {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        _chair(),
        const SizedBox(height: 2),
        _seatLabel(Text('No.${seat.index + 1}', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800))),
      ]);
    }
    return InkWell(
      onTap: () => _seatTap(context, state, seat),
      onLongPress: state.iAmHost ? () => state.toggleSeatLock(seat.index) : null,
      child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter,
          child: SizedBox(width: 70, child: inner)),
    );
  }

  void _seatTap(BuildContext context, AppState state, MicSeat seat) {
    final me = state.currentUser!;
    if (seat.state == SeatState.empty) {
      showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.mic, color: AppColors.purple), title: Text('Take seat No.${seat.index + 1}'), onTap: () { state.takeSeat(seat.index); Navigator.pop(ctx); }),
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
    // occupied — Hoby-style sheet: Detail / Down the mic /
    // Mute the mic / Unlock the mic / Cancel, plus Send Gift /
    // Message / Follow / host actions / Report.
    final u = seat.user!;
    final mine = u.id == me.id;
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: UserAvatar(user: u, size: 40), title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('ID: ${u.id} · Lv.${u.level}')),
      ListTile(leading: const Icon(Icons.person, color: AppColors.purple), title: const Text('Detail'), onTap: () {
        Navigator.pop(ctx);
        showUserProfileCard(context, u, onSendGift: () => _giftPanel(context, state, target: u));
      }),
      if (mine)
        ListTile(leading: const Icon(Icons.mic_off, color: AppColors.purple), title: const Text('Down the mic'), onTap: () { state.leaveSeat(); Navigator.pop(ctx); })
      else if (state.iAmHost)
        ListTile(leading: const Icon(Icons.remove_circle_outline, color: Colors.orange), title: const Text('Down the mic'), onTap: () { state.kickFromSeat(seat.index); Navigator.pop(ctx); }),
      ListTile(leading: Icon(seat.muted ? Icons.mic : Icons.mic_off, color: AppColors.purple), title: Text(seat.muted ? 'Unlock the mic' : 'Mute the mic'), onTap: () { state.toggleSeatMute(seat.index); Navigator.pop(ctx); }),
      if (!mine) ...[
        ListTile(leading: const Icon(Icons.card_giftcard, color: AppColors.purple), title: const Text('Send Gift'), onTap: () { Navigator.pop(ctx); _giftPanel(context, state, target: u); }),
        ListTile(leading: const Icon(Icons.chat, color: AppColors.purple), title: const Text('Message'), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u))); }),
        ListTile(leading: const Icon(Icons.person_add, color: AppColors.purple), title: const Text('Follow'), onTap: () { Navigator.pop(ctx); showToast(context, 'You are now following ${u.name}'); }),
      ],
      if (state.iAmHost && !mine)
        ListTile(leading: const Icon(Icons.block, color: Colors.red), title: const Text('Block from Room'), onTap: () { state.blockUserFromRoom(u); Navigator.pop(ctx); showToast(context, '${u.name} blocked — removed from the room'); }),
      if (!mine)
        ListTile(leading: const Icon(Icons.flag, color: AppColors.textMuted), title: const Text('Report User'), onTap: () { Navigator.pop(ctx); showToast(context, 'Report submitted to moderation'); }),
      ListTile(leading: const Icon(Icons.close, color: AppColors.textMuted), title: const Text('Cancel'), onTap: () => Navigator.pop(ctx)),
    ])));
  }

  /// 4-dot room menu (v1.7.0): Settings, Room Reward, Room
  /// Information, Block List, Leave Room.
  void _roomMenuSheet(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.settings, color: AppColors.purple), title: const Text('Settings'), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen())); }),
      ListTile(leading: const Icon(Icons.card_giftcard, color: AppColors.purple), title: const Text('Room Reward'), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))); }),
      ListTile(leading: const Icon(Icons.info_outline, color: AppColors.purple), title: const Text('Room Information'), onTap: () { Navigator.pop(ctx); _roomInfoPopup(context, state, room); }),
      ListTile(leading: const Icon(Icons.block, color: AppColors.purple), title: const Text('Block List'), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomManagerScreen())); }),
      ListTile(leading: const Icon(Icons.call_end, color: Colors.redAccent), title: const Text('Leave Room'), onTap: () async { Navigator.pop(ctx); await state.leaveRoom(); if (context.mounted) Navigator.pop(context); }),
    ])));
  }

  /// Room Information popup: ID, Level, progress, announcement,
  /// Honor Wall, gold Settings button.
  void _roomInfoPopup(BuildContext context, AppState state, Room room) {
    final spend = state.roomRewardSpendFor(room.id);
    showDialog(context: context, builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(room.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          const SizedBox(height: 8),
          Text('Room ID: ${room.id}', style: const TextStyle(fontSize: 13.5)),
          Text('Level: Lv:${room.level}', style: const TextStyle(fontSize: 13.5)),
          Text('Progress: ${fmtMoney(spend)} / ${fmtMoney(state.roomRewardCurrentTier(room.id).targetCoins)} this week', style: const TextStyle(fontSize: 13.5)),
          const SizedBox(height: 6),
          Text('Announcement: ${room.announcement}', style: const TextStyle(fontSize: 13.5)),
          const SizedBox(height: 8),
          const Row(children: [Icon(Icons.emoji_events, color: AppColors.goldDark, size: 18), SizedBox(width: 6), Text('Honor Wall', style: TextStyle(fontWeight: FontWeight.w700))]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: GoldButton(label: 'Settings', onPressed: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen())); })),
        ]),
      ),
    ));
  }

  /// Emoji picker sheet (v1.7.0) — the ONLY place emojis appear in
  /// the app (chat content, allowed per user clarification
  /// 2026-12-10). Tapping inserts the emoji into the input.
  void _emojiPickerSheet(BuildContext context, AppState state) {
    const groups = <String, List<String>>{
      'Welcome': ['👋', '😊', '🙏', '🎉'],
      'Toss coins': ['🪙', '💰', '💸', '✨'],
      'Sing': ['🎤', '🎵', '🎶', '🎧'],
      'Shy': ['🙈', '😳', '☺️', '😌'],
      'LOL': ['😂', '🤣', '😆', '😄'],
      'Kiss': ['😘', '😗', '💋', '😍'],
      'Hug': ['🤗', '🫂', '❤️', '💕'],
    };
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (ctx) => SafeArea(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Emoji', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...groups.entries.map((en) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(en.key, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textMuted)),
              const SizedBox(height: 4),
              Row(children: en.value.map((e) => Expanded(child: InkWell(
                onTap: () {
                  _chatCtrl.text = '${_chatCtrl.text}$e';
                  _chatCtrl.selection = TextSelection.fromPosition(TextPosition(offset: _chatCtrl.text.length));
                  Navigator.pop(ctx);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.circular(10)),
                  child: Text(e, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24)),
                ),
              ))).toList()),
              const SizedBox(height: 10),
            ])),
      ]),
    )));
  }

  /// More action sheet (v1.7.0): Game, More action, Chat tools.
  void _moreActionSheet(BuildContext context, AppState state) {
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Game', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _moreTile(context, Icons.bolt, 'Blast Bomb', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())); })),
          const SizedBox(width: 8),
          Expanded(child: _moreTile(context, Icons.casino, 'Lucky Wheel', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())); })),
        ]),
        const SizedBox(height: 14),
        const Text('More action', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _moreTile(context, Icons.card_giftcard, 'Lucky Bag', () { Navigator.pop(ctx); _luckyBagSheet(context, state); }),
          _moreTile(context, Icons.emoji_events, 'PK', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const PkFlowScreen())); }),
          _moreTile(context, Icons.casino, 'Guess', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())); }),
          _moreTile(context, Icons.casino_outlined, 'Dice', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())); }),
          _moreTile(context, Icons.confirmation_number, 'Lucky Number', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())); }),
          _moreTile(context, Icons.celebration, 'Activity', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsScreen())); }),
        ]),
        const SizedBox(height: 14),
        const Text('Chat tools', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _moreTile(context, Icons.tune, 'Effects settings', () { Navigator.pop(ctx); _effectsSheet(context, state); })),
          const SizedBox(width: 8),
          Expanded(child: _moreTile(context, Icons.clear_all, 'Clear chat', () { Navigator.pop(ctx); state.clearRoomChat(); showToast(context, 'Chat cleared'); })),
          const SizedBox(width: 8),
          Expanded(child: _moreTile(context, Icons.music_note, 'Sound', () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicScreen())); })),
        ]),
      ]),
    )));
  }

  Widget _moreTile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.5))),
        child: Column(children: [
          Icon(icon, color: AppColors.purple, size: 20),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  /// Effects settings sheet: entrance/gift effect toggles persisted
  /// as AppState roomEffects bools (Gift Message default ON).
  void _effectsSheet(BuildContext context, AppState state) {
    showModalBottomSheet(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) => SafeArea(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Effects settings', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ...['Entrance Effect Sound', 'Entrance Effect Animation', 'Gift Effect', 'Gift Sounds', 'Gift Message', 'Crystal Boom Message'].map((name) => SwitchListTile(
              title: Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              value: state.roomEffects[name] ?? false,
              onChanged: (v) {
                state.setRoomEffect(name, v);
                setSheet(() {});
              },
            )),
      ]),
    ))));
  }

  /// Gift panel (v1.7.0 dark Hoby sheet): bg #211D1A, target
  /// avatar row with numbered badges, tabs Gift / Activity / Lucky /
  /// Relationship / BlindBox / Custom, 4-column dark cards with
  /// generated art (GlossyIcon fallback), Star badge on premium
  /// items, balance pill + count selector + gold Send. 8 per page.
  void _giftPanel(BuildContext context, AppState state, {AppUser? target}) {
    _giftTarget = target ?? state.activeRoom!.owner;
    // QA fix (defect 10): NO gift is pre-selected. The old default
    // ('rose', 10 coins) was not in the visible 'Gift' tab — whose
    // cheapest gift is 12,949 — so Send showed a wrong price.
    // Until the user taps a gift, Send says 'Select a gift' and is
    // disabled; after selection it shows that gift's real price.
    Gift? selected;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF211D1A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        final seated = state.seats.where((s) => s.user != null).map((s) => s.user!).toList();
        final ids = HobyData.giftCategories[_giftCategory] ?? [];
        final pageCount = (ids.length / 8).ceil().clamp(1, 99);
        final page = _giftPage.clamp(0, pageCount - 1);
        final pageIds = ids.skip(page * 8).take(8).toList();
        final gifts = pageIds.map((id) => Seed.gifts.firstWhere((g) => g.id == id, orElse: () => Seed.gifts.first)).toList();
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: const BoxDecoration(color: Color(0xFF211D1A), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 10),
            // Target row: mic "All" pill + "All" pill + seated avatars
            Row(children: [
              _targetPill('All', _giftTarget == null),
              const SizedBox(width: 6),
              _targetPill('Mic All', false),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: seated.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InkWell(
                        onTap: () => setSheet(() => _giftTarget = seated[i]),
                        child: Stack(children: [
                          UserAvatar(user: seated[i], size: 34),
                          Positioned(
                            right: 0, bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                              child: Text('${i + 1}', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Text('Send Gift to ${_giftTarget?.name ?? 'room'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            // Tabs — v1.7.2 (defect 4): the category strip overflows
            // on phone width with no scroll affordance, so the last
            // tab sat cut off at the edge; now a gold scrollbar
            // thumb shows it scrolls. (The floating promo-cards row
            // above the mic row measures ~266px and already fits —
            // no change there; no strip with the QA's labels
            // "Treasure Chest / Check In / Lucky Spin" exists in
            // the room — those names are event banners elsewhere.)
            Theme(
              data: Theme.of(context).copyWith(
                scrollbarTheme: ScrollbarThemeData(
                  thumbColor: WidgetStateProperty.all(AppColors.gold),
                ),
              ),
              child: Scrollbar(
                controller: _giftTabScrollCtrl,
                thumbVisibility: true,
                thickness: 6,
                radius: const Radius.circular(3),
                child: SingleChildScrollView(
                controller: _giftTabScrollCtrl,
                scrollDirection: Axis.horizontal,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Row(children: HobyData.giftCategories.keys.map((cat) {
                final selCat = _giftCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => setSheet(() { _giftCategory = cat; _giftPage = 0; _showBackpack = false; }),
                    child: Column(children: [
                      Text(cat, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: selCat ? AppColors.gold : Colors.white70)),
                      const SizedBox(height: 3),
                      Container(height: 3, width: 30, decoration: BoxDecoration(color: selCat ? AppColors.gold : Colors.transparent, borderRadius: BorderRadius.circular(2))),
                    ]),
                  ),
                );
              }).toList()),
              ),
              ),
            ),
            const SizedBox(height: 12),
            if (_giftCategory == 'BlindBox') ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 8, childAspectRatio: 0.72),
                itemCount: HobyData.blindBoxItems.length,
                itemBuilder: (_, i) {
                  final item = HobyData.blindBoxItems[i];
                  return InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BlindBoxScreen())),
                    child: Container(
                      decoration: BoxDecoration(color: const Color(0xFF2E2823), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.4))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        GlossyIcon(icon: item.icon, size: 40),
                        const SizedBox(height: 4),
                        Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                        Text(item.rarity, style: const TextStyle(color: AppColors.gold, fontSize: 9)),
                      ]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: GoldButton(label: 'Open Blind Box', onPressed: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const BlindBoxScreen())); }),
              ),
            ] else if (_giftCategory == 'Custom' && _showBackpack) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: const Color(0xFF2E2823), borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  const GlossyIcon(icon: Icons.backpack, size: 52, gradient: AppColors.goldGradient, color: AppColors.deepPurple),
                  const SizedBox(height: 8),
                  Text(state.myPocket.isEmpty ? 'Backpack is empty' : state.myPocket.join(', '), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ]),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: GoldButton(label: 'Back to Gifts', onPressed: () => setSheet(() => _showBackpack = false)),
              ),
            ] else ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 8, childAspectRatio: 0.72),
                itemCount: gifts.length,
                itemBuilder: (_, i) {
                  final g = gifts[i];
                  final sel = selected?.id == g.id;
                  return InkWell(
                    onTap: () => setSheet(() => selected = g),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E2823),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? AppColors.gold : Colors.white12, width: sel ? 2 : 1),
                      ),
                      child: Column(children: [
                        // QA fix (defect 9): the art fills the whole top
                        // of the card (cover fit) instead of a small
                        // 52px square in a mostly empty dark card.
                        Expanded(
                          child: Stack(children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                                child: g.imageAsset != null
                                    ? GeneratedImage(asset: g.imageAsset!, width: double.infinity, height: double.infinity, fallbackIcon: giftIcon(g))
                                    : Center(child: GlossyIcon(icon: giftIcon(g), size: 46, gradient: giftGradient(g))),
                              ),
                            ),
                            if (g.isPremium)
                              Positioned(
                                top: 4, right: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(8)),
                                  child: const Text('Star', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                                ),
                              ),
                          ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
                          child: Column(children: [
                            Text(g.name, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, maxLines: 1),
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.monetization_on, size: 11, color: AppColors.gold),
                              const SizedBox(width: 2),
                              Text(fmtMoney(g.coinPrice), style: const TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w700)),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  );
                },
              ),
              if (pageCount > 1) ...[
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(pageCount, (i) => InkWell(
                      onTap: () => setSheet(() => _giftPage = i),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _giftPage == i ? 16 : 7, height: 7,
                        decoration: BoxDecoration(color: _giftPage == i ? AppColors.gold : Colors.white24, borderRadius: BorderRadius.circular(4)),
                      ),
                    ))),
              ],
              if (_giftCategory == 'Custom') ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(label: 'Backpack', icon: Icons.backpack, compact: true, onPressed: () => setSheet(() => _showBackpack = true)),
                ),
              ],
            ],
            const SizedBox(height: 14),
            // Bottom row: balance + count selector + Send
            Row(children: [
              InkWell(
                onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [const Icon(Icons.monetization_on, color: AppColors.gold, size: 16), Text(' ${fmtMoney(state.coins)} +', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5))]),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF2E2823), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
                child: DropdownButton<int>(
                  value: _giftQty,
                  dropdownColor: const Color(0xFF2E2823),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  underline: const SizedBox(),
                  items: [1, 5, 10, 99].map((q) => DropdownMenuItem(value: q, child: Text('x$q'))).toList(),
                  onChanged: (v) => setSheet(() => _giftQty = v ?? 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Opacity(
                  opacity: selected == null ? 0.55 : 1.0,
                  child: GoldButton(
                    label: selected == null
                        ? 'Select a gift'
                        : 'Send · ${fmtMoney(selected!.coinPrice * _giftQty)} coins',
                    onPressed: selected == null
                        ? null
                        : () {
                            final gift = selected!;
                            final err = state.sendGift(gift: gift, receiver: _giftTarget!, quantity: _giftQty);
                            Navigator.pop(ctx);
                            if (err != null) {
                              showToast(context, err);
                            } else {
                              state.roomChat.add(RoomChatMessage(state.currentUser!, 'sent ${gift.name} x$_giftQty to ${_giftTarget!.name}', isSystem: true, isGift: true));
                              if (gift.hasFullAnimation) {
                                setState(() { _animGift = gift; _showAnim = true; });
                                Future.delayed(const Duration(milliseconds: 1600), () { if (mounted) setState(() => _showAnim = false); });
                              }
                              showToast(context, 'Gift sent to ${_giftTarget!.name}');
                            }
                          },
                  ),
                ),
              ),
            ]),
          ]),
        );
      }),
    );
  }

  Widget _targetPill(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: selected ? AppColors.goldGradient : null,
        color: selected ? null : const Color(0xFF2E2823),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Align(alignment: Alignment.center, widthFactor: 1, heightFactor: 1, child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: selected ? AppColors.goldText : Colors.white))),
    );
  }
}
