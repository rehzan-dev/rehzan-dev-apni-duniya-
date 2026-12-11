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
  int _chatTab = 0; // 0 All, 1 Chat, 2 Gifts (Hoby-style chat streams)
  String _giftCategory = 'Gift';
  int _giftPage = 0;
  int _giftQty = 1;
  bool _showBackpack = false;

  @override
  void dispose() {
    _chatCtrl.dispose();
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

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF2A1F1A), Color(0xFF1E1A18)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Stack(children: [
            // v1.7.0 §0.2: room_bg.webp full-bleed (BoxFit.cover) + dark
            // gradient overlay so seats/chat stay readable. If the file
            // is missing, GeneratedImage falls back to a glossy icon
            // and the pastel gradient underneath shows through.
            const Positioned.fill(
              child: GeneratedImage(asset: 'assets/generated/room_bg.webp', fallbackIcon: Icons.music_note),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x59000000), Color(0x8C000000)])),
              ),
            ),
            // Layout (v1.6.0 fix): the room content scrolls inside an
            // Expanded area while the mic controls + message bar stay
            // pinned at the bottom — the input row and gift button are
            // always visible and reachable, never cut off.
            Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: [
              // Header — QA fix (defect 2): title is single-line
              // ellipsis so it never wraps an orphan word onto the ID
              // line; compact icon buttons leave the title room.
              // v1.7.2 (defect 3): title + ID sit on a dark chip with
              // white text — dark text on the dark room background
              // was unreadable.
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
                child: Row(children: [
                  IconButton(icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.deepPurple), tooltip: 'Minimise (room stays live)', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 22, onPressed: () {
                    state.minimiseRoom();
                    Navigator.pop(context);
                  }),
                  UserAvatar(user: room.owner, size: 38, showFrame: true),
                  const SizedBox(width: 8),
                  Expanded(child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(room.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('ID: ${room.id} · Lv:${room.level}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ]),
                  )),
                  IconButton(icon: const Icon(Icons.favorite_border, color: AppColors.pink), tooltip: 'Follow room', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => showToast(context, 'You are now following ${room.name}')),
                  IconButton(icon: const Icon(Icons.share, color: AppColors.deepPurple), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => showToast(context, 'Room link copied')),
                  IconButton(icon: const Icon(Icons.more_horiz, color: AppColors.deepPurple), tooltip: 'Room menu', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => _roomMenuSheet(context, state)),
                  if (state.iAmHost)
                    IconButton(icon: const Icon(Icons.settings, color: AppColors.deepPurple), tooltip: 'Room Settings', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen()))),
                  IconButton(icon: const Icon(Icons.call_end, color: Colors.redAccent), tooltip: 'Leave room', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () async {
                    await state.leaveRoom();
                    if (context.mounted) Navigator.pop(context);
                  }),
                ]),
              ),
              // Room-enter effect (Hoby sign_enter SVGA) — QA fix
              // (defect 5): in-flow compact pill BELOW the header,
              // auto-hides after ~2s, never covers header or seats.
              if (_showEnter)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 3))]),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const SvgaAnim(asset: AnimCatalog.svgaSignEnter, size: 28, fallbackIcon: Icons.auto_awesome, fallbackColor: Colors.white),
                        const SizedBox(width: 8),
                        Flexible(child: Text('Welcome to ${room.name}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13), overflow: TextOverflow.ellipsis)),
                      ]),
                    ),
                  ),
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
              // Trophy chip: room total coins + top seated avatars + online count.
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                    child: Row(children: [
                      const Icon(Icons.emoji_events, color: AppColors.goldDark, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text('${formatCount(room.totalCoins)} coins', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 12.5))),
                      ...state.seats.where((s) => s.user != null).take(6).map((s) => Padding(padding: const EdgeInsets.only(left: 2), child: UserAvatar(user: s.user!, size: 22))),
                      const SizedBox(width: 8),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(10)), child: Text('${room.online} online', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.goldDark))),
                    ]),
                  ),
                ),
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
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, mainAxisSpacing: 6, crossAxisSpacing: 4, childAspectRatio: 0.62),
                  itemCount: state.seats.length,
                  itemBuilder: (_, i) => _seatWidget(context, state, state.seats[i]),
                ),
              ),
              // Right floating column (Hoby): event mini-card, treasure
              // chest with weekly-reward progress, games icon.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 14, 6),
                child: Row(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsScreen())),
                    child: Container(
                      width: 86,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                      child: Column(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: const GeneratedImage(asset: 'assets/generated/banner_chest.webp', width: 74, height: 40, fallbackIcon: Icons.card_giftcard)),
                        const SizedBox(height: 3),
                        const Text('Treasure Week', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomRewardsScreen(room: room))),
                    child: Container(
                      width: 86,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                      child: Column(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: const GeneratedImage(asset: 'assets/generated/chest_art.webp', width: 40, height: 40, fallbackIcon: Icons.card_giftcard)),
                        const SizedBox(height: 3),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (state.roomRewardSpendFor(room.id) / state.roomRewardCurrentTier(room.id).targetCoins).clamp(0.0, 1.0),
                            minHeight: 5,
                            backgroundColor: AppColors.lightPink,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.goldDark),
                          ),
                        ),
                        const Text('Weekly Reward', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesEntryScreen())),
                    child: Container(
                      width: 52,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
                      child: const Column(children: [
                        Icon(Icons.sports_esports, color: AppColors.deepPurple, size: 20),
                        SizedBox(height: 2),
                        Text('Games', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.deepPurple)),
                      ]),
                    ),
                  ),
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
              // QA fix (defect 4): compact icon buttons leave the
              // input real width, so the placeholder fits whole.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
                child: Row(children: [
                  if (mySeat != null)
                    IconButton(
                      icon: Icon(mySeat.muted ? Icons.mic_off : Icons.mic, color: mySeat.muted ? Colors.redAccent : AppColors.goldDark),
                      padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21,
                      onPressed: () => state.toggleSeatMute(mySeat.index),
                    )
                  else
                    IconButton(icon: const Icon(Icons.mic_none, color: AppColors.textMuted), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => showToast(context, 'Tap an empty seat to take the mic')),
                  IconButton(icon: const Icon(Icons.alternate_email, color: AppColors.purple), tooltip: 'Mention someone', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => _mentionPicker(context, state)),
                  Expanded(
                    child: TextField(
                      controller: _chatCtrl,
                      style: const TextStyle(color: AppColors.textDark),
                      decoration: InputDecoration(
                        hintText: 'Type a message…',
                        hintStyle: const TextStyle(color: AppColors.textMuted),
                        filled: true, fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.6))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      ),
                      onSubmitted: (_) => _sendChat(state),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send, color: AppColors.pink), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => _sendChat(state)),
                  IconButton(icon: const Icon(Icons.emoji_emotions_outlined, color: AppColors.goldDark), tooltip: 'Emoji', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => _emojiPickerSheet(context, state)),
                  InkWell(
                    onTap: () => _giftPanel(context, state),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: const BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
                      child: const SvgaAnim(asset: AnimCatalog.svgaRoomGiftIcon, size: 22, fallbackIcon: Icons.card_giftcard, fallbackColor: AppColors.deepPurple),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.grid_view, color: AppColors.deepPurple), tooltip: 'More actions', padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21, onPressed: () => _moreActionSheet(context, state)),
                  IconButton(
                    icon: Badge(isLabelVisible: state.unreadNotifications > 0, label: Text('${state.unreadNotifications}'), child: const Icon(Icons.mail_outline, color: AppColors.deepPurple)),
                    tooltip: 'Messages',
                    padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), iconSize: 21,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
                  ),
                ]),
              ),
            ]),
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
          decoration: const BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: AppColors.deepPurple),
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

  /// QA fix (defects 3 + 6): seat labels sit on a dark chip with
  /// white text, so the occupant's name stays readable on the dark
  /// lantern room background (dark text on dark art was invisible —
  /// Mic 3 showed only the pink heart + points).
  Widget _seatLabel(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(8)),
      child: child,
    );
  }

  Widget _seatWidget(BuildContext context, AppState state, MicSeat seat) {
    Widget inner;
    if (seat.state == SeatState.locked) {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.goldGradient, border: Border.all(color: AppColors.goldDark, width: 1.5)), child: const Icon(Icons.lock, color: AppColors.goldText, size: 20)),
        const SizedBox(height: 3),
        _seatLabel(const Text('Locked', style: TextStyle(color: Colors.white70, fontSize: 9.5))),
      ]);
    } else if (seat.state == SeatState.occupied && seat.user != null) {
      final u = seat.user!;
      final isHost = u.id == state.activeRoom!.owner.id;
      // Mic skin (Hoby-style, v1.6.0): the seat frame takes the
      // selected skin colour; the host keeps the gold frame.
      final skinColor = HobyData.micSkins[state.micSkinIndex].$2;
      // Name is always shown (fallback 'User' if the seed ever
      // leaves it blank) — defect 3.
      final displayName = u.name.trim().isEmpty ? 'User' : u.name.trim().split(' ').first;
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(clipBehavior: Clip.none, children: [
          if (isHost)
            const Positioned(top: -9, left: 0, right: 0, child: Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 14)),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isHost ? AppColors.gold : skinColor, width: 2.5),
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
        _seatLabel(Column(mainAxisSize: MainAxisSize.min, children: [
          Text(displayName, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.favorite, size: 9, color: AppColors.pink),
            const SizedBox(width: 2),
            Text(formatCount(u.points), style: const TextStyle(color: Colors.white70, fontSize: 9)),
          ]),
        ])),
      ]);
    } else {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.7), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))), child: const Icon(Icons.mic_none, color: AppColors.textMuted, size: 20)),
        const SizedBox(height: 3),
        _seatLabel(Text('Mic ${seat.index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 9.5))),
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
      child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: selected ? AppColors.goldText : Colors.white)),
    );
  }
}
