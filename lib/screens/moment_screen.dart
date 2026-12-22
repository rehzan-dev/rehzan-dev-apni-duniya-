import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/seed.dart';
import '../widgets/common.dart';
import '../widgets/brand_interaction.dart';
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
void showMomentGiftSheet(
  BuildContext context,
  AppState state,
  MomentPost post,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AssetIcon(
                  asset: 'assets/generated/icon_gift_gold.webp',
                  size: 30,
                  fallback: Icons.card_giftcard,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Send a gift to ${post.author.name}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Your balance: ${fmtMoney(state.coins)} coins',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: ListView(
                children: Seed.gifts
                    .map(
                      (g) => ListTile(
                        leading: GlossyIcon(
                          icon: giftIcon(g),
                          size: 40,
                          gradient: giftGradient(g),
                        ),
                        title: Text(
                          g.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('${fmtMoney(g.coinPrice)} coins'),
                        trailing: GoldButton(
                          label: 'Send',
                          compact: true,
                          onPressed: () {
                            Navigator.pop(ctx);
                            final err = state.sendGift(
                              gift: g,
                              receiver: post.author,
                              quantity: 1,
                            );
                            if (err != null) {
                              showToast(context, err);
                            } else {
                              post.gifts += 1;
                              showToast(
                                context,
                                '${g.name} sent to ${post.author.name}',
                              );
                            }
                          },
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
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
          ? () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MomentDetailScreen(post: post)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(user: post.author, size: 48, showFrame: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            post.author.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15.5,
                              color: AppColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (post.author.verified) ...[
                          const SizedBox(width: 4),
                          const AssetIcon(
                            asset: 'assets/generated/icon_verified_gold.webp',
                            size: 18,
                            fallback: Icons.verified,
                          ),
                        ],
                        const SizedBox(width: 6),
                        LevelChip(level: post.author.level),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          formatMomentTime(post.time),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          post.visibility == 'Private'
                              ? Icons.lock
                              : post.visibility == 'Followers'
                              ? Icons.people
                              : Icons.public,
                          size: 13,
                          color: AppColors.goldDeep,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          post.visibility,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (post.text.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              post.text,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.45,
                color: AppColors.textDark,
              ),
            ),
          ],
          if (post.photosBase64.isNotEmpty) ...[
            const SizedBox(height: 10),
            MomentPhotoGrid(photosBase64: post.photosBase64),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.goldBorderLight),
          const SizedBox(height: 4),
          Row(
            children: [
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
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MomentDetailScreen(post: post),
                  ),
                ),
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
            ],
          ),
        ],
      ),
    );
  }
}

/// Gallery photos on a moment card (client point 7): 1 photo full
/// width, 2 side by side, 3+ in a 3-column golden-bordered grid.
/// Tapping a photo opens it full-screen.
class MomentPhotoGrid extends StatelessWidget {
  final List<String> photosBase64;
  const MomentPhotoGrid({super.key, required this.photosBase64});

