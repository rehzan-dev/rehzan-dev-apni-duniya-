import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../widgets/common.dart';
import 'moment_detail_screen.dart';

/// Short relative time for a moment, e.g. "5m ago", "2h ago", "3d ago".
String formatMomentTime(DateTime t) {
  final diff = DateTime.now().difference(t);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${t.day}/${t.month}/${t.year}';
}

/// Gift picker sheet shared by the Moment feed and the Moment detail page.
/// Pick one of [Seed.gifts]; confirm sends it to the post author via
/// [AppState.sendGift] (quantity 1) and shows a toast with the result.
void showMomentGiftSheet(BuildContext context, AppState state, MomentPost post) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.card_giftcard, color: AppColors.pink),
            const SizedBox(width: 8),
            Expanded(child: Text('Send a gift to ${post.author.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 4),
          Text('Your balance: ${fmtMoney(state.coins)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          const SizedBox(height: 8),
          SizedBox(
            height: 320,
            child: ListView(
              children: Seed.gifts.map((g) => ListTile(
                    leading: GlossyIcon(icon: giftIcon(g), size: 40, gradient: giftGradient(g)),
                    title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${fmtMoney(g.coinPrice)} coins'),
                    trailing: GoldButton(
                      label: 'Send',
                      compact: true,
                      onPressed: () {
                        Navigator.pop(ctx);
                        final err = state.sendGift(gift: g, receiver: post.author, quantity: 1);
                        if (err != null) {
                          showToast(context, err);
                        } else {
                          post.gifts += 1;
                          showToast(context, '${g.name} sent to ${post.author.name}');
                        }
                      },
                    ),
                  )).toList(),
            ),
          ),
        ]),
      ),
    ),
  );
}

