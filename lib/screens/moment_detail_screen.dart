import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'moment_screen.dart';

/// Full view of one moment: the post, its like/comment/gift actions,
/// the comment list, and a comment input at the bottom.
class MomentDetailScreen extends StatefulWidget {
  final MomentPost post;
  const MomentDetailScreen({super.key, required this.post});

  @override
  State<MomentDetailScreen> createState() => _MomentDetailScreenState();
}

class _MomentDetailScreenState extends State<MomentDetailScreen> {
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _sendComment(AppState state) {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    state.commentOnMoment(widget.post, text);
    _commentCtrl.clear();
  }

  /// Comments are stored as "Name: text" — show the name bold.
  (String, String) _splitComment(String raw) {
    final idx = raw.indexOf(': ');
    if (idx <= 0) return ('', raw);
    return (raw.substring(0, idx), raw.substring(idx + 2));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final post = widget.post;
    return GradientScaffold(
      title: 'Moment',
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              MomentPostCard(post: post, tappable: false),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.chat_bubble_outline, color: AppColors.purple, size: 19),
                const SizedBox(width: 6),
                Text(
                  'Comments (${post.comments.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.deepPurple),
                ),
                const Spacer(),
                Text('${formatCount(post.likes)} likes  ·  ${formatCount(post.gifts)} gifts', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              ]),
              const SizedBox(height: 10),
              if (post.comments.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No comments yet. Be the first to comment!', style: TextStyle(color: AppColors.textMuted)),
                  ),
                )
              else
                ...post.comments.map((c) {
                  final (name, text) = _splitComment(c);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const CircleAvatar(backgroundColor: AppColors.lavender, child: Icon(Icons.person, color: AppColors.purple, size: 20)),
                      title: name.isEmpty
                          ? null
                          : Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      subtitle: Text(text, style: const TextStyle(fontSize: 14)),
                    ),
                  );
                }),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.gold.withValues(alpha: 0.4))),
          ),
          child: SafeArea(
            top: false,
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _commentCtrl,
                  decoration: const InputDecoration(hintText: 'Write a comment...'),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendComment(state),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Send gift',
                icon: const GlossyIcon(icon: Icons.card_giftcard, size: 42),
                onPressed: () => showMomentGiftSheet(context, state, post),
              ),
              const SizedBox(width: 4),
              GoldButton(label: 'Send', icon: Icons.send, compact: true, onPressed: () => _sendComment(state)),
            ]),
          ),
        ),
      ]),
    );
  }
}