  @override
  Widget build(BuildContext context) {
    final count = photosBase64.length;
    final cols = count == 1 ? 1 : (count == 2 || count == 4 ? 2 : 3);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: count == 1 ? 16 / 10 : 1,
      ),
      itemBuilder: (_, i) {
        Uint8List? bytes;
        try {
          bytes = base64Decode(photosBase64[i]);
        } catch (_) {
          bytes = null;
        }
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: bytes == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _MomentPhotoViewer(bytes: bytes!),
                  ),
                ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.goldBorder, width: 1.6),
              color: AppColors.creamBg,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.5),
              child: bytes == null
                  ? const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.goldDeep,
                        size: 30,
                      ),
                    )
                  : Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      cacheWidth: 900,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.goldDeep,
                          size: 30,
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _MomentPhotoViewer extends StatelessWidget {
  final Uint8List bytes;
  const _MomentPhotoViewer({required this.bytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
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
  const _MomentAction({
    required this.asset,
    required this.fallback,
    this.iconOverride,
    required this.label,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.pink : AppColors.textDark;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 360 ? 3 : 8, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconOverride != null)
              Icon(iconOverride, size: 24, color: AppColors.pink)
            else
              AssetIcon(asset: asset, size: 24, fallback: fallback),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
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

  /// Extra demo posts shown BELOW the user's own moments. Authors come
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

  /// All posts (client point 8): state posts first — own newest
  /// post is at the very top (AppState inserts own posts at index 0
  /// and restores them above seed posts) — then the demo posts.
  /// The UI never re-sorts seed/demo posts above the user's own.
  /// "Recommend" shows everything; "Following" shows hosts plus
  /// your own posts; "Nearby" shows your country plus your own.
  List<MomentPost> _visiblePosts(AppState state) {
    final all = [...state.momentPosts, ..._demoPosts];
    final meId = state.currentUser?.id;
    bool isOwn(MomentPost p) => meId != null && p.authorId == meId;
    if (_filter == _MomentFilter.following) {
      return all.where((p) => isOwn(p) || p.author.isHost).toList();
    }
    if (_filter == _MomentFilter.nearby) {
      final me = state.currentUser;
      if (me == null) return all;
      final nearby = all
          .where((p) => isOwn(p) || p.author.countryCode == me.countryCode)
          .toList();
      return nearby.isEmpty ? all : nearby;
    }
    return all;
  }

  void _openPublishPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MomentPublishScreen()),
    );
  }

  /// Recommend / Following / Nearby pills (v2.0.0 client LEFT ref):
  /// selected = filled gold gradient with black bold text; unselected
  /// = white with golden border and black text.
  Widget _filterChip(String label, _MomentFilter value) {
    final selected = _filter == value;
    return Expanded(
      child: BrandInteraction(
        selected: selected,
        onTap: () => setState(() => _filter = value),
        child: AnimatedContainer(
          duration: AppMotion.duration(context),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.pinkGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.goldBorderLight,
              width: 1.25,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPurple.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textDark,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
              fontSize: 14.5,
            ),
          )),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final posts = _visiblePosts(state);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Row(
            children: [
              _filterChip('Recommend', _MomentFilter.recommend),
              const SizedBox(width: 8),
              _filterChip('Following', _MomentFilter.following),
              const SizedBox(width: 8),
              _filterChip('Nearby', _MomentFilter.nearby),
            ],
          ),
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
      ],
    );
  }

  /// Composer (v2.0.0 client LEFT ref): golden-bordered card,
  /// golden-ring avatar, "Share your moment...", golden "+ Post" pill.
  Widget _buildComposer(BuildContext context, AppState state) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      onTap: () => _openPublishPage(context),
      child: Row(
        children: [
          if (state.currentUser != null)
            UserAvatar(user: state.currentUser!, size: 44, showFrame: true)
          else
            const GlossyIcon(icon: Icons.person, size: 44),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Share your moment...',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GoldPillButton(
            label: '+ Post',
            onPressed: () => _openPublishPage(context),
          ),
        ],
      ),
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
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: const SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: GoldCard(
                padding: EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    AssetIcon(
                      asset: 'assets/generated/icon_camera_gold.webp',
                      size: 58,
                      fallback: Icons.photo_camera,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Moment',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Share moments with friends',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: MomentFeed()),
          ],
        ),
      ),
    );
  }
}

/// Hoby-style Moment publish page (client point 7): full page with
/// X close, golden Publish button top-right, Public/Followers/
/// Private selector, "What's new?" text, and a photo grid whose
/// + tile opens the gallery for MULTIPLE photos (images only, no
/// video). Selected photos can be removed with their X. Publish
/// saves through [AppState.addMomentPost] (photos as base64,
/// persisted) and the new post lands at the very top of the feed.
class MomentPublishScreen extends StatefulWidget {
  const MomentPublishScreen({super.key});

  @override
  State<MomentPublishScreen> createState() => _MomentPublishScreenState();
}

class _MomentPublishScreenState extends State<MomentPublishScreen> {
  final _textCtrl = TextEditingController();
  final _focusNode = FocusNode();
  final List<Uint8List> _photos = [];
  String _visibility = 'Public';
  bool _picking = false;
  bool _publishing = false;

  static const _visibilityOptions = ['Public', 'Followers', 'Private'];