/// One moment in the feed: author, time, text and the like / comment /
/// gift / share action row. Tapping the card opens [MomentDetailScreen].
class MomentPostCard extends StatelessWidget {
  final MomentPost post;
  final bool tappable;
  const MomentPostCard({super.key, required this.post, this.tappable = true});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: tappable
            ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => MomentDetailScreen(post: post)))
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              UserAvatar(user: post.author, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(child: Text(post.author.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15), overflow: TextOverflow.ellipsis)),
                    if (post.author.verified) ...[const SizedBox(width: 4), const Icon(Icons.verified, color: AppColors.gold, size: 15)],
                    const SizedBox(width: 6),
                    LevelChip(level: post.author.level),
                  ]),
                  const SizedBox(height: 2),
                  Text(formatMomentTime(post.time), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]),
              ),
            ]),
            const SizedBox(height: 10),
            Text(post.text, style: const TextStyle(fontSize: 14.5, height: 1.45)),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 4),
            Row(children: [
              _MomentAction(
                icon: post.likedByMe ? Icons.favorite : Icons.favorite_border,
                label: formatCount(post.likes),
                active: post.likedByMe,
                onTap: () => state.toggleMomentLike(post),
              ),
              _MomentAction(
                icon: Icons.chat_bubble_outline,
                label: formatCount(post.comments.length),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MomentDetailScreen(post: post))),
              ),
              _MomentAction(
                icon: Icons.card_giftcard,
                label: post.gifts > 0 ? formatCount(post.gifts) : 'Gift',
                onTap: () => showMomentGiftSheet(context, state, post),
              ),
              const Spacer(),
              _MomentAction(
                icon: Icons.share_outlined,
                label: 'Share',
                onTap: () => showToast(context, 'Moment link copied'),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _MomentAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _MomentAction({required this.icon, required this.label, this.active = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.pink : AppColors.textMuted;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

enum _MomentFilter { all, following, events }

/// Reusable Moment feed (v1.7.0): the feed body (filter chips,
/// composer, posts) used both by [MomentScreen] and by the Event
/// tab's Moment tab. No page header of its own.
class MomentFeed extends StatefulWidget {
  const MomentFeed({super.key});

  @override
  State<MomentFeed> createState() => _MomentFeedState();
}

class _MomentFeedState extends State<MomentFeed> {
  _MomentFilter _filter = _MomentFilter.all;

  /// Extra demo posts shown above the user's own moments. Authors come
  /// from [Seed.topUsers]; the list is built once so like state survives
  /// rebuilds. (Kept local to this file — seed.dart is not modified.)
  late final List<MomentPost> _demoPosts = _buildDemoPosts();

  static List<MomentPost> _buildDemoPosts() {
    final users = Seed.topUsers();
    final now = DateTime.now();
    return [
      MomentPost(
        id: 'demo-m1',
        author: users[4],
        text: 'Good morning everyone! Singing live in my room tonight at 9 PM. Come join and request your favourite songs!',
        likes: 2840,
        gifts: 96,
        time: now.subtract(const Duration(minutes: 35)),
        comments: ['See you tonight!', 'Your voice is amazing'],
      ),
      MomentPost(
        id: 'demo-m2',
        author: users[5],
        text: 'PUBG squad night was wild! We won three matches in a row. Who is joining the next game?',
        likes: 1520,
        gifts: 41,
        time: now.subtract(const Duration(hours: 3)),
        comments: ['Count me in!', 'GG!'],
      ),
      MomentPost(
        id: 'demo-m3',
        author: users[6],
        text: 'New poetry night in the Love & Poetry room every Friday. Bring your favourite verses and a cup of chai.',
        likes: 968,
        gifts: 23,
        time: now.subtract(const Duration(hours: 8)),
      ),
      MomentPost(
        id: 'demo-m4',
        author: users[7],
        text: 'Just reached level 8! Thank you to everyone who sent gifts and supported me this week.',
        likes: 640,
        gifts: 57,
        time: now.subtract(const Duration(hours: 20)),
        comments: ['Congratulations!', 'Well deserved'],
      ),
    ];
  }

  /// All posts: demo posts first, then the user's moments from state.
  /// "Following" shows posts by hosts (the people you follow);
  /// "All" shows everything.
  List<MomentPost> _visiblePosts(AppState state) {
    final all = [..._demoPosts, ...state.moments];
    if (_filter == _MomentFilter.following) {
      return all.where((p) => p.author.isHost).toList();
    }
    return all;
  }

  void _openPublishSheet(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 18, right: 18, top: 18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            if (state.currentUser != null) UserAvatar(user: state.currentUser!, size: 40),
            const SizedBox(width: 10),
            const Text('Share a moment', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(ctx)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            autofocus: true,
            maxLines: 5,
            maxLength: 280,
            decoration: const InputDecoration(hintText: "What's happening? Share a moment with your friends..."),
          ),
          const SizedBox(height: 12),
          GoldButton(
            label: 'Post Moment',
            icon: Icons.send,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) {
                showToast(ctx, 'Write something first');
                return;
              }
              state.createMoment(ctrl.text);
              Navigator.pop(ctx);
              showToast(context, 'Moment posted');
            },
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  Widget _filterChip(String label, _MomentFilter value) {
    final selected = _filter == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _filter = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.pinkGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.6)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.deepPurple,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }

  IconData _eventIcon(String kind) => switch (kind) {
        'festival' => Icons.celebration,
        'cp' => Icons.favorite,
        'lucky' => Icons.star,
        'recharge' => Icons.monetization_on,
        _ => Icons.event,
      };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final posts = _visiblePosts(state);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Row(children: [
          _filterChip('All', _MomentFilter.all),
          const SizedBox(width: 8),
          _filterChip('Following', _MomentFilter.following),
          const SizedBox(width: 8),
          _filterChip('Events', _MomentFilter.events),
        ]),
      ),
      Expanded(
        child: _filter == _MomentFilter.events
            ? _buildEventsList(state)
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: posts.length + 1,
                itemBuilder: (_, i) {
                  if (i == 0) return _buildComposer(context, state);
                  return MomentPostCard(post: posts[i - 1]);
                },
              ),
      ),
    ]);
  }

  Widget _buildComposer(BuildContext context, AppState state) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openPublishSheet(context, state),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            if (state.currentUser != null) UserAvatar(user: state.currentUser!, size: 40) else const GlossyIcon(icon: Icons.person, size: 40),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Share a moment...', style: TextStyle(color: AppColors.textMuted, fontSize: 14.5)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(18)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add, color: Colors.white, size: 16),
                SizedBox(width: 2),
                Text('Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildEventsList(AppState state) {
    if (state.events.isEmpty) {
      return const Center(child: Text('No events right now', style: TextStyle(color: AppColors.textMuted)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: state.events.length,
      itemBuilder: (_, i) {
        final e = state.events[i];
        final daysLeft = e.endsAt.difference(DateTime.now()).inDays;
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: GlossyIcon(icon: _eventIcon(e.kind), size: 46, gradient: AppColors.blueGradient),
            title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(e.subtitle),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(11)),
              child: Text(daysLeft <= 0 ? 'Ending soon' : '$daysLeft days left', style: const TextStyle(color: AppColors.goldDark, fontSize: 11, fontWeight: FontWeight.w800)),
            ),
            onTap: () => showToast(context, '${e.title} — details coming soon'),
          ),
        );
      },
    );
  }
}

/// Moment tab root (Hoby-style social feed). Tab-root pattern copied from
/// [MessagesScreen]: a plain Container with the pastel gradient, sitting
/// inside the main shell's IndexedStack — no Scaffold of its own.
class MomentScreen extends StatelessWidget {
  const MomentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Moment', style: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.w800)),
                Text('Share moments with friends', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ])),
            ]),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
              child: const MomentFeed(),
            ),
          ),
        ]),
      ),
    );
  }
}
