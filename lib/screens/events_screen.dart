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
    final festivals = _festivalKeys.map(_byKey).toList();
    final shownKeys = {..._officialKeys, ..._roomKeys, ..._festivalKeys};
    final moreEvents = eventCatalog.where((e) => !shownKeys.contains(e.key)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Broadcast card
      InkWell(
        onTap: () => _broadcastSheet(context),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.goldDark.withValues(alpha: 0.5))),
          child: Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Broadcast', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: AppColors.goldText)),
              Text('Send a message to all users', style: TextStyle(color: AppColors.goldText, fontSize: 12)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Text('more >', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.goldDark))),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      // Official / Room switch (client's HTML demo)
      Row(children: [
        Expanded(child: _switchButton(context, Icons.calendar_month, 'Official', 'Global events', _official, () => setState(() => _official = true))),
        const SizedBox(width: 10),
        Expanded(child: _switchButton(context, Icons.mic, 'Room', 'Room events', !_official, () => setState(() => _official = false))),
      ]),
      const SizedBox(height: 16),
      if (_official) ...[
        ...officialBanners.map((e) => _eventBanner(context, e)),
        const SizedBox(height: 10),
        const Text('Featured Events', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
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
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.55))),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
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
        const Text('More Events', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 10),
        ...moreEvents.map((e) => _eventBanner(context, e)),
        const SizedBox(height: 10),
        const Text('Festival Events · Celebrations around the world', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 10),
        ...festivals.map((e) => _eventBanner(context, e)),
      ] else ...[
        ...roomBanners.map((e) => _eventBanner(context, e)),
        const SizedBox(height: 10),
        const Text('Room Activities', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 10),
        _eventBanner(context, _byKey('room_activities')),
      ],
      const SizedBox(height: 24),
    ]);
  }

  Widget _switchButton(BuildContext context, IconData icon, String title, String sub, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? Colors.transparent : AppColors.purple.withValues(alpha: 0.15)),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? Colors.white : AppColors.purple, size: 21),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: selected ? Colors.white : AppColors.textDark)),
            Text(sub, style: TextStyle(color: selected ? Colors.white70 : AppColors.textMuted, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }

  Widget _eventBanner(BuildContext context, EventDef e) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: e))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: e.themeColors),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.tag, style: const TextStyle(color: AppColors.textDark, fontSize: 11.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(e.title, style: const TextStyle(color: AppColors.textDark, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 0.6)),
            const SizedBox(height: 3),
            Text(e.subtitle, style: TextStyle(color: AppColors.textDark.withValues(alpha: 0.75), fontSize: 12)),
          ])),
          Icon(e.icon, color: AppColors.goldDark, size: 42),
        ]),
      ),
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
