import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/popups.dart';
import '../data/demo_data.dart';
import 'event_detail_screen.dart';

/// Events content (v1.8.0): the old Event tab moved INSIDE the Room
/// tab's Events top tab, so this is now a reusable widget —
/// [EventsContent] is embedded in RoomsTabScreen, and [EventsScreen]
/// is a thin standalone wrapper for push navigation. Official / Room
/// switch + event banners per the client's HTML demo (Lucky Star,
/// Customized Gift Battle, Royal Glory, Weekly Star, Global Star;
/// Room Party, Room Star). The broadcast card and the generated-art
/// featured banners stay.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const GradientScaffold(
      title: 'Events & Community',
      body: EventsContent(),
    );
  }
}

class EventsContent extends StatefulWidget {
  const EventsContent({super.key});
  @override
  State<EventsContent> createState() => _EventsContentState();
}

class _EventsContentState extends State<EventsContent> {
  bool _official = true; // true = Official, false = Room
  final _broadcastCtrl = TextEditingController();

  /// Banner keys in the client's Official list (HTML demo order).
  static const _officialKeys = ['lucky_star', 'customized_gift_battle', 'royal_glory', 'weekly_star', 'global_star'];

  /// Banner keys in the client's Room list (HTML demo order).
  static const _roomKeys = ['room_party', 'room_star'];

  static const _festivalKeys = ['eid', 'christmas', 'diwali', 'world_festivals'];

  /// v2.1.0 (client point 4): Ramadan Mubarak + Happy New Year cards,
  /// same golden festival style as Eid/Christmas/Diwali/World
  /// Festivals. Defined here (the shared catalog is another file);
  /// each opens its own detail page with its own gift artwork.
  static const _ramadan = EventDef('ramadan', 'Festival Event', 'RAMADAN MUBARAK', 'Blessed month of Ramadan', Icons.nightlight_round, 'gold', ['Activities', 'Tasks', 'Rewards'], 'A Ramadan celebration space with its own golden lantern gift, activities and rewards for the community.', 'Worldwide Top Ranking');
  static const _newYear = EventDef('new_year', 'Festival Event', 'HAPPY NEW YEAR', 'Celebrate the new year together', Icons.celebration, 'gold', ['Activities', 'Tasks', 'Rewards'], 'A New Year celebration space with its own golden fireworks gift, activities and rewards for the community.', 'Worldwide Top Ranking');

  @override
  void dispose() {
    _broadcastCtrl.dispose();
    super.dispose();
  }

  EventDef _byKey(String key) => eventCatalog.firstWhere((e) => e.key == key);

