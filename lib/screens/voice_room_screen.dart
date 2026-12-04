import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../data/demo_data.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'chat_screen.dart';
import 'wallet_screen.dart';
import 'room_settings_screen.dart';
import 'room_tools_screen.dart';
import 'gift_boxes_screen.dart';
import 'music_screen.dart';
import 'event_detail_screen.dart';

/// Voice Room matched to 07-voice-room.webp + 08-gift-panel.webp:
/// ornate gold-framed host stage, gold-ringed mic seats & golden padlock locked seats,
/// dark cosmic gold-bordered live chat feed, glossy circular bottom controls,
/// and the vibrant pink/gold Send Gift panel.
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
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) {
      return const Scaffold(body: Center(child: Text('No active room', style: TextStyle(color: Colors.white))));
    }
    final me = state.currentUser!;
    final mySeat = state.seats.where((s) => s.user?.id == me.id).firstOrNull;
    final bg = roomBackgrounds[state.roomBgIndex[room.id] ?? 0].$2;

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        gradient: LinearGradient(
          colors: bg.length >= 2 ? [bg.first, bg.last, AppColors.midnightIndigo] : const [Color(0xFFE9108C), Color(0xFF4A148C), Color(0xFF130B3D)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        child: SafeArea(
          child: Stack(children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (ctx, c) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(children: [
                        // Top bar matching 07-voice-room.webp
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                          child: Row(children: [
                            InkWell(
                              onTap: () {
                                state.minimiseRoom();
                                Navigator.pop(context);
                              },
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.cardGlassGradient,
                                  border: Border.all(color: AppColors.gold, width: 1.3),
                                ),
                                child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.goldLight, size: 22),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const AdCrownLogo(size: 32, showCrown: false),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Flexible(
                                    child: Text(room.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14.5)),
                                  ),
                                  const SizedBox(width: 6),
                                  const LiveBadge(),
                                ]),
                                Text('Host: ${room.owner.name} · Online: ${room.online} · ${room.seatCount} mics',
                                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.goldLight, fontSize: 10.5, fontWeight: FontWeight.w600)),
                              ]),
                            ),
                            IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.share_rounded, color: AppColors.goldLight, size: 20), onPressed: () => showToast(context, 'Room link copied')),
                            if (state.iAmHost)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.settings_rounded, color: AppColors.goldLight, size: 20),
                                tooltip: 'Room Settings',
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomSettingsScreen())),
                              ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.call_end_rounded, color: AppColors.danger, size: 22),
                              tooltip: 'Leave room',
                              onPressed: () async {
                                await state.leaveRoom();
                                if (context.mounted) Navigator.pop(context);
                              },
                            ),
                          ]),
                        ),
                        // Featured Host Crest Seat matching 07-voice-room.webp
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.cardGlassGradient,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: AppColors.gold, width: 1.4),
                                  ),
                                  child: Row(children: [
                                    UserAvatar(user: room.owner, size: 42, showFrame: true),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Row(children: [
                                          const Icon(Icons.workspace_premium, color: AppColors.goldBright, size: 15),
                                          const SizedBox(width: 4),
                                          Flexible(child: Text('${room.owner.name} (Host)', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 13))),
                                        ]),
                                        Text(room.announcement, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                                      ]),
                                    ),
                                  ]),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Mic seats grid matching 07-voice-room.webp
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 6,
                              childAspectRatio: 0.76,
                            ),
                            itemCount: state.seats.length,
                            itemBuilder: (_, i) => _seatWidget(context, state, state.seats[i]),
                          ),
                        ),
                        // Gold-bordered Live Chat panel matching 07-voice-room.webp
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                            decoration: BoxDecoration(
                              gradient: AppColors.cardGlassGradient,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.4),
                            ),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(10),
                              itemCount: state.roomChat.length,
                              itemBuilder: (_, i) {
                                final m = state.roomChat[i];
                                if (m.isSystem) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 3),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                                      child: Text(m.text, style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5, fontWeight: FontWeight.w700)),
                                    ),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 3),
                                  child: RichText(
                                    text: TextSpan(children: [
                                      TextSpan(text: '${m.sender.name}: ', style: const TextStyle(color: AppColors.goldBright, fontWeight: FontWeight.w800, fontSize: 12.5)),
                                      TextSpan(text: m.text, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                                    ]),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        // Bottom controls matching 07-voice-room.webp (Mic / Chat / Music / Tools / Gift)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                          child: Row(children: [
                            InkWell(
                              onTap: mySeat != null
                                  ? () => state.toggleSeatMute(mySeat.index)
                                  : () => showToast(context, 'Tap an empty seat to take the mic'),
                              child: GlossyIcon(
                                icon: mySeat == null ? Icons.mic_none_rounded : (mySeat.muted ? Icons.mic_off_rounded : Icons.mic_rounded),
                                size: 42,
                                gradient: mySeat != null && mySeat.muted ? AppColors.pinkGradient : AppColors.blueGradient,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _chatCtrl,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'Say something...',
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                  suffixIcon: IconButton(icon: const Icon(Icons.send_rounded, color: AppColors.goldBright, size: 19), onPressed: () => _sendChat(state)),
                                ),
                                onSubmitted: (_) => _sendChat(state),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicScreen())),
                              child: const GlossyIcon(icon: Icons.music_note_rounded, size: 38, gradient: AppColors.purpleGradient),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomToolsScreen())),
                              child: const GlossyIcon(icon: Icons.apps_rounded, size: 38, gradient: AppColors.cardBlueGradient),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _giftPanel(context, state),
                              child: const GlossyIcon(icon: Icons.card_giftcard_rounded, size: 44, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            // Floating Weekly Event + Coins chest
            Positioned(
              right: 10,
              bottom: 112,
              child: Column(children: [
                InkWell(
                  onTap: () {
                    final def = eventCatalog.firstWhere((x) => x.key == 'weekly_star');
                    Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: def)));
                  },
                  child: Container(
                    width: 60,
                    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.goldLight, width: 1.3),
                      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6)],
                    ),
                    child: const Column(children: [
                      Icon(Icons.emoji_events_rounded, color: AppColors.textOnGold, size: 18),
                      SizedBox(height: 2),
                      Text('WEEKLY', textAlign: TextAlign.center, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: AppColors.textOnGold)),
                      Text('Join', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.textOnGold)),
                    ]),
                  ),
                ),
                if (state.roomRewardEnabled[room.id] ?? true) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => showToast(context, 'Room Reward — official weekend reward only. Coins sent by Apni Duniya appear here.'),
                    child: Container(
                      width: 60,
                      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardMagentaGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.goldLight, width: 1.3),
                      ),
                      child: const Column(children: [
                        Icon(Icons.monetization_on_rounded, color: AppColors.goldBright, size: 18),
                        SizedBox(height: 2),
                        Text('COINS', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Colors.white)),
                      ]),
                    ),
                  ),
                ],
              ]),
            ),
            if (_showAnim && _animGift != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1.4),
                      duration: const Duration(milliseconds: 900),
                      builder: (_, scale, __) => Transform.scale(scale: scale, child: GlossyIcon(icon: giftIcon(_animGift!), size: 130, gradient: giftGradient(_animGift!))),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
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
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.deepPurple.withOpacity(0.85),
            border: Border.all(color: AppColors.gold, width: 2),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5)],
          ),
          child: const Icon(Icons.lock_rounded, color: AppColors.goldBright, size: 22),
        ),
        const SizedBox(height: 3),
        const Text('Locked', style: TextStyle(color: AppColors.goldLight, fontSize: 9.5, fontWeight: FontWeight.w600)),
      ]);
    } else if (seat.state == SeatState.occupied && seat.user != null) {
      final u = seat.user!;
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: seat.speaking ? [BoxShadow(color: AppColors.goldBright.withOpacity(0.85), blurRadius: 12, spreadRadius: 2)] : [],
            ),
            child: UserAvatar(user: u, size: 46, showFrame: true),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                color: seat.muted ? AppColors.danger : AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Icon(seat.muted ? Icons.mic_off : Icons.mic, size: 10, color: Colors.white),
            ),
          ),
        ]),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8)),
          child: Text(u.name.split(' ').first, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700)),
        ),
      ]);
    } else {
      inner = Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.cardGlassGradient,
            border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.6),
          ),
          child: const Icon(Icons.mic_none_rounded, color: AppColors.goldLight, size: 20),
        ),
        const SizedBox(height: 3),
        Text('Mic ${seat.index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 9.5)),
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
      showModalBottomSheet(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(leading: const Icon(Icons.mic, color: AppColors.goldBright), title: Text('Take Mic ${seat.index + 1}', style: const TextStyle(color: Colors.white)), onTap: () { state.takeSeat(seat.index); Navigator.pop(ctx); }),
            if (state.iAmHost)
              ListTile(leading: const Icon(Icons.lock, color: AppColors.goldBright), title: const Text('Lock this seat', style: TextStyle(color: Colors.white)), onTap: () { state.toggleSeatLock(seat.index); Navigator.pop(ctx); }),
          ]),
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
              leading: const Icon(Icons.lock_open, color: AppColors.goldBright),
              title: const Text('Unlock this seat', style: TextStyle(color: Colors.white)),
              onTap: () { state.toggleSeatLock(seat.index); Navigator.pop(ctx); },
            ),
          ),
        );
      } else {
        showToast(context, 'This seat is locked by the host');
      }
      return;
    }
    final u = seat.user!;
    final mine = u.id == me.id;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: UserAvatar(user: u, size: 42, showFrame: true), title: Text(u.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)), subtitle: Text('ID: ${u.id} · Lv.${u.level}', style: const TextStyle(color: AppColors.goldLight))),
          if (!mine) ...[
            ListTile(leading: const Icon(Icons.card_giftcard, color: AppColors.goldBright), title: const Text('Send Gift', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); _giftPanel(context, state, target: u); }),
            ListTile(leading: const Icon(Icons.chat, color: AppColors.skyBlue), title: const Text('Message', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u))); }),
            ListTile(leading: const Icon(Icons.person_add, color: AppColors.pink), title: const Text('Follow', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); showToast(context, 'You are now following ${u.name}'); }),
          ],
          if (mine)
            ListTile(leading: const Icon(Icons.mic_off, color: AppColors.goldBright), title: const Text('Leave Mic', style: TextStyle(color: Colors.white)), onTap: () { state.leaveSeat(); Navigator.pop(ctx); }),
          if (state.iAmHost && !mine) ...[
            ListTile(leading: Icon(seat.muted ? Icons.mic : Icons.mic_off, color: AppColors.goldBright), title: Text(seat.muted ? 'Unmute Seat' : 'Mute Seat', style: const TextStyle(color: Colors.white)), onTap: () { state.toggleSeatMute(seat.index); Navigator.pop(ctx); }),
            ListTile(leading: const Icon(Icons.remove_circle_outline, color: Colors.orangeAccent), title: const Text('Kick from Mic', style: TextStyle(color: Colors.white)), onTap: () { state.kickFromSeat(seat.index); Navigator.pop(ctx); }),
            ListTile(leading: const Icon(Icons.block, color: AppColors.danger), title: const Text('Block from Room', style: TextStyle(color: Colors.white)), onTap: () { state.blockUserFromRoom(u); Navigator.pop(ctx); showToast(context, '${u.name} blocked — removed from the room'); }),
          ],
          if (!mine)
            ListTile(leading: const Icon(Icons.flag, color: AppColors.textMuted), title: const Text('Report User', style: TextStyle(color: Colors.white70)), onTap: () { Navigator.pop(ctx); showToast(context, 'Report submitted to moderation'); }),
        ]),
      ),
    );
  }

  /// Send Gift panel matched to 08-gift-panel.webp: vibrant pink-to-magenta
  /// gold-framed sheet, glossy gift cards with coin prices, − Qty + pill, and gold Send Gift CTA.
  void _giftPanel(BuildContext context, AppState state, {AppUser? target}) {
    _giftTarget = target ?? state.activeRoom!.owner;
    int qty = 1;
    Gift selected = Seed.gifts.first;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final totalCost = selected.coinPrice * qty;
          final after = state.coins - totalCost;
          return Container(
            margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFF88C2), Color(0xFFE03393), Color(0xFF9E1F7C)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.goldLight, width: 2.2),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 20)],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Header row matching 08-gift-panel.webp
              Row(children: [
                const Icon(Icons.auto_awesome, color: AppColors.goldLight, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Send Gift to ${_giftTarget!.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                    const Text('Support the room • Gifts turn into earnings', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                ),
                InkWell(
                  onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftBoxesScreen())); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Boxes', style: TextStyle(color: AppColors.textOnGold, fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.deepPurple.withOpacity(0.55), border: Border.all(color: AppColors.goldLight)),
                    child: const Icon(Icons.close, color: Colors.white, size: 17),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              // Balance bar
              Row(children: [
                RoyalCurrencyPill(
                  icon: Icons.monetization_on_rounded,
                  iconColor: AppColors.goldBright,
                  text: '${fmtMoney(state.coins)} Coins',
                  onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())); },
                ),
                const Spacer(),
                Text('Tap coin pill to Top Up', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11)),
              ]),
              const SizedBox(height: 12),
              // Gift grid matching 08-gift-panel.webp
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.96,
                ),
                itemCount: Seed.gifts.length,
                itemBuilder: (_, i) {
                  final g = Seed.gifts[i];
                  final sel = selected.id == g.id;
                  return InkWell(
                    onTap: () => setSheet(() => selected = g),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: sel ? const Color(0xFFFFE4F3) : Colors.white.withOpacity(0.86),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: sel ? AppColors.goldBright : AppColors.gold.withOpacity(0.6), width: sel ? 2.6 : 1.2),
                        boxShadow: sel ? [BoxShadow(color: AppColors.goldBright.withOpacity(0.6), blurRadius: 10)] : null,
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        GlossyIcon(icon: giftIcon(g), size: 42, gradient: giftGradient(g)),
                        const SizedBox(height: 4),
                        Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textOnGold, fontSize: 11.5, fontWeight: FontWeight.w800)),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 12),
                          const SizedBox(width: 2),
                          Text(fmtMoney(g.coinPrice), style: const TextStyle(fontSize: 11, color: AppColors.textOnGold, fontWeight: FontWeight.w900)),
                        ]),
                      ]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              // Qty selector pill matching 08-gift-panel.webp
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.deepPurple.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.goldLight, width: 1.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: qty > 1 ? () => setSheet(() => qty--) : null,
                      child: const GlossyIcon(icon: Icons.remove, size: 30, gradient: AppColors.pinkGradient),
                    ),
                    Text('Qty: $qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                    InkWell(
                      onTap: () => setSheet(() => qty++),
                      child: const GlossyIcon(icon: Icons.add, size: 30, gradient: AppColors.pinkGradient),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: GoldButton(
                  label: 'Send Gift  •  ${fmtMoney(totalCost)} Coins',
                  onPressed: () {
                    final err = state.sendGift(gift: selected, receiver: _giftTarget!, quantity: qty);
                    Navigator.pop(ctx);
                    if (err != null) {
                      showToast(context, err);
                    } else {
                      state.roomChat.add(RoomChatMessage(state.currentUser!, 'sent ${selected.name} x$qty to ${_giftTarget!.name}', isSystem: true));
                      if (selected.hasFullAnimation) {
                        setState(() {
                          _animGift = selected;
                          _showAnim = true;
                        });
                        Future.delayed(const Duration(milliseconds: 1600), () {
                          if (mounted) setState(() => _showAnim = false);
                        });
                      }
                      showToast(context, 'Gift sent to ${_giftTarget!.name}');
                    }
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Balance after gift: ${after >= 0 ? fmtMoney(after) : 0} Coins',
                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ]),
          );
        },
      ),
    );
  }
}
