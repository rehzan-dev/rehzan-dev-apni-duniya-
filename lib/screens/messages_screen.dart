import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'friend_profile_screen.dart';
import 'message_center_screen.dart';

/// Message tab (v1.7.0 restyle): cream background, top tabs
/// Message / Friends, bell + add-friend icons top-right.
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
      decoration: const BoxDecoration(color: Color(0xFFFFF9EC)),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(children: [
              _topTab('Message', 0),
              const SizedBox(width: 22),
              _topTab('Friends', 1),
              const Spacer(),
              IconButton(
                icon: Badge(isLabelVisible: state.unreadNotifications > 0, label: Text('${state.unreadNotifications}'), child: const Icon(Icons.notifications_outlined, color: AppColors.deepPurple)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.person_add_outlined, color: AppColors.deepPurple),
                tooltip: 'Add friend',
                onPressed: () => showToast(context, 'Search a user by ID to add them as a friend'),
              ),
              TextButton(onPressed: () => state.markAllMessagesRead(), child: const Text('Mark all read', style: TextStyle(color: AppColors.goldDark))),
            ]),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
              child: _tab == 0 ? _messageTab(context, state) : _friendsTab(context, state),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _topTab(String label, int index) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Column(children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: selected ? AppColors.textDark : AppColors.textMuted)),
        const SizedBox(height: 3),
        Container(height: 3, width: 34, decoration: BoxDecoration(color: selected ? AppColors.goldDark : Colors.transparent, borderRadius: BorderRadius.circular(2))),
      ]),
    );
  }

  Widget _messageTab(BuildContext context, AppState state) {
    // CP request (if any) surfaces as a System Notification row.
    final cpFrom = state.cpRequestFrom;
    // v1.8.0 order (client): 1. Apni Duniya Official at the very top,
    // 2. Message Center, 3. System Notification, then friends' messages.
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: state.conversations.length + 3,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle), child: const Icon(Icons.local_fire_department, color: Colors.white, size: 20)),
              title: const Text('Apni Duniya Official', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Official Announcement'),
              trailing: const Text('10:25 PM', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
            ),
          );
        }
        if (i == 1) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: AppColors.purple, child: Icon(Icons.mail, color: Colors.white, size: 21)),
              title: const Text('Message Center', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('System, coins, target, events & level messages'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(11)),
                child: const Text('15', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
              ),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
            ),
          );
        }
        if (i == 2) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: const BoxDecoration(color: AppColors.royalBlue, shape: BoxShape.circle), child: const Icon(Icons.notifications, color: Colors.white, size: 20)),
              title: const Text('System Notification', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(cpFrom == null ? 'Joined the agency successfully' : '${cpFrom.name} wants to be your CP with you'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(11)),
                child: Text('${state.unreadNotifications}', style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
              ),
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
            ),
          );
        }
        final c = state.conversations[i - 3];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: UserAvatar(user: c.peer, size: 48),
            title: Row(children: [
              Expanded(child: Text(c.peer.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
              if (c.peer.verified) const Icon(Icons.verified, color: AppColors.gold, size: 15),
            ]),
            subtitle: Text(c.lastMessage, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: c.unread > 0 ? FontWeight.w700 : FontWeight.normal)),
            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${c.lastTime.hour}:${c.lastTime.minute.toString().padLeft(2, '0')}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              if (c.unread > 0)
                Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: const BoxDecoration(color: Colors.red, borderRadius: BorderRadius.all(Radius.circular(10))),
                    child: Text('${c.unread}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
            ]),
            onTap: () {
              state.openConversation(c);
              // v1.8.0 — a friend's message opens their profile detail
              // (DP, name, ID, Follow/Unfollow, then their messages).
              Navigator.push(context, MaterialPageRoute(builder: (_) => FriendProfileScreen(peer: c.peer)));
            },
          ),
        );
      },
    );
  }

  Widget _friendsTab(BuildContext context, AppState state) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final peers = state.conversations.map((c) => c.peer).toList();
    final shown = q.isEmpty ? peers : peers.where((u) => u.name.toLowerCase().contains(q) || u.id.contains(q)).toList();
    return ListView(padding: const EdgeInsets.all(12), children: [
      Row(children: [
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            decoration: const InputDecoration(hintText: 'Search by name or ID', prefixIcon: Icon(Icons.search)),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 10),
        GoldButton(label: 'New Friend', compact: true, onPressed: () => showToast(context, 'Search a user by ID to add them as a friend')),
      ]),
      const SizedBox(height: 12),
      if (shown.isEmpty)
        const Card(child: Padding(padding: EdgeInsets.all(22), child: Center(child: Text('No friends found', style: TextStyle(color: AppColors.textMuted))))),
      ...shown.map((u) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: UserAvatar(user: u, size: 48),
              title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('ID: ${u.id}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                // v1.8.0 — real Follow/Unfollow state (was a toast only).
                TextButton(
                  onPressed: () {
                    state.toggleFollow(u.id);
                    showToast(context, state.isFollowing(u.id) ? 'You are now following ${u.name}' : 'Unfollowed ${u.name}');
                  },
                  child: Text(state.isFollowing(u.id) ? 'Unfollow' : 'Follow'),
                ),
                IconButton(icon: const Icon(Icons.chat_bubble_outline, color: AppColors.purple), onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u)));
                }),
              ]),
            ),
          )),
    ]);
  }
}