  @override
  Widget build(BuildContext context) {
    final officialBanners = _officialKeys.map(_byKey).toList();
    final roomBanners = _roomKeys.map(_byKey).toList();
    final festivals = [_ramadan, _byKey('eid'), _byKey('christmas'), _byKey('diwali'), _newYear, _byKey('world_festivals')];
    final shownKeys = {..._officialKeys, ..._roomKeys, ..._festivalKeys};
    final moreEvents = eventCatalog.where((e) => !shownKeys.contains(e.key)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Broadcast card (v2.0.0 client LEFT ref): white, thick golden
      // border, big golden megaphone, bold black title, "more >"
      // golden pill on the right.
      GoldCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        onTap: () => _broadcastSheet(context),
        child: Row(children: [
          const AssetIcon(asset: 'assets/generated/icon_megaphone.webp', size: 66, fallback: Icons.campaign),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Broadcast', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.black)),
            SizedBox(height: 2),
            Text('Send a message to all users', style: TextStyle(color: AppColors.textDark, fontSize: 13, fontWeight: FontWeight.w600)),
          ])),
          GoldPillButton(label: 'more >', onPressed: () => _broadcastSheet(context)),
        ]),
      ),
      const SizedBox(height: 12),
      // Official / Room switch (client's HTML demo)
      Row(children: [
        Expanded(child: _switchButton(context, 'assets/generated/icon_shield_star.webp', Icons.shield, 'Official', 'Global events', _official, () => setState(() => _official = true))),
        const SizedBox(width: 10),
        Expanded(child: _switchButton(context, 'assets/generated/icon_house_people.webp', Icons.home_filled, 'Room', 'Room events', !_official, () => setState(() => _official = false))),
      ]),
      const SizedBox(height: 16),
      if (_official) ...[
        ...officialBanners.map((e) => _eventBanner(context, e)),
        const SizedBox(height: 10),
        const Text('Featured Events', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)),
        const SizedBox(height: 10),
        // First 3 banners: generated art with own titles overlaid in code.
        ...[
          ('assets/generated/banner_stars.webp', 'Hall of Stars', 'Top stars of the week', 'lucky_star'),
          ('assets/generated/banner_chest.webp', 'Treasure Chest Week', 'Open chests, win coins', 'global_star'),
          ('assets/generated/banner_spin.webp', 'Lucky Spin', 'Spin and win rewards', 'weekly_star'),
        ].map((b) => InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: _byKey(b.$4)))),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                height: 130,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: AppColors.goldCardBorder(width: 2.5)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(fit: StackFit.expand, children: [
                    GeneratedImage(asset: b.$1, fallbackIcon: Icons.celebration),
                    Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)]))),
                    Positioned(
                      left: 14, bottom: 12,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.$2, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 6)])),
                        Text(b.$3, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ),
                  ]),
                ),
              ),
            )),
        const SizedBox(height: 4),
        const Text('More Events', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)),
        const SizedBox(height: 10),
        ...moreEvents.map((e) => _eventBanner(context, e)),
        const SizedBox(height: 10),
        const Text('Festival Events · Celebrations around the world', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)),
        const SizedBox(height: 10),
        ...festivals.map((e) => _eventBanner(context, e)),
      ] else ...[
        ...roomBanners.map((e) => _eventBanner(context, e)),
        const SizedBox(height: 10),
        const Text('Room Activities', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)),
        const SizedBox(height: 10),
        _eventBanner(context, _byKey('room_activities')),
      ],
      const SizedBox(height: 24),
    ]);
  }

  /// Official / Room switch (v2.0.0 client LEFT ref): white cards,
  /// thick golden border, big golden icon, bold title + subtitle and
  /// a golden chevron; the selected card gets a golden tint (not red).
  Widget _switchButton(BuildContext context, String asset, IconData fallback, String title, String sub, bool selected, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [Color(0xFFFFF3D6), Color(0xFFFFE3A3)])
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: AppColors.goldCardBorder(width: selected ? 2.8 : 2),
          boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          AssetIcon(asset: asset, size: 52, fallback: fallback),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black), overflow: TextOverflow.ellipsis),
            Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDark, fontSize: 11.5, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          ])),
          const AssetIcon(asset: 'assets/generated/icon_chevron_gold.webp', size: 28, fallback: Icons.chevron_right),
        ]),
      ),
    );
  }

  /// Big golden 3D icon per event key (v2.0.0 client LEFT ref).
  String _eventIconAsset(String key) => switch (key) {
        'lucky_star' => 'assets/generated/lucky_star_big.webp',
        'customized_gift_battle' => 'assets/generated/icon_gift_battle.webp',
        'royal_glory' => 'assets/generated/icon_crown_red.webp',
        'weekly_star' => 'assets/generated/icon_star_laurel.webp',
        'global_star' => 'assets/generated/icon_star_laurel.webp',
        'room_party' => 'assets/generated/icon_house_people.webp',
        'room_star' => 'assets/generated/icon_trophy.webp',
        'room_activities' => 'assets/generated/icon_house_people.webp',
        'weekly_cp' => 'assets/generated/icon_heart_gold.webp',
        'recharge_activity' => 'assets/generated/icon_people_coins.webp',
        'pk_battle' => 'assets/generated/icon_trophy.webp',
        'premium_id' => 'assets/generated/icon_crown_gold2.webp',
        'game_winner' => 'assets/generated/icon_trophy.webp',
        // v2.1.0: festival cards carry that festival's OWN gift art.
        'ramadan' => 'assets/generated/event_gift_ramadan.webp',
        'new_year' => 'assets/generated/icon_event_newyear.webp',
        'eid' => 'assets/generated/icon_event_eid.webp',
        'christmas' => 'assets/generated/icon_event_christmas.webp',
        'diwali' => 'assets/generated/event_gift_diwali.webp',
        'world_festivals' => 'assets/generated/event_gift_world.webp',
        _ => 'assets/generated/icon_crown_gold2.webp',
      };

  /// Event banner (v2.0.0 client LEFT ref): white, thick golden
  /// border, big golden icon left, small tag, BOLD BLACK uppercase
  /// title, subtitle, golden chevron circle right.
  Widget _eventBanner(BuildContext context, EventDef e) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: e))),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AssetIcon(asset: _eventIconAsset(e.key), size: 66, fallback: e.icon),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.tag, style: const TextStyle(color: Colors.black, fontSize: 12.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(e.title.toUpperCase(), style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.4)),
          const SizedBox(height: 2),
          Text(e.subtitle, style: const TextStyle(color: AppColors.textDark, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ])),
        const SizedBox(width: 8),
        const AssetIcon(asset: 'assets/generated/icon_chevron_gold.webp', size: 38, fallback: Icons.chevron_right),
      ]),
    );
  }

  /// Broadcast composer (500 coins, 240 chars) from the Broadcast card.
  void _broadcastSheet(BuildContext context) {
    _broadcastCtrl.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Send Broadcast (Official accounts only)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _broadcastCtrl,
            maxLength: 240,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Write a global broadcast message...'),
            onChanged: (_) => setSheet(() {}),
          ),
          const Text('Cost: 500 coins per broadcast · max 240 characters', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GoldButton(label: 'Send Broadcast', onPressed: () {
              final text = _broadcastCtrl.text.trim();
              if (text.isEmpty) {
                showToast(context, 'Please write a broadcast message first.');
                return;
              }
              Navigator.pop(ctx);
              final st = context.read<AppState>();
              final err = st.spendCoins(500, 'Global Broadcast');
              if (err != null) {
                showToast(context, err);
                return;
              }
              st.notifications.insert(0, AppNotification('n${DateTime.now().millisecondsSinceEpoch}', 'Global Broadcast', text, DateTime.now()));
              showToast(context, 'Broadcast sent to all users');
            }),
          ),
        ]),
      )),
    );
  }
}
