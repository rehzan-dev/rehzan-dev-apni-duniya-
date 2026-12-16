import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'friend_profile_screen.dart';
import 'message_center_screen.dart';

/// Message tab (v2.0.0 client golden design): white/cream page,
/// Message / Friends bold tabs with thick golden underline, purple
/// bell + add-friend icons, golden "Mark all read" pill, and every
/// row a white card with a THICK golden border and a big icon.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  int _tab = 0; // 0 Message, 1 Friends
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Container(
      decoration: const BoxDecoration(color: AppColors.creamBg),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
            child: Row(children: [
              _topTab('Message', 0),
              const SizedBox(width: 20),
              _topTab('Friends', 1),
              const Spacer(),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                icon: Badge(
                  isLabelVisible: state.unreadNotifications > 0,
                  backgroundColor: Colors.red,
                  label: Text('${state.unreadNotifications}'),
                  child: const Icon(Icons.notifications, color: Color(0xFF7B1FA2), size: 28),
                ),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                icon: const Icon(Icons.person_add, color: Color(0xFF7B1FA2), size: 28),
                tooltip: 'Add friend',
                onPressed: () => showToast(context, 'Search a user by ID to add them as a friend'),
              ),
              const SizedBox(width: 4),
              GoldPillButton(label: 'Mark all read', fontSize: 12.5, onPressed: () => state.markAllMessagesRead()),
            ]),
          ),
          Expanded(child: _tab == 0 ? _messageTab(context, state) : _friendsTab(context, state)),
        ]),
      ),
    );
  }

  Widget _topTab(String label, int index) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: IntrinsicWidth(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: selected ? Colors.black : AppColors.textMuted)),
          const SizedBox(height: 3),
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: selected ? AppColors.goldPillGradient : null,
              color: selected ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ]),
      ),
    );
  }

  /// Red unread badge with golden ring (reference style).
  Widget _unreadBadge(int count) => Container(
        constraints: const BoxConstraints(minWidth: 27, minHeight: 27),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.goldBorder, width: 1.6),
        ),
        alignment: Alignment.center,
        child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w900)),
      );

  /// One golden-bordered message row (reference LEFT design).
  Widget _row({
    required Widget leading,
    required String title,
    required String subtitle,
    Widget? trailing,
    bool verified = false,
    bool boldSubtitle = false,
    required VoidCallback onTap,
  }) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16.5, color: Colors.black),
                    overflow: TextOverflow.ellipsis),
              ),
              if (verified) ...[
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: AppColors.goldDark, size: 16),
              ],
            ]),
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF555555),
                  fontWeight: boldSubtitle ? FontWeight.w700 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2),
          ]),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing],
      ]),
    );
  }

  Widget _messageTab(BuildContext context, AppState state) {
    // CP request (if any) surfaces as a System Notification row.
    final cpFrom = state.cpRequestFrom;
    // v1.8.0 order (client): 1. Apni Duniya Official at the very top,
    // 2. Message Center, 3. System Notification, then friends' messages.
    // v2.0.0 — duplicate Official conversation removed from state;
    // Official stays only at the top (do not re-add).
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      itemCount: state.conversations.length + 3,
      itemBuilder: (_, i) {
        if (i == 0) {
          return _row(
            leading: const AssetIcon(asset: 'assets/generated/icon_official_medallion.webp', size: 58, fallback: Icons.campaign),
            title: 'Apni Duniya Official',
            subtitle: 'Official Announcement',
            trailing: const Text('10:25 PM', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
          );
        }
        if (i == 1) {
          return _row(
            leading: const AssetIcon(asset: 'assets/generated/icon_envelope_purple.webp', size: 58, fallback: Icons.mail),
            title: 'Message Center',
            subtitle: 'System, coins, target, events & level messages',
            trailing: _unreadBadge(15),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
          );
        }
        if (i == 2) {
          return _row(
            leading: const AssetIcon(asset: 'assets/generated/icon_bell_blue.webp', size: 58, fallback: Icons.notifications),
            title: 'System Notification',
            subtitle: cpFrom == null ? 'Joined the agency successfully' : '${cpFrom.name} wants to be your CP with you',
            trailing: _unreadBadge(state.unreadNotifications),
            onTap: () {
              if (cpFrom != null) {
                showDialog(context: context, builder: (ctx) => AlertDialog(
                  title: const Text('CP Request'),
                  content: Text('${cpFrom.name} wants to be your CP with you. Accept?'),
                  actions: [
                    TextButton(onPressed: () { state.declineCp(); Navigator.pop(ctx); }, child: const Text('Decline')),
                    TextButton(onPressed: () { state.acceptCp(); Navigator.pop(ctx); showToast(context, 'CP partnership started — Level 1'); }, child: const Text('Accept')),
                  ],
                ));
              } else {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen()));
              }
            },
          );
        }
        final c = state.conversations[i - 3];
        return _row(
          leading: UserAvatar(user: c.peer, size: 56, showFrame: true),
          title: c.peer.name,
          verified: c.peer.verified,
          subtitle: c.lastMessage,
          boldSubtitle: c.unread > 0,
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${c.lastTime.hour}:${c.lastTime.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            if (c.unread > 0) ...[
              const SizedBox(height: 4),
              _unreadBadge(c.unread),
            ],
          ]),
          onTap: () {
            state.openConversation(c);
            // v1.8.0 — a friend's message opens their profile detail
            // (DP, name, ID, Follow/Unfollow, then their messages).
            Navigator.push(context, MaterialPageRoute(builder: (_) => FriendProfileScreen(peer: c.peer)));
          },
        );
      },
    );
  }

  Widget _friendsTab(BuildContext context, AppState state) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final peers = state.conversations.map((c) => c.peer).toList();
    final shown = q.isEmpty ? peers : peers.where((u) => u.name.toLowerCase().contains(q) || u.id.contains(q)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(12, 6, 12, 12), children: [
      Row(children: [
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search by name or ID',
              prefixIcon: const Icon(Icons.search, color: AppColors.goldDeep),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.goldBorder, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.goldDeep, width: 2),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 10),
        GoldPillButton(label: 'New Friend', onPressed: () => showToast(context, 'Search a user by ID to add them as a friend')),
      ]),
      const SizedBox(height: 12),
      if (shown.isEmpty)
        const GoldCard(child: Padding(padding: EdgeInsets.all(10), child: Center(child: Text('No friends found', style: TextStyle(color: AppColors.textMuted))))),
      ...shown.map((u) => GoldCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              UserAvatar(user: u, size: 56, showFrame: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('ID: ${u.id}', style: const TextStyle(fontSize: 13, color: Color(0xFF555555))),
                ]),
              ),
              // v1.8.0 — real Follow/Unfollow state (was a toast only).
              TextButton(
                onPressed: () {
                  state.toggleFollow(u.id);
                  showToast(context, state.isFollowing(u.id) ? 'You are now following ${u.name}' : 'Unfollowed ${u.name}');
                },
                child: Text(state.isFollowing(u.id) ? 'Unfollow' : 'Follow',
                    style: const TextStyle(color: Color(0xFF7B1FA2), fontWeight: FontWeight.w800)),
              ),
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFF7B1FA2)),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u)));
                },
              ),
            ]),
          )),
    ]);
  }
}
