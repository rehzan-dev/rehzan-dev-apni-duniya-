import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

/// Friend profile detail (v1.8.0 — tap a friend's message in the
/// Message tab): the friend's DP, name, ID (with copy), a
/// Follow/Unfollow toggle button, then that friend's messages below
/// (the same thread ChatScreen shows, read-only here). A "Message"
/// button at the bottom opens the chat.
/// v2.1.0 (client points 12–14 consistency): small shining
/// Sending + Receiving badges, real role tag(s) beside them and
/// the achieved-tags line below — only data actually present on
/// the peer, nothing invented.
class FriendProfileScreen extends StatelessWidget {
  final AppUser peer;
  const FriendProfileScreen({super.key, required this.peer});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final following = state.isFollowing(peer.id);
    final msgs = state.threads[peer.id] ?? [];
    // Role tags from the peer's real role flags only.
    final roleTags = <String>[
      if (peer.isAgencyOwner) 'Agency',
      if (peer.isCoinSeller) 'Coin Seller',
      if (peer.isOfficial) 'Official',
    ];
    // Achieved tags actually present on the peer (role tags are
    // shown beside the badges, so they are not repeated here).
    final achievedTags =
        peer.tags.where((t) => !roleTags.contains(t)).toList();
    return GradientScaffold(
      title: peer.name,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: AppColors.goldCardBorder(width: 2.5)),
          child: Column(children: [
            UserAvatar(user: peer, size: 84, showFrame: true),
            const SizedBox(height: 10),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(peer.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              if (peer.verified) ...[const SizedBox(width: 5), const Icon(Icons.verified, color: AppColors.gold, size: 18)],
            ]),
            const SizedBox(height: 4),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text('ID: ${peer.id}', style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: peer.id));
                  showToast(context, 'ID copied');
                },
                child: const Icon(Icons.copy, size: 15, color: AppColors.goldDark),
              ),
            ]),
            const SizedBox(height: 6),
            CountryBadge(code: peer.countryCode, size: 26),
            const SizedBox(height: 8),
            // Small Sending + Receiving badges + role tag(s).
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SmallLevelBadge(level: peer.sendingLevel, sending: true),
                SmallLevelBadge(level: peer.receivingLevel, sending: false),
                ...roleTags.map((t) => RoleTagChip(label: t)),
              ],
            ),
            // Achieved-tags line — only when the peer has tags.
            if (achievedTags.isNotEmpty) ...[
              const SizedBox(height: 8),
              TagsLine(tags: achievedTags),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: GoldButton(
                label: following ? 'Unfollow' : 'Follow',
                onPressed: () {
                  state.toggleFollow(peer.id);
                  showToast(context, following ? 'Unfollowed ${peer.name}' : 'Following ${peer.name}');
                },
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Messages', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        if (msgs.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('No messages yet', style: TextStyle(color: AppColors.textMuted)))))
        else
          ...msgs.map((m) => Align(
                alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                  decoration: BoxDecoration(
                    color: m.mine ? AppColors.purple : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(m.text, style: TextStyle(color: m.mine ? Colors.white : AppColors.textDark, fontSize: 14.5)),
                ),
              )),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: 'Message',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: peer))),
          ),
        ),
      ]),
    );
  }
}