  @override
  void dispose() {
    _textCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _canPublish =>
      !_publishing && (_textCtrl.text.trim().isNotEmpty || _photos.isNotEmpty);

  Future<void> _pickPhotos() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      // Gallery, images only (no video), as many as the user wants.
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );
      if (!mounted) return;
      if (result != null) {
        final picked = result.files
            .map((f) => f.bytes)
            .whereType<Uint8List>()
            .where((b) => b.isNotEmpty)
            .toList();
        if (picked.isEmpty && result.files.isNotEmpty) {
          showToast(context, 'Could not read those photos. Please try again.');
        } else if (picked.isNotEmpty) {
          setState(() => _photos.addAll(picked));
        }
      }
    } catch (_) {
      if (mounted) {
        showToast(context, 'Could not open the gallery. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _insertMention() {
    final text = _textCtrl.text;
    final sel = _textCtrl.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    // Add a space before @ when it would stick to the previous word.
    final needsSpace = start > 0 && !text[start - 1].contains(RegExp(r'\s'));
    final insert = needsSpace ? ' @' : '@';
    final newText = text.replaceRange(start, end, insert);
    _textCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
    _focusNode.requestFocus();
    setState(() {});
  }

  void _publish(AppState state) {
    if (!_canPublish) {
      showToast(context, 'Write something or add a photo first');
      return;
    }
    if (state.currentUser == null) {
      showToast(context, 'Please sign in to publish a moment');
      return;
    }
    setState(() => _publishing = true);
    final before = state.momentPosts.length;
    state.addMomentPost(
      text: _textCtrl.text.trim(),
      photosBase64: _photos.map(base64Encode).toList(),
      visibility: _visibility,
    );
    if (state.momentPosts.length <= before) {
      // Never fake success: the post really was not saved.
      setState(() => _publishing = false);
      showToast(context, 'Could not publish. Please try again.');
      return;
    }
    Navigator.pop(context);
    showToast(context, 'Moment published');
  }

  IconData get _visibilityIcon => switch (_visibility) {
    'Private' => Icons.lock,
    'Followers' => Icons.people,
    _ => Icons.public,
  };

  Widget _visibilitySelector() {
    return PopupMenuButton<String>(
      initialValue: _visibility,
      onSelected: (v) => setState(() => _visibility = v),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (_) => _visibilityOptions
          .map(
            (v) => PopupMenuItem<String>(
              value: v,
              child: Row(
                children: [
                  Icon(
                    v == 'Private'
                        ? Icons.lock
                        : v == 'Followers'
                        ? Icons.people
                        : Icons.public,
                    size: 18,
                    color: AppColors.goldDeep,
                  ),
                  const SizedBox(width: 8),
                  Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (v == _visibility) ...[
                    const Spacer(),
                    const Icon(
                      Icons.check,
                      size: 18,
                      color: AppColors.goldDeep,
                    ),
                  ],
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: AppColors.goldPillGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldDeep, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_visibilityIcon, size: 15, color: AppColors.textDark),
            const SizedBox(width: 5),
            Text(
              _visibility,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
                color: AppColors.textDark,
              ),
            ),
            const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.textDark),
          ],
        ),
      ),
    );
  }

  Widget _photoTile(int index) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.goldBorder, width: 1.6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.5),
              child: Image.memory(
                _photos[index],
                fit: BoxFit.cover,
                cacheWidth: 600,
              ),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _photos.removeAt(index)),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.goldBorder, width: 1.2),
              ),
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _addTile() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _picking ? null : _pickPhotos,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.creamBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.goldBorder, width: 1.8),
        ),
        child: _picking
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.goldDeep),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 34, color: AppColors.goldDeep),
                  SizedBox(height: 2),
                  Text(
                    'Add photo',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.goldDeep,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: X close left, golden Publish top-right.
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 14, 6),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 27,
                      color: AppColors.textDark,
                    ),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Publish Moment',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: _canPublish ? 1 : 0.45,
                    child: GoldPillButton(
                      label: _publishing ? 'Publishing...' : 'Publish',
                      fontSize: 14,
                      onPressed: () => _publish(state),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.goldBorderLight),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                children: [
                  Row(
                    children: [
                      if (me != null)
                        UserAvatar(user: me, size: 46, showFrame: true)
                      else
                        const GlossyIcon(icon: Icons.person, size: 46),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              me?.name ?? 'Guest',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15.5,
                                color: AppColors.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            _visibilitySelector(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _textCtrl,
                    focusNode: _focusNode,
                    autofocus: true,
                    minLines: 3,
                    maxLines: 8,
                    maxLength: 1000,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: AppColors.textDark,
                    ),
                    decoration: const InputDecoration(
                      hintText: "What's new?",
                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _photos.length + 1,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemBuilder: (_, i) =>
                        i < _photos.length ? _photoTile(i) : _addTile(),
                  ),
                  if (_photos.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_photos.length} photo${_photos.length == 1 ? '' : 's'} selected',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Bottom bar: @ mention + gallery.
            Container(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              decoration: const BoxDecoration(
                color: AppColors.creamBg,
                border: Border(
                  top: BorderSide(color: AppColors.goldBorderLight),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.alternate_email,
                      color: AppColors.goldDeep,
                      size: 26,
                    ),
                    tooltip: 'Mention someone',
                    onPressed: _insertMention,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.photo_library_outlined,
                      color: AppColors.goldDeep,
                      size: 26,
                    ),
                    tooltip: 'Add photos from gallery',
                    onPressed: _picking ? null : _pickPhotos,
                  ),
                  const Spacer(),
                  Text(
                    '${_textCtrl.text.length}/1000',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
