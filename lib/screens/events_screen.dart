import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/popups.dart';
import '../data/demo_data.dart';
import 'event_detail_screen.dart';
import 'moment_screen.dart';

/// Event tab (v1.7.0 restructure): cream/gold gradient background,
/// top tabs Event / Moment only. Broadcast lives inside the Event tab
/// as a card. First 3 banners use generated art with own titles.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  int _tab = 0; // 0 Event, 1 Moment
  final _broadcastCtrl = TextEditingController();

  @override
  void dispose() {
    _broadcastCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF8E1), Color(0xFFF7E7B8)],
        ),
      ),
      child: SafeArea(
        child: Column(children: [
          Stack(children: [
            const Positioned(
              right: -10, top: -18,
              child: Icon(Icons.mic, size: 110, color: Color(0x1ACD9B1C)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Apni Duniya', style: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.w800)),
                const Text('Events & Community', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                const SizedBox(height: 10),
                Row(children: [
                  _topTab('Event', 0),
                  const SizedBox(width: 22),
                  _topTab('Moment', 1),
                ]),
              ]),
            ),
          ]),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFFFFF9EC), borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
              child: _tab == 0 ? _eventTab(context) : const MomentFeed(),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _topTab(String label, int index) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Column(children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: selected ? AppColors.textDark : AppColors.textMuted)),
        const SizedBox(height: 3),
        Container(height: 3, width: 34, decoration: BoxDecoration(color: selected ? AppColors.goldDark : Colors.transparent, borderRadius: BorderRadius.circular(2))),
      ]),
    );
  }

  Widget _eventTab(BuildContext context) {
    final featured = eventCatalog.take(8).toList();
    final festivals = eventCatalog.skip(8).take(4).toList();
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
      Row(children: [
        Expanded(child: _quickButton(context, Icons.campaign, 'Official', 'Global Broadcast', () => _broadcastSheet(context))),
        const SizedBox(width: 10),
        Expanded(child: _quickButton(context, Icons.mic, 'Room', 'Room Activities', () {
          final def = eventCatalog.firstWhere((x) => x.key == 'room_activities');
          Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: def)));
        })),
      ]),
      const SizedBox(height: 16),
      const Text('Featured Events', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 10),
      // First 3 banners: generated art with own titles overlaid in code.
      ...[
        ('assets/generated/banner_stars.webp', 'Hall of Stars', 'Top stars of the week'),
        ('assets/generated/banner_chest.webp', 'Treasure Chest Week', 'Open chests, win coins'),
        ('assets/generated/banner_spin.webp', 'Lucky Spin', 'Spin and win rewards'),
      ].map((b) => InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: eventCatalog.first))),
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
      ...featured.map((e) => _eventBanner(context, e)),
      const SizedBox(height: 10),
      const Text('Festival Events · Celebrations around the world', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 10),
      ...festivals.map((e) => _eventBanner(context, e)),
    ]);
  }

  Widget _quickButton(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
        child: Row(children: [
          Icon(icon, color: AppColors.purple, size: 21),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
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
