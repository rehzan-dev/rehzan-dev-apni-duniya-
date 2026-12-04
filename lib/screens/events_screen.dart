import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import '../data/demo_data.dart';
import 'event_detail_screen.dart';

/// Events & Community matched to 17-events.webp + 18-moments.webp:
/// AD header, Balance / CP Points / Level pill bar, Events / Moments / Broadcast tabs,
/// rich gold-bordered Event cards with HOT badge & Join buttons, and cosmic Moments feed.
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
  void dispose() {
    _tabs.dispose();
    _postCtrl.dispose();
    _broadcastCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    return RoyalBackground(
      child: SafeArea(
        child: Column(children: [
          const RoyalBrandHeader(showBack: false, subtitle: 'Voice Chat • Earn • Connect'),
          // Status strip matching 17-events.webp: Balance / Points / Level
          if (me != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: RoyalCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                gradient: AppColors.cardGlassGradient,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _miniMetric(Icons.monetization_on_rounded, AppColors.goldBright, 'Coins', formatCount(state.coins)),
                    _miniMetric(Icons.diamond_rounded, AppColors.skyBlue, 'Points', formatCount(state.diamonds)),
                    _miniMetric(Icons.workspace_premium_rounded, AppColors.goldLight, 'Level', 'Lv.${me.level}'),
                  ],
                ),
              ),
            ),
          // Glossy Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                gradient: AppColors.cardGlassGradient,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.gold.withOpacity(0.8), width: 1.3),
              ),
              child: TabBar(
                controller: _tabs,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  gradient: AppColors.pinkGradient,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.goldLight),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                tabs: const [Tab(text: 'Events'), Tab(text: 'Moments'), Tab(text: 'Broadcast')],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_eventsTab(context), _momentsTab(context), _broadcastTab(context)],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _miniMetric(IconData icon, Color color, String label, String val) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 5),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
            Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
          ]),
        ],
      );

  Widget _eventsTab(BuildContext context) {
    final featured = eventCatalog.take(8).toList();
    final festivals = eventCatalog.skip(8).take(4).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(14, 8, 14, 18), children: [
      Row(children: [
        const Expanded(child: RoyalSectionHeader(title: 'EVENTS', icon: Icons.celebration_rounded)),
        const LiveBadge(text: 'LIVE NOW'),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _quickButton(context, Icons.campaign_rounded, 'Official', 'Global Broadcast', () => _tabs.animateTo(2))),
        const SizedBox(width: 10),
        Expanded(child: _quickButton(context, Icons.mic_rounded, 'Room', 'Room Activities', () {
          final def = eventCatalog.firstWhere((x) => x.key == 'room_activities');
          Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: def)));
        })),
      ]),
      const SizedBox(height: 14),
      ...featured.asMap().entries.map((entry) => _eventBanner(context, entry.value, isHot: entry.key == 0)),
      const SizedBox(height: 8),
      const RoyalSectionHeader(title: 'Festival Events', icon: Icons.auto_awesome_rounded),
      const SizedBox(height: 10),
      ...festivals.map((e) => _eventBanner(context, e)),
    ]);
  }

  Widget _quickButton(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return RoyalCard(
      padding: const EdgeInsets.all(11),
      onTap: onTap,
      child: Row(children: [
        GlossyIcon(icon: icon, size: 36, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
        ])),
      ]),
    );
  }

  Widget _eventBanner(BuildContext context, EventDef e, {bool isHot = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        RoyalCard(
          margin: const EdgeInsets.only(bottom: 12),
          gradient: e.theme == 'pink' ? AppColors.cardMagentaGradient : AppColors.cardBlueGradient,
          padding: const EdgeInsets.all(14),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: e))),
          child: Row(children: [
            GlossyIcon(icon: e.icon, size: 52, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(e.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                const SizedBox(height: 5),
                Text(e.tag, style: const TextStyle(color: AppColors.goldLight, fontSize: 10.5, fontWeight: FontWeight.w700)),
              ]),
            ),
            const SizedBox(width: 8),
            GoldButton(
              label: 'Join',
              compact: true,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: e))),
            ),
          ]),
        ),
        if (isHot)
          Positioned(
            top: -7,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white)),
              child: const Text('HOT', style: TextStyle(color: AppColors.textOnGold, fontSize: 9.5, fontWeight: FontWeight.w900)),
            ),
          ),
      ],
    );
  }

  Widget _momentsTab(BuildContext context) {
    final state = context.watch<AppState>();
    return Stack(
      children: [
        Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: Row(children: [
              _feedChip('Follow'),
              const SizedBox(width: 8),
              _feedChip('Recommend'),
              const Spacer(),
              const Text('MOMENTS FEED', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 80),
              itemCount: state.moments.length,
              itemBuilder: (_, i) => _momentCard(context, state, state.moments[i]),
            ),
          ),
        ]),
        // Floating "+ Create Post" gold button matching 18-moments.webp
        Positioned(
          right: 16,
          bottom: 16,
          child: GoldButton(
            label: 'Create Post',
            icon: Icons.add_circle_rounded,
            onPressed: () => _createPost(context, state),
          ),
        ),
      ],
    );
  }

  Widget _feedChip(String label) {
    final sel = _feedTab == label;
    return InkWell(
      onTap: () => setState(() => _feedTab = label),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: sel ? AppColors.pinkGradient : AppColors.cardGlassGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: sel ? AppColors.goldLight : AppColors.gold.withOpacity(0.5)),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
      ),
    );
  }

  Widget _momentCard(BuildContext context, AppState state, MomentPost post) {
    final commentCtrl = TextEditingController();
    return RoyalCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          UserAvatar(user: post.author, size: 44, showFrame: true),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(post.author.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
              if (post.author.verified) ...[const SizedBox(width: 4), const Icon(Icons.verified, color: AppColors.goldBright, size: 15)],
            ]),
            Text('${post.author.countryName} · ${post.time.day}/${post.time.month} ${post.time.hour}:${post.time.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ])),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, color: AppColors.goldLight),
            itemBuilder: (_) => [const PopupMenuItem(value: 'report', child: Text('Report Post'))],
            onSelected: (_) => showToast(context, 'Report submitted to moderation'),
          ),
        ]),
        const SizedBox(height: 10),
        Text(post.text, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.35)),
        if (post.comments.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.3))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: post.comments.map((c) => Text(c, style: const TextStyle(color: Colors.white70, fontSize: 12))).toList()),
          ),
        ],
        const SizedBox(height: 8),
        Row(children: [
          IconButton(
            icon: Icon(post.likedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: post.likedByMe ? AppColors.pink : AppColors.goldLight),
            onPressed: () => state.toggleMomentLike(post),
          ),
          Text(formatCount(post.likes), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.skyBlue),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Add a comment'),
                  content: TextField(controller: commentCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Write a comment...')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
                    TextButton(onPressed: () { state.commentOnMoment(post, commentCtrl.text); Navigator.pop(ctx); }, child: const Text('Post', style: TextStyle(color: AppColors.goldLight))),
                  ],
                ),
              );
            },
          ),
          Text('${post.comments.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          IconButton(
            icon: const Icon(Icons.card_giftcard_rounded, color: AppColors.goldBright),
            onPressed: () => showToast(context, 'Gift panel opens for ${post.author.name} — send gifts from the voice room or profile'),
          ),
          Text('${post.gifts}', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.share_rounded, color: AppColors.goldLight), onPressed: () => showToast(context, 'Post link copied')),
        ]),
      ]),
    );
  }

  void _createPost(BuildContext context, AppState state) {
    _postCtrl.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Create Post', style: TextStyle(color: AppColors.goldLight, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          TextField(controller: _postCtrl, maxLines: 4, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Share a moment with your friends...')),
          const SizedBox(height: 12),
          Row(children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.photo, size: 18, color: AppColors.goldLight),
              label: const Text('Photo / Video', style: TextStyle(color: Colors.white)),
              onPressed: () => showToast(context, 'Media upload connects to storage in production build'),
            ),
            const Spacer(),
            GoldButton(
              label: 'Post',
              onPressed: () {
                state.createMoment(_postCtrl.text);
                Navigator.pop(ctx);
              },
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _broadcastTab(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const RoyalCard(
        gradient: AppColors.cardBlueGradient,
        child: Row(children: [
          GlossyIcon(icon: Icons.campaign_rounded, size: 46, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Official — Global Broadcast', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
            Text('Broadcasts from the Apni Duniya Official Team appear here for all users.', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
        ]),
      ),
      const SizedBox(height: 14),
      const Text('Send Broadcast (Official accounts only)', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      TextField(
        controller: _broadcastCtrl,
        maxLength: 240,
        maxLines: 3,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(hintText: 'Write a global broadcast message...'),
        onChanged: (_) => setState(() {}),
      ),
      const Text('Cost: 500 coins per broadcast · max 240 characters', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerRight,
        child: GoldButton(
          label: 'Send Broadcast',
          icon: Icons.campaign_rounded,
          onPressed: () {
            final text = _broadcastCtrl.text.trim();
            if (text.isEmpty) {
              showToast(context, 'Please write a broadcast message first.');
              return;
            }
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Confirm Global Broadcast'),
                content: const Text('Your message will be sent to all Apni Duniya users. Cost: 500 coins. Continue?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      final st = context.read<AppState>();
                      final err = st.spendCoins(500, 'Global Broadcast');
                      if (err != null) {
                        showToast(context, err);
                        return;
                      }
                      st.notifications.insert(0, AppNotification('n${DateTime.now().millisecondsSinceEpoch}', 'Global Broadcast', text, DateTime.now()));
                      _broadcastCtrl.clear();
                      showToast(context, 'Broadcast sent to all users');
                      setState(() {});
                    },
                    child: const Text('Confirm - 500', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ]);
  }
}
