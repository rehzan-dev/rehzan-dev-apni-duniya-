import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'event_detail_screen.dart';

/// Events & Community page with Events / Moments / Broadcast tabs
/// (Structure Modules H & I).
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _postCtrl = TextEditingController();
  final _broadcastCtrl = TextEditingController();
  String _feedTab = 'Recommend';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(alignment: Alignment.centerLeft, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Apni Duniya', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              Text('Events & Community', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
            ])),
          ),
          TabBar(
            controller: _tabs,
            labelColor: AppColors.gold,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.gold,
            tabs: const [Tab(text: 'Events'), Tab(text: 'Moments'), Tab(text: 'Broadcast')],
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
              child: TabBarView(controller: _tabs, children: [_eventsTab(context), _momentsTab(context), _broadcastTab(context)]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _eventsTab(BuildContext context) {
    final featured = eventCatalog.take(8).toList();
    final festivals = eventCatalog.skip(8).take(4).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(child: _quickButton(context, Icons.campaign, 'Official', 'Global Broadcast', () => _tabs.animateTo(2))),
        const SizedBox(width: 10),
        Expanded(child: _quickButton(context, Icons.mic, 'Room', 'Room Activities', () {
          final def = eventCatalog.firstWhere((x) => x.key == 'room_activities');
          Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: def)));
        })),
      ]),
      const SizedBox(height: 16),
      const Text('Featured Events · Celebrate · Compete · Win', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 10),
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
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withOpacity(0.15))),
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
          border: Border.all(color: AppColors.gold.withOpacity(0.55)),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.tag, style: TextStyle(color: e.theme == 'pink' ? AppColors.textDark : Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(e.title, style: TextStyle(color: e.theme == 'pink' ? AppColors.textDark : Colors.white, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 0.6)),
            const SizedBox(height: 3),
            Text(e.subtitle, style: TextStyle(color: e.theme == 'pink' ? AppColors.textDark.withOpacity(0.75) : Colors.white70, fontSize: 12)),
          ])),
          Icon(e.icon, color: AppColors.gold, size: 42),
        ]),
      ),
    );
  }

  Widget _momentsTab(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          ChoiceChip(label: const Text('Follow'), selected: _feedTab == 'Follow', onSelected: (_) => setState(() => _feedTab = 'Follow')),
          const SizedBox(width: 8),
          ChoiceChip(label: const Text('Recommend'), selected: _feedTab == 'Recommend', onSelected: (_) => setState(() => _feedTab = 'Recommend')),
          const Spacer(),
          GoldButton(label: 'Post', icon: Icons.add, onPressed: () => _createPost(context, state)),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: state.moments.length,
          itemBuilder: (_, i) => _momentCard(context, state, state.moments[i]),
        ),
      ),
    ]);
  }

  Widget _momentCard(BuildContext context, AppState state, MomentPost post) {
    final commentCtrl = TextEditingController();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            UserAvatar(user: post.author, size: 42),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Text(post.author.name, style: const TextStyle(fontWeight: FontWeight.w700)), if (post.author.verified) const Icon(Icons.verified, color: AppColors.gold, size: 15)]),
              Text('${post.time.day}/${post.time.month} · ${post.time.hour}:${post.time.minute.toString().padLeft(2, '0')}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ])),
            PopupMenuButton<String>(
              itemBuilder: (_) => [const PopupMenuItem(value: 'report', child: Text('Report Post'))],
              onSelected: (_) => showToast(context, 'Report submitted to moderation'),
            ),
          ]),
          const SizedBox(height: 10),
          Text(post.text, style: const TextStyle(fontSize: 14.5)),
          if (post.comments.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: post.comments.map((c) => Text(c, style: const TextStyle(fontSize: 12.5))).toList()),
            ),
          ],
          const SizedBox(height: 8),
          Row(children: [
            IconButton(icon: Icon(post.likedByMe ? Icons.favorite : Icons.favorite_border, color: post.likedByMe ? Colors.red : AppColors.textMuted), onPressed: () => state.toggleMomentLike(post)),
            Text(formatCount(post.likes)),
            IconButton(icon: const Icon(Icons.chat_bubble_outline, color: AppColors.textMuted), onPressed: () {
              showDialog(context: context, builder: (ctx) => AlertDialog(
                title: const Text('Add a comment'),
                content: TextField(controller: commentCtrl, decoration: const InputDecoration(hintText: 'Write a comment...')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  TextButton(onPressed: () { state.commentOnMoment(post, commentCtrl.text); Navigator.pop(ctx); }, child: const Text('Post')),
                ],
              ));
            }),
            Text('${post.comments.length}'),
            IconButton(icon: const Icon(Icons.card_giftcard, color: AppColors.goldDark), onPressed: () => showToast(context, 'Gift panel opens for ${post.author.name} — send gifts from the voice room or profile')),
            Text('${post.gifts}'),
            const Spacer(),
            IconButton(icon: const Icon(Icons.share, color: AppColors.textMuted), onPressed: () => showToast(context, 'Post link copied')),
          ]),
        ]),
      ),
    );
  }

  void _createPost(BuildContext context, AppState state) {
    _postCtrl.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Create Post', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          TextField(controller: _postCtrl, maxLines: 4, decoration: const InputDecoration(hintText: 'Share a moment with your friends...')),
          const SizedBox(height: 10),
          Row(children: [
            OutlinedButton.icon(icon: const Icon(Icons.photo, size: 18), label: const Text('Photo / Video'), onPressed: () => showToast(context, 'Media upload connects to storage in production build')),
            const Spacer(),
            GoldButton(label: 'Post', onPressed: () {
              state.createMoment(_postCtrl.text);
              Navigator.pop(ctx);
            }),
          ]),
        ]),
      ),
    );
  }

  Widget _broadcastTab(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Card(child: ListTile(
        leading: Icon(Icons.campaign, color: AppColors.purple),
        title: Text('Official — Global Broadcast', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('Broadcasts from the Apni Duniya Official Team appear here for all users.'),
      )),
      const SizedBox(height: 12),
      const Text('Send Broadcast (Official accounts only)', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      TextField(
        controller: _broadcastCtrl,
        maxLength: 240,
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'Write a global broadcast message...'),
        onChanged: (_) => setState(() {}),
      ),
      const Text('Cost: 500 coins per broadcast · max 240 characters', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerRight,
        child: GoldButton(label: 'Send Broadcast', onPressed: () {
          final text = _broadcastCtrl.text.trim();
          if (text.isEmpty) {
            showToast(context, 'Please write a broadcast message first.');
            return;
          }
          showDialog(context: context, builder: (ctx) => AlertDialog(
            title: const Text('Confirm Global Broadcast'),
            content: const Text('Your message will be sent to all Apni Duniya users. Cost: 500 coins. Continue?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              TextButton(onPressed: () {
                Navigator.pop(ctx);
                final st = context.read<AppState>();
                final err = st.spendCoins(500, 'Global Broadcast');
                if (err != null) {
                  showToast(context, err);
                  return;
                }
                st.notifications.insert(0, AppNotification(
                    'n${DateTime.now().millisecondsSinceEpoch}', 'Global Broadcast', text, DateTime.now()));
                _broadcastCtrl.clear();
                showToast(context, 'Broadcast sent to all users');
                setState(() {});
              }, child: const Text('Confirm - 500')),
            ],
          ));
        }),
      ),
    ]);
  }
}
