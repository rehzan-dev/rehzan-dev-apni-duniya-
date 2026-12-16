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
            const AssetIcon(asset: 'assets/generated/icon_gift_gold.webp', size: 30, fallback: Icons.card_giftcard),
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
    // v2.0.0 client LEFT ref: white GoldCard (thick golden border),
    // golden-ring avatar, bold black name + golden verified + level
    // chip, golden heart/comment/gift/share action icons.
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      onTap: tappable
          ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => MomentDetailScreen(post: post)))
          : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          UserAvatar(user: post.author, size: 48, showFrame: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(post.author.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: Colors.black), overflow: TextOverflow.ellipsis)),
                if (post.author.verified) ...[const SizedBox(width: 4), const AssetIcon(asset: 'assets/generated/icon_verified_gold.webp', size: 18, fallback: Icons.verified)],
                const SizedBox(width: 6),
                LevelChip(level: post.author.level),
              ]),
              const SizedBox(height: 2),
              Text(formatMomentTime(post.time), style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Text(post.text, style: const TextStyle(fontSize: 14.5, height: 1.45, color: Colors.black)),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.goldBorderLight),
        const SizedBox(height: 4),
        Row(children: [
          _MomentAction(
            asset: 'assets/generated/icon_heart_gold.webp',
            fallback: Icons.favorite_border,
            // Liked state stays visible: filled pink heart.
            iconOverride: post.likedByMe ? Icons.favorite : null,
            label: formatCount(post.likes),
            active: post.likedByMe,
            onTap: () => state.toggleMomentLike(post),
          ),
          _MomentAction(
            asset: 'assets/generated/icon_comment_gold.webp',
            fallback: Icons.chat_bubble_outline,
            label: formatCount(post.comments.length),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MomentDetailScreen(post: post))),
          ),
          _MomentAction(
            asset: 'assets/generated/icon_gift_gold.webp',
            fallback: Icons.card_giftcard,
            label: post.gifts > 0 ? formatCount(post.gifts) : 'Gift',
            onTap: () => showMomentGiftSheet(context, state, post),
          ),
          const Spacer(),
          _MomentAction(
            asset: 'assets/generated/icon_share_gold.webp',
            fallback: Icons.share_outlined,
            label: 'Share',
            onTap: () => showToast(context, 'Moment link copied'),
          ),
        ]),
      ]),
    );
  }
}

class _MomentAction extends StatelessWidget {
  final String asset;
  final IconData fallback;
  final IconData? iconOverride;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _MomentAction({required this.asset, required this.fallback, this.iconOverride, required this.label, this.active = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.pink : Colors.black;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (iconOverride != null)
            Icon(iconOverride, size: 24, color: AppColors.pink)
          else
            AssetIcon(asset: asset, size: 24, fallback: fallback),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 13.5, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

enum _MomentFilter { recommend, following, nearby }

/// Reusable Moment feed (v1.8.0): the feed body (filter chips,
/// composer, posts) used by [MomentScreen]. No page header of its own.
class MomentFeed extends StatefulWidget {
  const MomentFeed({super.key});

  @override
  State<MomentFeed> createState() => _MomentFeedState();
}

class _MomentFeedState extends State<MomentFeed> {
  _MomentFilter _filter = _MomentFilter.recommend;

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
  /// "Recommend" shows everything; "Following" shows posts by hosts
  /// (the people you follow); "Nearby" shows posts by authors from the
  /// signed-in user's own country.
  List<MomentPost> _visiblePosts(AppState state) {
    final all = [..._demoPosts, ...state.moments];
    if (_filter == _MomentFilter.following) {
      return all.where((p) => p.author.isHost).toList();
    }
    if (_filter == _MomentFilter.nearby) {
      final me = state.currentUser;
      if (me == null) return all;
      final nearby = all.where((p) => p.author.countryCode == me.countryCode).toList();
      return nearby.isEmpty ? all : nearby;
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
            if (state.currentUser != null) UserAvatar(user: state.currentUser!, size: 40, showFrame: true),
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

  /// Recommend / Following / Nearby pills (v2.0.0 client LEFT ref):
  /// selected = filled gold gradient with black bold text; unselected
  /// = white with golden border and black text.
  Widget _filterChip(String label, _MomentFilter value) {
    final selected = _filter == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => setState(() => _filter = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.goldPillGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? AppColors.goldDeep : AppColors.goldBorder, width: 2),
            boxShadow: [BoxShadow(color: AppColors.goldBorder.withValues(alpha: 0.22), blurRadius: 6, offset: const Offset(0, 3))],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.black,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
              fontSize: 14.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final posts = _visiblePosts(state);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Row(children: [
          _filterChip('Recommend', _MomentFilter.recommend),
          const SizedBox(width: 8),
          _filterChip('Following', _MomentFilter.following),
          const SizedBox(width: 8),
          _filterChip('Nearby', _MomentFilter.nearby),
        ]),
      ),
      Expanded(
        child: ListView.builder(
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

  /// Composer (v2.0.0 client LEFT ref): golden-bordered card,
  /// golden-ring avatar, "Share your moment...", golden "+ Post" pill.
  Widget _buildComposer(BuildContext context, AppState state) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      onTap: () => _openPublishSheet(context, state),
      child: Row(children: [
        if (state.currentUser != null) UserAvatar(user: state.currentUser!, size: 44, showFrame: true) else const GlossyIcon(icon: Icons.person, size: 44),
        const SizedBox(width: 10),
        const Expanded(
          child: Text('Share your moment...', style: TextStyle(color: AppColors.textMuted, fontSize: 14.5, fontWeight: FontWeight.w600)),
        ),
        GoldPillButton(label: '+ Post', onPressed: () => _openPublishSheet(context, state)),
      ]),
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
    // v2.0.0 (client req 5+6): ONLY the Moment header card — golden
    // camera card "Moment / Share moments with friends". No
    // Mine/Popular/Events header and no Events underline on this tab.
    return Container(
      color: Colors.white,
      child: const SafeArea(
        child: Column(children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: GoldCard(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(children: [
                AssetIcon(asset: 'assets/generated/icon_camera_gold.webp', size: 58, fallback: Icons.photo_camera),
                SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Moment', style: TextStyle(color: Colors.black, fontSize: 26, fontWeight: FontWeight.w900)),
                  SizedBox(height: 2),
                  Text('Share moments with friends', style: TextStyle(color: AppColors.textDark, fontSize: 13.5, fontWeight: FontWeight.w600)),
                ])),
              ]),
            ),
          ),
          Expanded(child: MomentFeed()),
        ]),
      ),
    );
  }
}
