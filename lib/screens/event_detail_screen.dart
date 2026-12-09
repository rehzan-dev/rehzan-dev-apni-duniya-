import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';

/// Event detail page (demo §4.2): hero, live countdown, podium + ranking,
/// Tasks / Rewards (and per-event My Recharge / Calendar) tabs, Join Event.
class EventDetailScreen extends StatefulWidget {
  final EventDef event;
  const EventDetailScreen({super.key, required this.event});
  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late final DateTime _endsAt;
  late Duration _left;
  Timer? _timer;
  int _tab = 0;
  bool _joined = false;

  @override
  void initState() {
    super.initState();
    // Demo countdown starts at 06 days 23:59:55 on every event page.
    _endsAt = DateTime.now().add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 55));
    _left = _endsAt.difference(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left = _endsAt.difference(DateTime.now()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final e = widget.event;
    final colors = e.themeColors;
    // All event themes are light pastels now (v1.3.0) — dark text throughout.
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: colors, begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Column(children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20), onPressed: () => Navigator.pop(context)),
                Expanded(child: Text(e.title, style: const TextStyle(color: AppColors.textDark, fontSize: 17, fontWeight: FontWeight.w700))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 16),
                    const SizedBox(width: 4),
                    Text(fmtMoney(state.coins), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                ),
                const SizedBox(width: 8),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: [
                // Hero
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [colors.last.withValues(alpha: 0.85), colors.first]),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
                  ),
                  child: Column(children: [
                    Text(e.tag.toUpperCase(), style: const TextStyle(color: AppColors.goldDark, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2)),
                    const SizedBox(height: 6),
                    Text(e.title, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDark, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(e.subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    const SizedBox(height: 10),
                    Icon(e.icon, color: AppColors.goldDark, size: 54),
                  ]),
                ),
                const SizedBox(height: 14),
                // Countdown
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _timeBox(_left.inDays, 'Days'),
                  _timeBox(_left.inHours % 24, 'Hours'),
                  _timeBox(_left.inMinutes % 60, 'Minutes'),
                  _timeBox(_left.inSeconds % 60, 'Seconds'),
                ]),
                const SizedBox(height: 14),
                // Tabs
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: e.tabs.asMap().entries.map((en) {
                    final selected = _tab == en.key;
                    return Expanded(child: InkWell(
                      onTap: () => setState(() => _tab = en.key),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(gradient: selected ? AppColors.goldGradient : null, borderRadius: BorderRadius.circular(11)),
                        child: Text(en.value, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: selected ? AppColors.deepPurple : AppColors.textMuted)),
                      ),
                    ));
                  }).toList()),
                ),
                const SizedBox(height: 12),
                _tabPanel(context, e),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: _joined ? 'JOINED' : 'JOIN EVENT',
                    icon: _joined ? Icons.check : null,
                    onPressed: () {
                      if (_joined) return;
                      setState(() => _joined = true);
                      showToast(context, 'You joined ${e.title}');
                    },
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Rankings and rewards update live when the app server is connected.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _timeBox(int v, String label) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Text(v.toString().padLeft(2, '0'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: AppColors.deepPurple)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.deepPurple)),
      ]),
    );
  }

  Widget _tabPanel(BuildContext context, EventDef e) {
    final tab = e.tabs[_tab];
    if (tab == 'Tasks' || tab == 'Battle Tasks') return _tasksPanel(e);
    if (tab == 'Rewards') return _rewardsPanel();
    if (tab == 'My Recharge') return _myRechargePanel();
    if (tab == 'Calendar') return _calendarPanel(context);
    return _rankingPanel(e); // Ranking / This week / Last week / Activities / Privileges
  }

  Widget _panel(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.4))),
      child: child,
    );
  }

  Widget _rankingPanel(EventDef e) {
    return _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.emoji_events, color: AppColors.goldDark, size: 19),
        const SizedBox(width: 7),
        Text(e.rankingHeading, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
      const SizedBox(height: 14),
      // Podium
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: _podium('2nd Place', 'Silver Star', Icons.military_tech, const Color(0xFFB0BEC5), 74)),
        Expanded(child: _podium('1st Place', 'Golden Champion', Icons.workspace_premium, AppColors.gold, 92)),
        Expanded(child: _podium('3rd Place', 'Bronze Star', Icons.military_tech, const Color(0xFFBCAAA4), 74)),
      ]),
      const SizedBox(height: 14),
      ...eventRanking.asMap().entries.map((en) => Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)))),
            child: Row(children: [
              SizedBox(width: 26, child: Text('${en.key + 1}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800))),
              Container(
                width: 34, height: 34,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [avatarColor(en.value.$1), avatarColor(en.value.$1).withValues(alpha: 0.6)])),
                alignment: Alignment.center,
                child: Text(en.value.$1[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(en.value.$1, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600))),
              Text(en.value.$2, style: const TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w800)),
            ]),
          )),
    ]));
  }

  Widget _podium(String place, String label, IconData icon, Color color, double height) {
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color == AppColors.gold ? AppColors.deepPurple : color, size: 26),
        const SizedBox(height: 4),
        Text(place, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AppColors.deepPurple)),
        Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.deepPurple)),
      ]),
    );
  }

  Widget _tasksPanel(EventDef e) {
    final tasks = eventTasks(e);
    return _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.checklist, color: AppColors.goldDark, size: 19),
        SizedBox(width: 7),
        Text('Tasks', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
      const SizedBox(height: 10),
      ...tasks.asMap().entries.map((en) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(en.value, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600)),
                Text('Progress: 0/${en.key == 0 ? 1 : 3}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
              ])),
              GoldButton(label: 'Go', compact: true, onPressed: () => showToast(context, 'Task opened: ${en.value}')),
            ]),
          )),
    ]));
  }

  Widget _rewardsPanel() {
    const rewards = [('First Place', 'Exclusive champion reward'), ('Second Place', 'Special event reward'), ('Third Place', 'Community reward')];
    return _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.card_giftcard, color: AppColors.goldDark, size: 19),
        SizedBox(width: 7),
        Text('Event Rewards', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
      const SizedBox(height: 10),
      ...rewards.map((r) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.$1, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700)),
                Text(r.$2, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
              ])),
              GoldButton(label: 'Details', compact: true, onPressed: () => showToast(context, '${r.$1} reward details')),
            ]),
          )),
    ]));
  }

  Widget _myRechargePanel() {
    return _panel(const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.monetization_on, color: AppColors.goldDark, size: 19),
        SizedBox(width: 7),
        Text('My Monthly Recharge', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
      SizedBox(height: 12),
      Center(child: Text('Rs 0', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w900, fontSize: 26))),
      Center(child: Text('Your monthly recharge total', style: TextStyle(color: AppColors.textMuted, fontSize: 12))),
      SizedBox(height: 10),
      Text('Monthly recharge ranking — Not ranked yet', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
      SizedBox(height: 6),
      Text('Recharge activity rewards and eligible milestones will appear here.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
    ]));
  }

  Widget _calendarPanel(BuildContext context) {
    const fests = [('Eid Celebration', 'eid'), ('Christmas', 'christmas'), ('Diwali', 'diwali')];
    return _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.public, color: AppColors.goldDark, size: 19),
        SizedBox(width: 7),
        Text('Festival Calendar', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
      const SizedBox(height: 8),
      const Text('Choose a festival to view its community activities. Country-specific dates and celebrations can be configured in the app.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
      const SizedBox(height: 10),
      ...fests.map((f) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(child: Text(f.$1, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600))),
              GoldButton(label: 'Open', compact: true, onPressed: () {
                final def = eventCatalog.firstWhere((x) => x.key == f.$2);
                Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: def)));
              }),
            ]),
          )),
    ]));
  }
}
