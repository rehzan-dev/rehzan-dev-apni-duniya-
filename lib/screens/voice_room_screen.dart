import 'dart:async';
import 'dart:math' as math;

import 'room_contribution_sheet.dart';
import '../widgets/room_magic.dart';

import 'event_detail_screen.dart';
import '../data/demo_data.dart'
    show roomBackgrounds, roomBackgroundAsset, eventCatalog;
import '../data/hoby_data.dart' show HobyData;
import '../widgets/room_activity.dart';
import '../data/lucky_gifts.dart';
import '../widgets/lucky_combo.dart';
import '../data/event_art.dart';
import '../widgets/regal_motion.dart';
import 'my_pocket_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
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
import '../widgets/games_sheet.dart';
import '../widgets/room_invite_sheet.dart';
import '../services/photo_picker.dart';
import 'exchange_screen.dart';
import 'recharge_center_screen.dart';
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
  bool _micCanScroll = false; // v1.7.2: mic row overflows → chevrons enabled
  bool _micAtStart = true;
  bool _micAtEnd = false;
  bool showingGifts = false;
  // Lucky combo cannon (v2.7.0, test-labelled preview).
  final LuckyCombo _luckyCombo = LuckyCombo();
  LuckySendResult? _luckyResult;
  int _luckySeq = 0;
  (String, String)? _emojiBurst; // (label, asset) v2.8.0
  int _emojiSeq = 0;
  Timer? _emojiTimer, _quietTimer;
  bool _quiet = false;
  String? _emojiSender;
  void _react(AppState state, String label, String asset) {
    final sender = state.currentUser;
    if (sender == null || state.activeRoom == null) return;
    if (!state.seats.any((s) => s.user?.id == sender.id)) {
      showToast(context, 'Take a mic to react');
      return;
    }
    _emojiTimer?.cancel();
    setState(() {
      _emojiBurst = (label, asset);
      _emojiSender = sender.id;
      _emojiSeq++;
      _chatTab = 0;
    });
    _emojiTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _emojiBurst = null);
    });
  }

  Future<void> _quietSettings() async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (ctx) {
        int selected = 10;
        return StatefulBuilder(
          builder: (ctx, update) => AlertDialog(
            title: const Text('Do Not Disturb'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pause room announcement banners on this device.'),
                  for (final n in [5, 10, 20, 30, 60])
                    ListTile(
                      title: Text('$n minutes'),
                      trailing: selected == n
                          ? const Icon(
                              Icons.check_circle,
                              color: AppColors.goldDeep,
                            )
                          : null,
                      onTap: () => update(() => selected = n),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              if (_quiet)
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 0),
                  child: const Text('Turn off'),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, selected),
                child: const Text('Confirm'),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || minutes == null) return;
    _quietTimer?.cancel();
    setState(() => _quiet = minutes > 0);
    if (minutes > 0) {
      _quietTimer = Timer(Duration(minutes: minutes), () {
        if (mounted) setState(() => _quiet = false);
      });
    }
  }

  void _playLucky(GalleryItem item, int qty) {
    final st = context.read<AppState>();
    if (!st.localReviewEnabled) {
      showToast(context, AppState.pending);
      return;
    }
    final combo = _luckyCombo.add(qty, DateTime.now());
    final result = LuckySendResult.simulate(
      giftId: item.id,
      giftName: item.name,
      giftAsset: item.asset,
      price: item.price ?? 0,
      quantity: qty,
      comboCount: combo,
    );
    // Congrats card also lands in room chat, like the client video.
    // Test preview only: balance and ledger are never touched.
    if (result.bestMultiplier != null && st.currentUser != null) {
      st.roomChat.add(
        RoomChatMessage(
          st.currentUser!,
          'Test preview — ${LuckyGifts.congratsText(result.giftName, result.bestMultiplier!, result.price)} (No coins awarded)',
          isGift: true,
          giftAsset: result.giftAsset,
        ),
      );
      st.touchRoom();
    }
    setState(() {
      _luckyResult = result;
      _luckySeq++;
    });
  }

  bool composing = false;
  RoomScene? effect;
  String? subtitle;
  int sequence = 0;
  void play(RoomScene scene, [String? name]) {
    setState(() {
      effect = scene;
      subtitle = name;
      sequence++;
    });
  }

  void compose() {
    setState(() => composing = true);
    _chatFocus.requestFocus();
  }

  void accept(RoomNotice n) {
    final st = context.read<AppState>();
    if (st.activeRoom == null) return;
    if (n.kind == NoticeKind.box &&
        st.roomEffects['Lucky Bag Effects'] == true) {
      play(RoomScene.box, 'Room ${n.roomId}');
    }
    if (n.roomId != st.activeRoom!.id) return;
    if (n.kind == NoticeKind.exit) {
      st.listenersInRoom.remove(n.sender.id);
      st.touchRoom();
      return;
    }
    if (n.kind == NoticeKind.entry) {
      if (n.sender.id == st.currentUser?.id) return;
      st.listenersInRoom[n.sender.id] = n.sender;
      st.roomChat.add(
        RoomChatMessage(
          n.sender,
          '${n.sender.name} Enter the Room',
          isSystem: true,
        ),
      );
      st.touchRoom();
      if (n.sender.vipLevel == 1 && st.roomEffects['Entry Effect'] == true) {
        play(RoomScene.vip, n.sender.name);
      }
    }
    if (n.kind != NoticeKind.gift || n.multiplier != null) return;
    final item = gallery[n.giftId]!;
    if (n.recipient != null && st.roomEffects['Gift Message'] == true) {
      st.roomChat.add(
        RoomChatMessage(
          n.sender,
          '${item.name}  ×${n.count}  to  ${n.recipient!.name}',
          isGift: true,
          giftAsset: item.asset,
        ),
      );
      st.touchRoom();
    }
    if (st.roomEffects['Gift Effect'] == true) {
      if (item.id == 'birthday') {
        play(RoomScene.birthday);
      } else {
        play(RoomScene.gift, item.asset);
      }
    }
  }

  bool _showLuckyBag = false;
  int _luckyBagLevel = 1;
  int _chatTab = 0; // 0 All, 1 Chat, 2 Gifts, 3 Notify (client LEFT design)

  @override
  void dispose() {
    _emojiTimer?.cancel();
    _quietTimer?.cancel();
    _chatCtrl.dispose();
    _chatFocus.dispose();
    _micScrollCtrl.removeListener(_updateMicScrollState);
    _micScrollCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // v1.7.2: keep the mic-row chevrons in sync with the scroll position.
    _micScrollCtrl.addListener(_updateMicScrollState);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _updateMicScrollState(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final st = context.read<AppState>();
      if (st.currentUser?.vipLevel == 1 &&
          st.roomEffects['Entry Effect'] == true &&
          st.entryAnimationDue) {
        play(RoomScene.vip, st.currentUser!.name);
      }
      st.entryAnimationDue = false;
    });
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
    final feed = context.watch<RoomAnnouncements?>();
    final theme = state.roomBgIndex[room.id];
    final seatCount = state.seats.length;

    return Scaffold(
      // Reserve the keyboard inset while composing; compact the mic grid
      // only as needed so the seats and composer remain reachable.
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff141218), Color(0xff060507)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: theme == null
                          ? const [
                              Color(0xff39363f),
                              Color(0xff15151b),
                              Color(0xff27242b),
                              Color(0xff0a090d),
                              Color(0xff17151d),
                            ]
                          : roomBackgrounds[theme].$2,
                    ),
                  ),
                ),
              ),
              if (roomBackgroundAsset(theme ?? 0) != null)
                Positioned.fill(
                  child: Image.asset(
                    roomBackgroundAsset(theme ?? 0)!,
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x380f0008),
                        Color(0x180f0008),
                        Color(0x85210119),
                      ],
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, box) {
                  // Compact the mic grid when the IME reduces available height.
                  final fullH = MediaQuery.sizeOf(context).height;
                  final kbInset = MediaQuery.viewInsetsOf(context).bottom;
                  final compact = fullH < 455 && !composing;
                  final keyboard = composing && kbInset > 0;
                  final keyboardSpace = math.max(0.0, box.maxHeight - kbInset);
                  final idealSeatHeight = math.min(
                    (seatCount / 5).ceil() * 105.0,
                    math.max(
                      90.0,
                      showingGifts
                          ? box.maxHeight * .55 - 107
                          : box.maxHeight * .65 - 100,
                    ),
                  );
                  final seatHeight = keyboard
                      ? math.min(
                          idealSeatHeight,
                          math.max(0.0, keyboardSpace - 192),
                        )
                      : idealSeatHeight;
                  return Padding(
                    // Inset padding only while composing: after send the
                    // keyboard animates down while the bottom bar is
                    // already back — padding then would overflow.
                    padding: EdgeInsets.only(bottom: composing ? kbInset : 0),
                    child: Column(
                      children: [
                        // Header: host DP (gold ring) + name/ID on translucent
                        // white pill; golden circle actions on the right.
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    4,
                                    10,
                                    4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xff2c272c),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: AppColors.goldBorder,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Tooltip(
                                        message: 'Change room DP',
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () async {
                                            final bytes =
                                                await pickPhotoBytes();
                                            if (bytes != null) {
                                              await state.setActiveRoomPhoto(
                                                bytes,
                                              );
                                            }
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.goldBorder,
                                                width: 2,
                                              ),
                                            ),
                                            child: room.photoBytes != null
                                                ? CircleAvatar(
                                                    radius:
                                                        (box.maxWidth < 360
                                                            ? 28
                                                            : 36) /
                                                        2,
                                                    backgroundImage:
                                                        MemoryImage(
                                                          room.photoBytes!,
                                                        ),
                                                  )
                                                : UserAvatar(
                                                    user: room.owner,
                                                    size: box.maxWidth < 360
                                                        ? 28
                                                        : 36,
                                                    showFrame: true,
                                                  ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Tooltip(
                                              message: 'Edit room name',
                                              child: InkWell(
                                                onTap: () => _editRoomName(
                                                  context,
                                                  state,
                                                ),
                                                child: Text(
                                                  room.name,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 14,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              'ID: ${room.id}',
                                              style: const TextStyle(
                                                color: Color(0xfff2d896),
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              _goldCircle(
                                tooltip: state.followedRooms.contains(room.id)
                                    ? 'Unfollow room'
                                    : 'Follow room',
                                onTap: () {
                                  state.toggleRoomFollow(room.id);
                                  showToast(
                                    context,
                                    state.followedRooms.contains(room.id)
                                        ? 'Following ${room.name}'
                                        : 'Unfollowed ${room.name}',
                                  );
                                },
                                child: const AssetIcon(
                                  asset:
                                      'assets/generated/icon_heart_gold.webp',
                                  size: 26,
                                  fallback: Icons.favorite,
                                ),
                              ),
                              const SizedBox(width: 3),
                              _goldCircle(
                                tooltip: 'Share room',
                                onTap: () => showRoomInviteSheet(context),
                                child: const Icon(
                                  Icons.share,
                                  size: 18,
                                  color: Color(0xFF5A3A00),
                                ),
                              ),
                              const SizedBox(width: 3),
                              _goldCircle(
                                tooltip: 'Room menu',
                                onTap: () => _roomMenuSheet(context, state),
                                child: const Icon(
                                  Icons.more_horiz,
                                  size: 18,
                                  color: Color(0xFF5A3A00),
                                ),
                              ),
                              const SizedBox(width: 3),
                              _goldCircle(
                                tooltip: 'Keep or Exit room',
                                onTap: () => _keepExitOverlay(context, state),
                                child: const Icon(
                                  Icons.power_settings_new,
                                  size: 18,
                                  color: Color(0xFFB71C1C),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!compact) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 3,
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => FractionallySizedBox(
                                      heightFactor: .73,
                                      child: RoomContributionScreen(room: room),
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0x9a43152f),
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        const AssetIcon(
                                          asset: 'assets/generated/icon_trophy.webp',
                                          size: 20,
                                          fallback: Icons.emoji_events,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          '${formatCount(room.totalCoins)} coins',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const RoomMembersScreen(),
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      reverse: true,
                                      scrollDirection: Axis.horizontal,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0x9a43152f),
                                          borderRadius: BorderRadius.circular(
                                            22,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            for (final u
                                                in state.roomParticipants.take(
                                                  6,
                                                )) ...[
                                              Tooltip(
                                                message: u.name,
                                                child: UserAvatar(
                                                  user: u,
                                                  size: 22,
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                            ],
                                            const Icon(
                                              Icons.people,
                                              color: gold,
                                              size: 15,
                                            ),
                                            Text(
                                              ' ${state.roomParticipants.length}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: seatHeight,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 9, 10, 0),
                              child: Column(
                                children: [
                                  for (int row = 0; row < seatCount; row += 5)
                                    Expanded(
                                      child: Row(
                                        children: [
                                          for (int i = row; i < row + 5; i++)
                                            Expanded(
                                              child:
                                                  i >= seatCount ||
                                                      room.hiddenSeats.contains(
                                                        i,
                                                      )
                                                  ? const SizedBox.shrink()
                                                  : KeyedSubtree(
                                                      key: ValueKey('seat-$i'),
                                                      child: _seatWidget(
                                                        context,
                                                        state,
                                                        state.seats[i],
                                                      ),
                                                    ),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (!showingGifts) ...[
                          // Chat tabs: All / Chat / Gifts / Notify golden pills.
                          if (!keyboard)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                              child: Row(
                                children: [
                                  _chatTabChip(0, 'All'),
                                  const SizedBox(width: 6),
                                  _chatTabChip(1, 'Chat'),
                                  const SizedBox(width: 6),
                                  _chatTabChip(2, 'Gifts'),
                                  const SizedBox(width: 6),
                                  _chatTabChip(3, 'Notify'),
                                ],
                              ),
                            ),
                          // Chat area with floating Lucky Wheel / chest / gamepad
                          // column over its right side (client LEFT design).
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Builder(
                                    builder: (_) {
                                      final shown = state.roomChat.where((m) {
                                        if (m.emojiAsset != null) return false;
                                        if (_chatTab == 1) {
                                          return !m.isSystem && !m.isGift;
                                        }
                                        if (_chatTab == 2) return m.isGift;
                                        if (_chatTab == 3) {
                                          return m.isSystem && !m.isGift;
                                        }
                                        return true;
                                      }).toList();
                                      if (shown.isEmpty) {
                                        return Align(
                                          alignment: Alignment.topLeft,
                                          child: Container(
                                            margin: const EdgeInsets.fromLTRB(
                                              12,
                                              8,
                                              74,
                                              0,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF3A2410)
                                                  .withValues(alpha: 0.45),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: const Text(
                                              'No messages in this stream yet',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      return ListView.builder(
                                        padding: const EdgeInsets.fromLTRB(
                                          12,
                                          8,
                                          74,
                                          8,
                                        ),
                                        reverse: true,
                                        itemCount: shown.length,
                                        itemBuilder: (_, i) => _chatRow(
                                          state,
                                          shown[shown.length - 1 - i],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                if (!keyboard)
                                  Positioned(
                                    right: 8,
                                    top: 4,
                                    bottom: 4,
                                    child: LayoutBuilder(
                                      builder: (_, railBox) => FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: SizedBox(
                                          height: railBox.maxHeight < 280
                                              ? 280
                                              : railBox.maxHeight,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              _floatCard(
                                                label: 'Lucky',
                                                asset: 'lucky_star_big',
                                                onTap: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        EventDetailScreen(
                                                          event: eventCatalog
                                                              .firstWhere(
                                                                (e) => e.key == 'lucky_star',
                                                              ),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              _floatCard(
                                                label: 'Box',
                                                asset: 'chest_art',
                                                onTap: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        RoomRewardsScreen(
                                                          room: room,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              _floatCard(
                                                label: 'Games',
                                                asset: 'icon_gamepad',
                                                onTap: () =>
                                                    showGamesSheet(context),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          if (composing)
                            TextFieldTapRegion(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  7,
                                  12,
                                  0,
                                ),
                                child: Row(
                                  children: [
                                    _goldCircle(
                                      size: 36,
                                      tooltip: 'Send picture from gallery',
                                      onTap: () async {
                                        final bytes = await pickPhotoBytes();
                                        if (bytes != null) {
                                          state.sendRoomImage(bytes);
                                          _chatFocus.unfocus();
                                          setState(() {
                                            composing = false;
                                            _chatTab = 0;
                                          });
                                        }
                                      },
                                      child: const Icon(
                                        Icons.photo_library,
                                        size: 18,
                                        color: Color(0xFF5A3A00),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: _chatCtrl,
                                        minLines: 1,
                                        maxLines: 3,
                                        textInputAction: TextInputAction.send,
                                        focusNode: _chatFocus,
                                        autofocus: true,
                                        onTapOutside: (_) {
                                          _chatFocus.unfocus();
                                          setState(() => composing = false);
                                        },
                                        style: const TextStyle(
                                          color: Color(0xFF3A2410),
                                          fontSize: 13.5,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Type a message…',
                                          hintStyle: const TextStyle(
                                            color: Color(0xFF9A7A4E),
                                            fontSize: 13,
                                          ),
                                          filled: true,
                                          fillColor: Colors.white.withValues(
                                            alpha: 0.85,
                                          ),
                                          isDense: true,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              22,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.goldBorder,
                                              width: 1.3,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              22,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.goldBorder,
                                              width: 1.3,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              22,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.goldDeep,
                                              width: 1.8,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 9,
                                              ),
                                        ),
                                        onSubmitted: (_) => _sendChat(state),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _goldCircle(
                                      size: 36,
                                      tooltip: 'Send',
                                      onTap: () => _sendChat(state),
                                      child: const Icon(
                                        Icons.send,
                                        size: 17,
                                        color: Color(0xFF5A3A00),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (!compact && !composing)
                            // Golden bottom control bar (client LEFT design): chat,
                            // mute, emoji, BIG gift centre, speaker, mail, menu.
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _bottomBtn(
                                    'assets/generated/room_clean_chat_gold.webp',
                                    Icons.chat_bubble,
                                    'Chat',
                                    compose,
                                  ),
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      _bottomBtn(
                                        'assets/generated/icon_mic_open_gold.webp',
                                        Icons.mic,
                                        mySeat != null && mySeat.muted
                                            ? 'Unmute'
                                            : 'Mute',
                                        () {
                                          if (mySeat != null) {
                                            state.toggleSeatMute(mySeat.index);
                                          } else {
                                            showToast(
                                              context,
                                              'Tap an empty seat to take the mic',
                                            );
                                          }
                                        },
                                      ),
                                      if (mySeat != null && mySeat.muted)
                                        Positioned(
                                          right: -2,
                                          top: -2,
                                          child: Container(
                                            padding: const EdgeInsets.all(3),
                                            decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.mic_off,
                                              size: 11,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  _bottomBtn(
                                    'assets/generated/room_clean_emoji_gold.webp',
                                    Icons.emoji_emotions,
                                    'Emoji',
                                    () => _emojiPickerSheet(context, state),
                                  ),
                                  // BIG centre gift in purple-gold circle.
                                  Tooltip(
                                    message: 'Send gift',
                                    child: InkWell(
                                      onTap: () => _giftPanel(context, state),
                                      customBorder: const CircleBorder(),
                                      child: Container(
                                        width: bottomIconSize,
                                        height: bottomIconSize,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0xFFB388FF),
                                              Color(0xFF7B1FA2),
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.goldBorder,
                                            width: 2.4,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF7B1FA2)
                                                  .withValues(alpha: 0.45),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Center(
                                          child: AssetIcon(
                                            asset: 'assets/generated/room_clean_gift_big.webp',
                                            size: 34,
                                            fallback: Icons.card_giftcard,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _bottomBtn(
                                    'assets/generated/room_clean_speaker_gold.webp',
                                    Icons.volume_up,
                                    'Music',
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const MusicScreen(),
                                      ),
                                    ),
                                  ),
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      _bottomBtn(
                                        'assets/generated/room_clean_mail_gold.webp',
                                        Icons.mail,
                                        'Messages',
                                        () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const MessageCenterScreen(),
                                          ),
                                        ),
                                      ),
                                      if (state.unreadNotifications > 0)
                                        Positioned(
                                          right: -4,
                                          top: -4,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.2,
                                              ),
                                            ),
                                            child: Text(
                                              '${state.unreadNotifications}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  _bottomBtn(
                                    'assets/generated/icon_menu_gold.webp',
                                    Icons.menu,
                                    'More actions',
                                    () => _moreActionSheet(context, state),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              if (feed != null)
                Positioned(
                  top: 58,
                  left: 14,
                  right: 14,
                  child: RoomRibbon(
                    onPause: _quietSettings,
                    feed: feed,
                    roomId: room.id,
                    gifts: !_quiet && state.roomEffects['Gift Message'] == true,
                    lucky:
                        !_quiet &&
                        state.roomEffects['Lucky Play Effects'] == true,
                    onRecord: accept,
                  ),
                ),
              if (effect != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: RoomMagic(
                      key: ValueKey(sequence),
                      scene: effect!,
                      detail: subtitle,
                      onEnd: () {
                        if (mounted) setState(() => effect = null);
                      },
                    ),
                  ),
                ),
              if (_luckyResult != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: LuckyComboOverlay(
                      key: ValueKey(_luckySeq),
                      result: _luckyResult!,
                      senderName: me.name,
                      onEnd: () {
                        if (mounted) setState(() => _luckyResult = null);
                      },
                    ),
                  ),
                ),

              // Lucky-bag effect — level SVGA (staged) + cannon Lottie.
              if (_showLuckyBag)
                Positioned.fill(
                  child: Container(
                    color: Colors.black54,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const LottieAnim(
                            asset: AnimCatalog.lottieCannonHit,
                            size: 170,
                          ),
                          const SizedBox(height: 6),
                          SvgaAnim(
                            asset: [
                              AnimCatalog.svgaLuckyBag1,
                              AnimCatalog.svgaLuckyBag2,
                              AnimCatalog.svgaLuckyBag3,
                              AnimCatalog.svgaLuckyBag4,
                            ][_luckyBagLevel - 1],
                            size: 90,
                            fallbackIcon: Icons.card_giftcard,
                            fallbackColor: AppColors.goldDark,
                          ),
                          Text(
                            'Lucky Bag Lv$_luckyBagLevel sent!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Golden circle action button (header / input row).
  Widget _goldCircle({
    required Widget child,
    required VoidCallback onTap,
    String? tooltip,
    double size = 34,
  }) {
    if (MediaQuery.sizeOf(context).width < 370) size = 28;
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
          boxShadow: [
            BoxShadow(
              color: AppColors.goldBorder.withValues(alpha: 0.4),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip, child: btn);
  }

  /// Golden bottom-bar button using the generated 3D icon art.
  /// v2.8.0 (client): ALL bottom icons the same size.
  double get bottomIconSize =>
      ((MediaQuery.sizeOf(context).width - 28) / 7).clamp(30.0, 46.0);
  Widget _bottomBtn(
    String asset,
    IconData fallback,
    String tooltip,
    VoidCallback onTap,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: bottomIconSize,
          height: bottomIconSize,
          child: AssetIcon(
            asset: asset,
            size: bottomIconSize,
            fallback: fallback,
          ),
        ),
      ),
    );
  }

  Widget _floatCard({
    required String label,
    required String asset,
    required VoidCallback onTap,
  }) => Tooltip(
    message: label,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 66,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x8a2c1020),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldBorder, width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/generated/$asset.webp',
                width: 52,
                height: 52,
                fit: BoxFit.contain,
                semanticLabel: label,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _chatRow(AppState state, RoomChatMessage m) {
    final u = m.sender;
    final self = state.currentUser?.id == u.id;
    final family = self ? state.myFamily?.name : u.familyName;
    final agency = self && state.myAgency != null && u.isAgencyOwner
        ? state.myAgency!.name
        : self && state.joinedAgencyName.isNotEmpty
        ? state.joinedAgencyName
        : u.agencyName;
    final honors = self ? state.profileHonors : u.tags;
    final compact = m.isSystem;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            UserAvatar(user: u, size: 29),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!compact) ...[
                    Text(
                      u.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xffffdb78),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SmallLevelBadge(
                          level: self ? state.wealthLevel : u.wealthLevel,
                          sending: true,
                        ),
                        SmallLevelBadge(
                          level: self ? state.charmLevel : u.charmLevel,
                          sending: false,
                        ),
                        if (family != null && family.isNotEmpty)
                          RoleTagChip(label: family),
                        if (agency.isNotEmpty && agency != '—')
                          RoleTagChip(label: agency)
                        else if (u.isAgencyOwner)
                          const RoleTagChip(label: 'Agency Owner'),
                      ],
                    ),
                    if (honors.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: HonorIcons(honors),
                      ),
                    const SizedBox(height: 5),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: compact
                            ? const [Color(0xe02d2933), Color(0xe01e1c22)]
                            : const [
                                Color(0xff814009),
                                Color(0xff76300c),
                                Color(0xff531a09),
                              ],
                      ),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(14),
                        topLeft: Radius.circular(4),
                        bottomLeft: Radius.circular(14),
                        bottomRight: Radius.circular(14),
                      ),
                      border: Border.all(
                        color: !compact || m.isGift
                            ? const Color(0xffffcf64)
                            : Colors.white24,
                        width: 1.1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (m.giftAsset != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Image.asset(
                              m.giftAsset!,
                              width: 36,
                              height: 36,
                            ),
                          ),
                        if (m.imageBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              m.imageBytes!,
                              width: 130,
                              height: 110,
                              fit: BoxFit.cover,
                            ),
                          )
                        else if (m.emojiAsset != null)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(m.emojiAsset!, width: 64, height: 64),
                              Text(
                                m.emojiLabel ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          )
                        else
                          Flexible(
                            child: _mentionText(m.text, isGift: m.isGift),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mic control row (demo Room page): Invite, my Mute/Unmute, host
  /// Lock All / Unlock All. Uses only the existing AppState seat methods.
  Widget _micControls(BuildContext context, AppState state, MicSeat? mySeat) {
    Widget pill(
      IconData icon,
      String label,
      VoidCallback? onTap, {
      bool rose = false,
    }) {
      return InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            gradient: rose
                ? AppColors.pinkGradient
                : AppColors.goldPillGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: rose ? AppColors.pink : AppColors.goldDeep,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldBorder.withValues(alpha: 0.3),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: rose ? Colors.white : Colors.black),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: rose ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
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
      child: Row(
        children: [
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
                  child: Row(
                    children: [
                      pill(
                        Icons.person_add,
                        'Invite',
                        () => showRoomInviteSheet(context),
                      ),
                      const SizedBox(width: 8),
                      if (mySeat != null)
                        pill(
                          mySeat.muted ? Icons.mic_off : Icons.mic,
                          mySeat.muted ? 'Unmute' : 'Mute',
                          () => state.toggleSeatMute(mySeat.index),
                          rose: mySeat.muted,
                        )
                      else
                        pill(
                          Icons.mic_none,
                          'Mute',
                          () => showToast(
                            context,
                            'Tap an empty seat to take the mic first',
                          ),
                        ),
                      if (state.iAmHost) ...[
                        const SizedBox(width: 8),
                        pill(
                          Icons.lock,
                          'Lock All',
                          () => _lockSeats(state, lock: true),
                        ),
                        const SizedBox(width: 8),
                        pill(
                          Icons.lock_open,
                          'Unlock All',
                          () => _lockSeats(state, lock: false),
                        ),
                      ],
                      // Hoby-style room entries (v1.6.0)
                      const SizedBox(width: 8),
                      pill(
                        Icons.card_giftcard,
                        'Lucky Bag',
                        () => _luckyBagSheet(context, state),
                      ),
                      const SizedBox(width: 8),
                      pill(
                        Icons.redeem,
                        'Red Packet',
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RedPacketScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      pill(
                        Icons.emoji_events,
                        'PK',
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PkFlowScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      pill(
                        Icons.sports_esports,
                        'Games',
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GamesEntryScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      pill(
                        Icons.palette,
                        'Themes',
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RoomThemesScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      pill(
                        Icons.group,
                        'Members',
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RoomMembersScreen(),
                          ),
                        ),
                      ),
                      if (state.iAmHost) ...[
                        const SizedBox(width: 8),
                        pill(
                          Icons.admin_panel_settings,
                          'Manager',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RoomManagerScreen(),
                            ),
                          ),
                          rose: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _micScrollChevron(Icons.chevron_right, 1),
        ],
      ),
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
                final target = (_micScrollCtrl.offset + dir * 220).clamp(
                  0.0,
                  max,
                );
                _micScrollCtrl.animateTo(
                  target,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              },
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            gradient: AppColors.goldPillGradient,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.goldDeep, width: 1.2),
          ),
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
    if (canScroll != _micCanScroll ||
        atStart != _micAtStart ||
        atEnd != _micAtEnd) {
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
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Lucky Bag',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    // Cannon countdown button (Hoby Lottie).
                    LottieAnim(
                      asset: AnimCatalog.lottieCannonButtonDown,
                      size: 52,
                    ),
                  ],
                ),
                const Text(
                  'Drop a coin bag — the room grabs shares from it.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                // Cannon effects (Hoby SVGA, staged) under the sheet header.
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgaAnim(
                      asset: AnimCatalog.svgaCannonFire,
                      size: 36,
                      fallbackIcon: null,
                    ),
                    SizedBox(width: 10),
                    SvgaAnim(
                      asset: AnimCatalog.svgaCannonButtonDown,
                      size: 36,
                      fallbackIcon: null,
                    ),
                    SizedBox(width: 10),
                    SvgaAnim(
                      asset: AnimCatalog.svgaCannonHit1,
                      size: 36,
                      fallbackIcon: null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [1, 2, 3, 4].map((l) {
                    final selected = level == l;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => setSheet(() => level = l),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              gradient: selected
                                  ? [
                                      AppColors.chestGreenGradient,
                                      AppColors.blueGradient,
                                      AppColors.pinkGradient,
                                      AppColors.chestRedGoldGradient,
                                    ][l - 1]
                                  : null,
                              color: selected ? null : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Lv$l',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textDark,
                                  ),
                                ),
                                Text(
                                  fmtMoney(amounts[l - 1]),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.goldDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Receivers: ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: receivers > 1
                          ? () => setSheet(() => receivers--)
                          : null,
                    ),
                    Text(
                      '$receivers',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: receivers < 20
                          ? () => setSheet(() => receivers++)
                          : null,
                    ),
                    const Spacer(),
                    Text(
                      'Each gets ~${fmtMoney(amounts[level - 1] ~/ receivers)} coins',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label:
                        'Send Lucky Bag · ${fmtMoney(amounts[level - 1])} coins',
                    onPressed: () {
                      final err = state.sendLuckyBag(
                        amounts[level - 1],
                        receivers,
                      );
                      Navigator.pop(ctx);
                      if (err == null) {
                        setState(() {
                          _luckyBagLevel = level;
                          _showLuckyBag = true;
                        });
                        Future.delayed(const Duration(milliseconds: 2200), () {
                          if (mounted) setState(() => _showLuckyBag = false);
                        });
                      }
                      showToast(context, err ?? 'Lucky Bag sent to the room!');
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
    _chatFocus.unfocus();
    setState(() {
      composing = false;
      _chatTab = 0;
    });
  }

  Widget _chatTabChip(int index, String label) {
    final selected = _chatTab == index;
    return InkWell(
      onTap: () => setState(() => _chatTab = index),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width < 360 ? 7 : 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.goldPillGradient : null,
          color: selected ? null : Colors.black38,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldDeep, width: 1.3),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.goldBorder.withValues(alpha: 0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: selected ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// @Name mention spans — highlighted on the dark chat pill.
  List<TextSpan> _mentionSpans(String text, {bool isGift = false}) {
    final baseStyle = TextStyle(
      color: isGift ? const Color(0xFFFFE082) : Colors.white,
      fontSize: 12.5,
      fontWeight: isGift ? FontWeight.w800 : FontWeight.w500,
    );
    const mentionStyle = TextStyle(
      color: Color(0xFFFF8FAB),
      fontWeight: FontWeight.w900,
      fontSize: 12.5,
    );
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in RegExp(r'@\w+').allMatches(text)) {
      if (m.start > last) {
        spans.add(
          TextSpan(text: text.substring(last, m.start), style: baseStyle),
        );
      }
      spans.add(TextSpan(text: m.group(0), style: mentionStyle));
      last = m.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    }
    if (spans.isEmpty) spans.add(TextSpan(text: text, style: baseStyle));
    return spans;
  }

  Widget _mentionText(String text, {bool isGift = false}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: 'Barlow'),
        children: _mentionSpans(text, isGift: isGift),
      ),
    );
  }

  /// Dark pill label under each golden chair (No.N / name / Locked).
  Widget _seatLabel(Widget child) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 86),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(9),
      ),
      child: child,
    );
  }

  Widget _chair(AppState state, {bool locked = false}) => Container(
    width: state.seats.length > 20 ? 46 : 58,
    height: state.seats.length > 20 ? 46 : 58,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(
        colors: [Color(0xff332a20), Color(0xff0c0b0d)],
      ),
      border: Border.all(
        color: HobyData.micSkins[state.micSkinIndex].$2,
        width: 1.9,
      ),
    ),
    child: locked
        ? const Icon(Icons.lock_rounded, color: Color(0xffffce46), size: 21)
        : ClipPath(
            clipper: const ThroneClip(),
            child: Image.asset(
              'assets/generated/chair_gold.webp',
              key: const Key('empty-throne'),
              width: state.seats.length > 20 ? 30 : 38,
              height: state.seats.length > 20 ? 32 : 40,
              fit: BoxFit.fill,
            ),
          ),
  );

  Widget _reactionArt(double size) {
    return Semantics(
      label: _emojiBurst!.$1,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('reaction-$_emojiSeq'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 2200),
        builder: (ctx, t, child) {
          final reduced = MediaQuery.disableAnimationsOf(ctx);
          final entrance = Curves.easeOutBack.transform(
            (t / .18).clamp(0.0, 1.0),
          );
          final exit = ((1 - t) / .13).clamp(0.0, 1.0);
          return Opacity(
            opacity: exit,
            child: Transform.translate(
              offset: reduced
                  ? Offset.zero
                  : Offset(0, -3 * math.sin(t * math.pi * 6)),
              child: Transform.scale(
                scale: reduced
                    ? 1
                    : (.55 + .45 * entrance) *
                          (1 + .04 * math.sin(t * math.pi * 8)),
                child: child,
              ),
            ),
          );
        },
        child: Image.asset(
          _emojiBurst!.$2,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _seatWidget(BuildContext context, AppState state, MicSeat seat) {
    Widget inner;
    if (seat.state == SeatState.locked) {
      inner = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _chair(state, locked: true),
          const SizedBox(height: 2),
          _seatLabel(
            const Text(
              'Locked',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
    } else if (seat.state == SeatState.occupied && seat.user != null) {
      final u = seat.user!;
      final sent = u.id == state.currentUser?.id
          ? state.totalCoinsSent
          : u.sentCoins;
      final displayName = u.name.trim().isEmpty ? 'User' : u.name.trim();
      inner = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HobyData.micSkins[state.micSkinIndex].$2,
                    width: 2,
                  ),
                  boxShadow: seat.speaking
                      ? [
                          const BoxShadow(
                            color: AppColors.gold,
                            blurRadius: 12,
                            spreadRadius: 3,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: UserAvatar(
                  user: u,
                  size: state.seats.length > 20 ? 40 : 50,
                  showFrame: false,
                ),
              ),

              Positioned(
                right: 2,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: seat.muted ? Colors.red : AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Icon(
                    seat.muted ? Icons.mic_off : Icons.mic,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
              if (_emojiBurst != null && _emojiSender == u.id)
                Positioned.fill(
                  child: IgnorePointer(child: Center(child: _reactionArt(50))),
                ),
            ],
          ),
          const SizedBox(height: 2),
          _seatLabel(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    displayName,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite,
                      size: 9,
                      color: Color(0xFFFF5C8A),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      sent == null ? '—' : formatCount(sent),
                      style: const TextStyle(
                        color: Color(0xFFFFE082),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      inner = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _chair(state),
          const SizedBox(height: 2),
          _seatLabel(
            Text(
              'No.${seat.index + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
    }
    return InkWell(
      onTap: () => _seatTap(context, state, seat),
      onLongPress: state.iAmHost
          ? () => state.toggleSeatLock(seat.index)
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(width: 70, child: inner),
      ),
    );
  }

  void _seatTap(BuildContext context, AppState state, MicSeat seat) {
    final me = state.currentUser!;
    if (seat.state == SeatState.empty) {
      showModalBottomSheet(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.mic, color: AppColors.purple),
                title: Text('Take seat No.${seat.index + 1}'),
                onTap: () {
                  state.takeSeat(seat.index);
                  Navigator.pop(ctx);
                },
              ),
              if (state.iAmHost)
                ListTile(
                  leading: const Icon(Icons.lock, color: AppColors.purple),
                  title: const Text('Lock this seat'),
                  onTap: () {
                    state.toggleSeatLock(seat.index);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      );
      return;
    }
    if (seat.state == SeatState.locked) {
      if (state.iAmHost) {
        showModalBottomSheet(
          context: context,
          builder: (ctx) => SafeArea(
            child: ListTile(
              leading: const Icon(Icons.lock_open, color: AppColors.purple),
              title: const Text('Unlock this seat'),
              onTap: () {
                state.toggleSeatLock(seat.index);
                Navigator.pop(ctx);
              },
            ),
          ),
        );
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
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: UserAvatar(user: u, size: 40),
              title: Text(
                u.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('ID: ${u.id} · Lv.${u.level}'),
            ),
            ListTile(
              leading: const Icon(Icons.person, color: AppColors.purple),
              title: const Text('Detail'),
              onTap: () {
                Navigator.pop(ctx);
                showUserProfileCard(
                  context,
                  u,
                  onSendGift: () => _giftPanel(context, state, target: u),
                );
              },
            ),
            if (mine)
              ListTile(
                leading: const Icon(Icons.mic_off, color: AppColors.purple),
                title: const Text('Down the mic'),
                onTap: () {
                  state.leaveSeat();
                  Navigator.pop(ctx);
                },
              )
            else if (state.iAmHost)
              ListTile(
                leading: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.orange,
                ),
                title: const Text('Down the mic'),
                onTap: () {
                  state.kickFromSeat(seat.index);
                  Navigator.pop(ctx);
                },
              ),
            ListTile(
              leading: Icon(
                seat.muted ? Icons.mic : Icons.mic_off,
                color: AppColors.purple,
              ),
              title: Text(seat.muted ? 'Unlock the mic' : 'Mute the mic'),
              onTap: () {
                state.toggleSeatMute(seat.index);
                Navigator.pop(ctx);
              },
            ),
            if (!mine) ...[
              ListTile(
                leading: const Icon(
                  Icons.card_giftcard,
                  color: AppColors.purple,
                ),
                title: const Text('Send Gift'),
                onTap: () {
                  Navigator.pop(ctx);
                  _giftPanel(context, state, target: u);
                },
              ),
              ListTile(
                leading: const Icon(Icons.chat, color: AppColors.purple),
                title: const Text('Message'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChatScreen(peer: u)),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add, color: AppColors.purple),
                title: const Text('Follow'),
                onTap: () {
                  Navigator.pop(ctx);
                  showToast(context, 'You are now following ${u.name}');
                },
              ),
            ],
            if (state.iAmHost && !mine)
              ListTile(
                leading: const Icon(Icons.block, color: Colors.red),
                title: const Text('Block from Room'),
                onTap: () {
                  state.blockUserFromRoom(u);
                  Navigator.pop(ctx);
                  showToast(
                    context,
                    '${u.name} blocked — removed from the room',
                  );
                },
              ),
            if (!mine)
              ListTile(
                leading: const Icon(Icons.flag, color: AppColors.textMuted),
                title: const Text('Report User'),
                onTap: () {
                  Navigator.pop(ctx);
                  showToast(context, 'Report submitted to moderation');
                },
              ),
            ListTile(
              leading: const Icon(Icons.close, color: AppColors.textMuted),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  /// Edit room name dialog (tap room name, client 2026-12-30).
  /// ID stays unchanged.
  void _editRoomName(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    final ctrl = TextEditingController(text: room.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit room name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Room name'),
            ),
            const SizedBox(height: 8),
            Text(
              'Room ID: ${room.id} (unchanged)',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          GoldButton(
            label: 'Save',
            compact: true,
            onPressed: () async {
              await state.renameActiveRoom(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  /// Keep vs Exit overlay (client 2026-12-30, Hoby picture): power
  /// button opens two big gold choices. Exit leaves the room. Keep
  /// minimises — leave the room screen, stay in the app, floating
  /// room pill on other screens (tap returns, power leaves).
  void _keepExitOverlay(BuildContext context, AppState state) {
    Widget choice(IconData icon, String label, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                gradient: AppColors.goldPillGradient,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.goldDeep, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldBorder.withValues(alpha: 0.5),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Icon(icon, size: 46, color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Center(
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              choice(Icons.open_in_full, 'Keep', () {
                Navigator.pop(ctx);
                state.minimiseRoom();
                Navigator.pop(context);
              }),
              const SizedBox(height: 34),
              choice(Icons.power_settings_new, 'Exit', () async {
                Navigator.pop(ctx);
                await state.leaveRoom();
                if (context.mounted) Navigator.pop(context);
              }),
            ],
          ),
        ),
      ),
    );
  }

  /// 4-dot room menu (v1.7.0): Settings, Room Reward, Room
  /// Information, Block List, Leave Room.
  void _roomMenuSheet(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                _quiet ? Icons.notifications_off : Icons.notifications_paused,
                color: AppColors.purple,
              ),
              title: Text(_quiet ? 'Do Not Disturb · On' : 'Do Not Disturb'),
              onTap: () {
                Navigator.pop(ctx);
                _quietSettings();
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome, color: AppColors.purple),
              title: const Text('Animation previews'),
              onTap: () {
                Navigator.pop(ctx);
                showMagicMenu(context);
              },
            ),
            if (state.iAmHost)
              ListTile(
                leading: const Icon(Icons.settings, color: AppColors.purple),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RoomSettingsScreen(),
                    ),
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.card_giftcard, color: AppColors.purple),
              title: const Text('Room Reward'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RoomRewardsScreen(room: room),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: AppColors.purple),
              title: const Text('Room Information'),
              onTap: () {
                Navigator.pop(ctx);
                _roomInfoPopup(context, state, room);
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: AppColors.purple),
              title: const Text('Block List'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RoomManagerScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.call_end, color: Colors.redAccent),
              title: const Text('Leave Room'),
              onTap: () async {
                Navigator.pop(ctx);
                await state.leaveRoom();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Room Information popup: ID, Level, progress, announcement,
  /// Honor Wall, gold Settings button.
  void _roomInfoPopup(BuildContext context, AppState state, Room room) {
    final spend = state.roomRewardSpendFor(room.id);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                room.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Room ID: ${room.id}',
                style: const TextStyle(fontSize: 13.5),
              ),
              Text(
                'Level: Lv:${room.level}',
                style: const TextStyle(fontSize: 13.5),
              ),
              Text(
                'Progress: ${fmtMoney(spend)} / ${fmtMoney(state.roomRewardCurrentTier(room.id).targetCoins)} this week',
                style: const TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 6),
              Text(
                'Announcement: ${room.announcement}',
                style: const TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.emoji_events, color: AppColors.goldDark, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Honor Wall',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.iAmHost)
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: 'Settings',
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RoomSettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Emoji panel (client 2026-12-30): small panel, 2 lines visible,
  /// ONLY the first Hoby category — 34 named emojis, exact labels and
  /// order. Tap sends the emoji message + animation in the room.
  void _emojiPickerSheet(BuildContext context, AppState state) {
    const perPage = 10; // 5 columns x 2 lines
    final pages = (HobyData.roomEmojis.length / perPage).ceil();
    int selectedPage = 0;
    showModalBottomSheet(
      barrierColor: Colors.transparent,
      context: context,
      backgroundColor: const Color(0xff241a26),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => SafeArea(
          child: SizedBox(
            height: math.min(212.0, MediaQuery.sizeOf(ctx).height * .38),
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    itemCount: pages,
                    onPageChanged: (page) => refresh(() => selectedPage = page),
                    itemBuilder: (_, page) => Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
                      child: Column(
                        children: [
                          for (int row = 0; row < 2; row++)
                            Expanded(
                              child: Row(
                                children: [
                                  for (int col = 0; col < 5; col++)
                                    Expanded(
                                      child: Builder(
                                        builder: (_) {
                                          final i =
                                              page * perPage + row * 5 + col;
                                          if (i >= HobyData.roomEmojis.length) {
                                            return const SizedBox.shrink();
                                          }
                                          final (label, asset) =
                                              HobyData.roomEmojis[i];
                                          return InkWell(
                                            key: ValueKey('emoji-$label'),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            onTap: () {
                                              _react(state, label, asset);
                                            },
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Image.asset(
                                                  asset,
                                                  width: 40,
                                                  height: 40,
                                                ),
                                                Text(
                                                  label,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < pages; i++)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          decoration: BoxDecoration(
                            color: selectedPage == i
                                ? AppColors.goldBorder
                                : Colors.white30,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// More action sheet (v1.7.0): Game, More action, Chat tools.
  void _moreActionSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListenableBuilder(
                listenable: state,
                builder: (_, __) => _micControls(
                  context,
                  state,
                  state.seats
                      .where((s) => s.user?.id == state.currentUser?.id)
                      .firstOrNull,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Game',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _moreTile(context, Icons.bolt, 'Blast Bomb', () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GamesEntryScreen(),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _moreTile(context, Icons.casino, 'Lucky Star', () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(
                            event: eventCatalog.firstWhere(
                              (e) => e.key == 'lucky_star',
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'More action',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _moreTile(context, Icons.card_giftcard, 'Lucky Bag', () {
                    Navigator.pop(ctx);
                    _luckyBagSheet(context, state);
                  }),
                  _moreTile(context, Icons.emoji_events, 'PK', () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PkFlowScreen()),
                    );
                  }),
                  _moreTile(context, Icons.casino, 'Guess', () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GamesEntryScreen(),
                      ),
                    );
                  }),
                  _moreTile(context, Icons.casino_outlined, 'Dice', () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GamesEntryScreen(),
                      ),
                    );
                  }),
                  _moreTile(
                    context,
                    Icons.confirmation_number,
                    'Lucky Number',
                    () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GamesEntryScreen(),
                        ),
                      );
                    },
                  ),
                  _moreTile(context, Icons.celebration, 'Activity', () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EventsScreen()),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Chat tools',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _moreTile(
                      context,
                      Icons.tune,
                      'Effects settings',
                      () {
                        Navigator.pop(ctx);
                        _effectsSheet(context, state);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _moreTile(
                      context,
                      Icons.clear_all,
                      'Clear chat',
                      () {
                        Navigator.pop(ctx);
                        state.clearRoomChat();
                        showToast(context, 'Chat cleared');
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _moreTile(context, Icons.music_note, 'Sound', () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MusicScreen()),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreTile(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.bgSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.purple, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Effects settings sheet: entrance/gift effect toggles persisted
  /// as AppState roomEffects bools (Gift Message default ON).
  void _effectsSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Effects settings',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...[
                  'Entrance Effect Sound',
                  'Entrance Effect Animation',
                  'Gift Effect',
                  'Gift Sounds',
                  'Gift Message',
                  'Crystal Boom Message',
                ].map(
                  (name) => SwitchListTile(
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: state.roomEffects[name] ?? false,
                    onChanged: (v) {
                      state.setRoomEffect(name, v);
                      setSheet(() {});
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _giftPanel(
    BuildContext context,
    AppState state, {
    AppUser? target,
  }) async {
    final view = MediaQuery.of(context);
    final capacity = view.size.height - view.viewPadding.vertical;
    setState(() => showingGifts = true);
    await showModalBottomSheet<void>(
      barrierColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: ink,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => GiftGallery(
        target: target ?? state.activeRoom?.owner,
        roomHeight: capacity,
        onLuckySend: _playLucky,
      ),
    );
    if (mounted) setState(() => showingGifts = false);
  }
}

class GiftGallery extends StatefulWidget {
  final AppUser? target;
  final double? roomHeight;

  /// Lucky tab send (test-labelled combo preview) when no live
  /// gift service is connected.
  final void Function(GalleryItem item, int quantity)? onLuckySend;
  const GiftGallery({
    super.key,
    this.target,
    this.roomHeight,
    this.onLuckySend,
  });
  @override
  State<GiftGallery> createState() => _GiftGalleryState();
}

class _GiftGalleryState extends State<GiftGallery> {
  String group = 'Gift', query = '';
  // v2.8.0 receiver select: mic number + DP only, yellow circle when
  // selected, All selects everyone, manual multi-select. No name and
  // no "sending" label in the selector (client 2026-12-30).
  late final Set<String> selectedReceivers = {
    if (widget.target != null) widget.target!.id,
  };
  GalleryItem? chosen;
  int qty = 1;
  void chooseGroup(String name) => setState(() {
    page = 0;
    group = name;
    chosen = null;
    qty = 1;
    query = '';
  });
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final media = MediaQuery.of(context);
    final bottom = media.viewInsets.bottom;
    final available =
        widget.roomHeight ?? (media.size.height - media.viewPadding.vertical);
    final compact = bottom > 0;
    final h = compact
        ? (available - bottom).clamp(110.0, 400.0)
        : (available * .45).clamp(150.0, 490.0);
    final ids = giftGroups[group]!
        .where(
          (id) =>
              query.isEmpty ||
              gallery[id]!.name.toLowerCase().contains(query) ||
              id == 'flag_$query',
        )
        .toList();
    final pages = (ids.length / 8).ceil();
    final g = chosen;
    final room = state.activeRoom;
    final connected = context.watch<RoomGiftRequests?>() != null;
    void preview(GalleryItem item) {
      if (item.id == 'birthday') {
        previewMagic(context, RoomScene.birthday);
      } else {
        previewArt(context, item.name, item.asset);
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: h,
          key: const Key('gift-panel'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                if (!compact)
                  SizedBox(
                    height: h < 255 ? 38 : 42,
                    child: Row(
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (_) {
                              final seated = state.seats
                                  .where((seat) => seat.user != null)
                                  .toList();
                              final allSelected =
                                  seated.isNotEmpty &&
                                  seated.every(
                                    (seat) => selectedReceivers.contains(
                                      seat.user!.id,
                                    ),
                                  );
                              Widget chip({
                                required String label,
                                required bool selected,
                                required VoidCallback onTap,
                                AppUser? user,
                              }) {
                                return GestureDetector(
                                  onTap: onTap,
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: selected
                                            ? const Color(0xffffd400)
                                            : const Color(0xff59414d),
                                        width: selected ? 2.4 : 1.2,
                                      ),
                                      color: selected
                                          ? const Color(0x33ffd400)
                                          : ink,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (user != null) ...[
                                          UserAvatar(user: user, size: 26),
                                          const SizedBox(width: 4),
                                        ],
                                        Text(
                                          label,
                                          style: TextStyle(
                                            color: selected
                                                ? const Color(0xffffd400)
                                                : pearl,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    chip(
                                      label: 'All',
                                      selected: allSelected,
                                      onTap: () => setState(() {
                                        if (allSelected) {
                                          selectedReceivers.clear();
                                        } else {
                                          selectedReceivers
                                            ..clear()
                                            ..addAll(
                                              seated.map(
                                                (seat) => seat.user!.id,
                                              ),
                                            );
                                        }
                                      }),
                                    ),
                                    for (final seat in seated)
                                      chip(
                                        label: '${seat.index + 1}',
                                        user: seat.user,
                                        selected: selectedReceivers.contains(
                                          seat.user!.id,
                                        ),
                                        onTap: () => setState(() {
                                          if (!selectedReceivers.remove(
                                            seat.user!.id,
                                          )) {
                                            selectedReceivers.add(
                                              seat.user!.id,
                                            );
                                          }
                                        }),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'My Pocket',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyPocketScreen(),
                            ),
                          ),
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                            color: gold,
                            size: 18,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(Icons.close, color: pearl, size: 18),
                        ),
                      ],
                    ),
                  ),
                if (!compact)
                  SizedBox(
                    height: h < 255 ? 27 : 30,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final name in giftGroups.keys)
                            InkWell(
                              onTap: () => chooseGroup(name),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      width: 2,
                                      color: name == group
                                          ? gold
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: name == group
                                        ? gold
                                        : const Color(0xffd2bdca),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (!compact && group == 'Lucky')
                  Container(
                    margin: const EdgeInsets.only(top: 4, bottom: 2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff4a148c), Color(0xff7b1fa2)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: gold),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(art('icon_coins'), width: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${LuckyGifts.poolHeadline} · ${numberText(LuckyGifts.samplePoolCoins)}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xffffe27a),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xffffd94d),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Text(
                                'TEST',
                                style: TextStyle(
                                  color: Color(0xff4a2c00),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          '${LuckyGifts.disclaimer}\n${LuckyGifts.testLabel}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xffe1bee7),
                            fontSize: 9.5,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (group == 'Country')
                  SizedBox(
                    height: 36,
                    child: TextField(
                      style: const TextStyle(color: ink, fontSize: 13),
                      decoration: const InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: pearl,
                        hintText: 'Search countries',
                        prefixIcon: Icon(Icons.search, size: 16),
                        contentPadding: EdgeInsets.symmetric(vertical: 6),
                      ),
                      onChanged: (v) => setState(() {
                        query = v.trim().toLowerCase();
                        chosen = null;
                        page = 0;
                      }),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ids.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching countries',
                              style: TextStyle(color: pearl),
                            ),
                          )
                        : PageView.builder(
                            key: ValueKey((group, query)),
                            itemCount: pages,
                            onPageChanged: (i) => setState(() => page = i),
                            itemBuilder: (ctx, p) => Column(
                              children: [
                                for (int row = 0; row < 2; row++)
                                  Expanded(
                                    child: Row(
                                      children: [
                                        for (
                                          int i = p * 8 + row * 4;
                                          i < p * 8 + row * 4 + 4;
                                          i++
                                        )
                                          Expanded(
                                            child: i >= ids.length
                                                ? const SizedBox.shrink()
                                                : Builder(
                                                    builder: (ctx) {
                                                      final item =
                                                          gallery[ids[i]]!;
                                                      final selected =
                                                          g == item;
                                                      return Semantics(
                                                        selected: selected,
                                                        button: true,
                                                        child: InkWell(
                                                          key: ValueKey(
                                                            'tile-${item.id}',
                                                          ),
                                                          onTap: () {
                                                            FocusScope.of(
                                                              context,
                                                            ).unfocus();
                                                            if (selected ||
                                                                group ==
                                                                    'BlindBox') {
                                                              preview(item);
                                                            } else {
                                                              setState(
                                                                () => chosen =
                                                                    item,
                                                              );
                                                            }
                                                          },
                                                          onLongPress: () =>
                                                              preview(item),
                                                          child: AnimatedContainer(
                                                            duration:
                                                                const Duration(
                                                                  milliseconds:
                                                                      160,
                                                                ),
                                                            margin:
                                                                const EdgeInsets.all(
                                                                  2,
                                                                ),
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  2,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color: selected
                                                                  ? const Color(
                                                                      0xff54313c,
                                                                    )
                                                                  : const Color(
                                                                      0xff30232c,
                                                                    ),
                                                              border: Border.all(
                                                                color: selected
                                                                    ? gold
                                                                    : const Color(
                                                                        0xff59414d,
                                                                      ),
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    11,
                                                                  ),
                                                            ),
                                                            child: LayoutBuilder(
                                                              builder: (ctx, box) => Column(
                                                                children: [
                                                                  Expanded(
                                                                    child: Stack(
                                                                      fit: StackFit
                                                                          .expand,
                                                                      children: [
                                                                        ClipRRect(
                                                                          borderRadius:
                                                                              BorderRadius.circular(
                                                                                8,
                                                                              ),
                                                                          child:
                                                                              selected
                                                                              ? RegalMotion(item.asset)
                                                                              : Image.asset(item.asset, fit: BoxFit.contain),
                                                                        ),
                                                                        if (item.star &&
                                                                            box.maxHeight >
                                                                                67)
                                                                          const Positioned(
                                                                            right:
                                                                                0,
                                                                            top:
                                                                                0,
                                                                            child: Icon(
                                                                              Icons.star_rounded,
                                                                              color: gold,
                                                                              size: 14,
                                                                            ),
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  if (box.maxHeight >
                                                                      29)
                                                                    FittedBox(
                                                                      fit: BoxFit
                                                                          .scaleDown,
                                                                      child: Text(
                                                                        item.name,
                                                                        style: const TextStyle(
                                                                          color:
                                                                              pearl,
                                                                          fontSize:
                                                                              11,
                                                                          height:
                                                                              1.1,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  if (box.maxHeight >
                                                                      20)
                                                                    FittedBox(
                                                                      fit: BoxFit
                                                                          .scaleDown,
                                                                      child: Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        children: [
                                                                          if (item.price !=
                                                                              null)
                                                                            Image.asset(
                                                                              art(
                                                                                'icon_coins',
                                                                              ),
                                                                              width: 13,
                                                                            ),
                                                                          Text(
                                                                            item.price == null
                                                                                ? 'Pending'
                                                                                : ' ${numberText(item.price!)}',
                                                                            style: const TextStyle(
                                                                              fontWeight: FontWeight.bold,
                                                                              color: gold,
                                                                              fontSize: 11,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                  ),
                ),
                if (!compact)
                  SizedBox(
                    height: h < 300 && group == 'Country'
                        ? 0
                        : h < 300
                        ? 10
                        : 14,
                    child: Center(
                      child: pages <= 1
                          ? null
                          : Text(
                              '${page + 1} / $pages',
                              style: const TextStyle(color: gold, fontSize: 10),
                            ),
                    ),
                  ),
                if (!compact && group == 'BlindBox')
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BlindBoxScreen()),
                    ),
                    child: const Text(
                      'BlindBox collection',
                      style: TextStyle(color: gold),
                    ),
                  ),
                if (!compact && group != 'BlindBox') ...[
                  SizedBox(
                    height: h < 300 ? 36 : 42,
                    child: Row(
                      children: [
                        Image.asset(art('icon_coins'), width: 22, height: 22),
                        const SizedBox(width: 4),
                        Text(
                          numberText(state.coins),
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Exchange / Diamond / Recharge',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _coinsPlusSheet(context),
                          icon: const Icon(
                            Icons.add_circle,
                            color: gold,
                            size: 22,
                          ),
                        ),
                        DropdownButton<int>(
                          dropdownColor: ink,
                          value: qty,
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final n in HobyData.giftQuantities)
                              DropdownMenuItem(
                                value: n,
                                child: Text(
                                  '$n',
                                  style: const TextStyle(color: pearl),
                                ),
                              ),
                          ],
                          onChanged: (n) => setState(() => qty = n ?? 1),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: ink,
                              disabledBackgroundColor: const Color(0xff513641),
                              disabledForegroundColor: pearl,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            onPressed: g == null
                                ? null
                                : () async {
                                    if (room == null || g.price == null) {
                                      preview(g);
                                      return;
                                    }
                                    final gateway = context
                                        .read<RoomGiftRequests?>();
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    Navigator.pop(context);
                                    if (gateway == null &&
                                        group == 'Lucky' &&
                                        widget.onLuckySend != null) {
                                      // Combo cannon test preview; no
                                      // coins deducted or won.
                                      widget.onLuckySend!(g, qty);
                                      return;
                                    }
                                    if (gateway == null) {
                                      messenger.showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Sending pending verification. No coins deducted.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    try {
                                      await gateway.request(
                                        roomId: room.id,
                                        giftId: g.id,
                                        quantity: qty,
                                        target: selectedReceivers.isEmpty
                                            ? 'All'
                                            : selectedReceivers.first,
                                      );
                                    } catch (_) {
                                      if (messenger.mounted) {
                                        messenger.showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Delivery unconfirmed. Check your gift history before retrying.',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                g == null
                                    ? 'Select a gift'
                                    : g.price == null
                                    ? 'Preview'
                                    : '${room == null ? "Preview" : "Send"} · ${numberText(g.price! * qty)}',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: h < 300 ? 14 : 19,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        connected ? 'Tap the selected gift to preview' : 'Sending pending verification. No coins deducted.',
                        style: const TextStyle(
                          color: Color(0xffe3cbd2),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Coins "+" (client 2026-12-30): exchange / diamond / recharge box.
  void _coinsPlusSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.swap_horiz, color: AppColors.purple),
              title: const Text('Exchange'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExchangeScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.diamond, color: AppColors.purple),
              title: const Text('Diamond'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WalletScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: AppColors.purple,
              ),
              title: const Text('Recharge'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RechargeCenterScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  int page = 0;
}
