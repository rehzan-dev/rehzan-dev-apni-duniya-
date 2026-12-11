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
class FriendProfileScreen extends StatelessWidget {
  final AppUser peer;
  const FriendProfileScreen({super.key, required this.peer});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final following = state.isFollowing(peer.id);
    final msgs = state.threads[peer.id] ?? [];
    return GradientScaffold(
      title: peer.name,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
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
