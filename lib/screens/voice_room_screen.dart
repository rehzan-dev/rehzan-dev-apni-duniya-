import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../data/demo_data.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'wallet_screen.dart';
import 'room_settings_screen.dart';
import 'room_tools_screen.dart';
import 'gift_boxes_screen.dart';
import 'music_screen.dart';
import 'event_detail_screen.dart';
import 'room_rewards_screen.dart';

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
            // Scrollable when the screen is short (small phones / wide
            // viewports) so the bottom action bar is always reachable;
            // fills the height when there is room (chat area expands).
            Positioned.fill(
              child: LayoutBuilder(builder: (ctx, c) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: c.maxHeight),
                      child: IntrinsicHeight(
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
                    Text(room.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 15), overflow: TextOverflow.ellipsis),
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
              // Announcement
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.75), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.6))),
                child: Row(children: [
                  const Icon(Icons.campaign, color: AppColors.goldDark, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(room.announcement, style: const TextStyle(color: AppColors.textDark, fontSize: 11.5), overflow: TextOverflow.ellipsis)),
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
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.75), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.6))),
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
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.6))),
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
              // Chat — fixed height so the box does not dominate the
              // room with mostly empty white space; the welcome and
              // system messages already seeded on entry show here.
              SizedBox(
                height: 200,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withOpacity(0.45))),
                  child: ListView.builder(
                    reverse: false,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    itemCount: state.roomChat.length,
                    itemBuilder: (_, i) {
                      final m = state.roomChat[i];
                      if (m.isSystem) {
                        return Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(m.text, style: const TextStyle(color: AppColors.goldDark, fontSize: 12)));
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: RichText(text: TextSpan(children: [
                          TextSpan(text: '${m.sender.name}: ', style: const TextStyle(color: AppColors.purple, fontWeight: FontWeight.w700, fontSize: 12.5)),
                          TextSpan(text: m.text, style: const TextStyle(color: AppColors.textDark, fontSize: 12.5)),
                        ])),
                      );
                    },
                  ),
                ),
              ),
              // Mic controls (demo Room page): Invite / Mute / Lock /
              // Unmute / Lock All / Unlock All, above the message bar.
              _micControls(context, state, mySeat),
              // Spacer absorbs extra height on tall screens so the
              // bottom bar stays pinned at the bottom.
              const Spacer(),
              // Bottom bar — message input at the very bottom (demo).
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
                  Expanded(
                    child: TextField(
                      controller: _chatCtrl,
                      style: const TextStyle(color: AppColors.textDark),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(color: AppColors.textMuted),
                        filled: true, fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.gold.withOpacity(0.6))),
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
                      child: const Icon(Icons.card_giftcard, color: AppColors.deepPurple, size: 22),
                    ),
                  ),
                ]),
              ),
                        ]),
                      ),
                    ),
                  )),
            ),
            if (_showAnim && _animGift != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Center(child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.4, end: 1.4),
                    duration: const Duration(milliseconds: 900),
                    builder: (_, scale, __) => Transform.scale(scale: scale, child: GlossyIcon(icon: giftIcon(_animGift!), size: 130, gradient: giftGradient(_animGift!))),
                  )),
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
            boxShadow: [BoxShadow(color: AppColors.pink.withOpacity(0.15), blurRadius: 5, offset: const Offset(0, 2))],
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
        ]),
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
  }

  Widget _seatWidget(BuildContext context, AppState state, MicSeat seat) {
    Widget inner;
    if (seat.state == SeatState.locked) {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: AppColors.gold.withOpacity(0.7))), child: const Icon(Icons.lock, color: AppColors.textMuted, size: 20)),
        const SizedBox(height: 3),
        const Text('Locked', style: TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
      ]);
    } else if (seat.state == SeatState.occupied && seat.user != null) {
      final u = seat.user!;
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(children: [
          Container(
            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: seat.speaking ? [const BoxShadow(color: AppColors.gold, blurRadius: 10, spreadRadius: 2)] : []),
            child: UserAvatar(user: u, size: 44, showFrame: u.id == state.activeRoom!.owner.id),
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
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.7), border: Border.all(color: AppColors.gold.withOpacity(0.7))), child: const Icon(Icons.mic_none, color: AppColors.textMuted, size: 20)),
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
                decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 16), Text(' ${state.coins}', style: const TextStyle(fontWeight: FontWeight.w700))]),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 10, crossAxisSpacing: 8, childAspectRatio: 0.72),
            itemCount: Seed.gifts.length,
            itemBuilder: (_, i) {
              final g = Seed.gifts[i];
              final sel = selected.id == g.id;
              return InkWell(
                onTap: () => setSheet(() => selected = g),
                child: Container(
                  decoration: BoxDecoration(color: sel ? AppColors.purple.withOpacity(0.1) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? AppColors.purple : Colors.black12, width: sel ? 2 : 1)),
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
                state.roomChat.add(RoomChatMessage(state.currentUser!, 'sent ${selected.name} x$qty to ${_giftTarget!.name}', isSystem: true));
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
