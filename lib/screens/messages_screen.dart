import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'message_center_screen.dart';

/// Message Center (Structure Module J).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Messages', style: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.w800)),
                Text('Your messages and notifications', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ])),
              TextButton(onPressed: () => state.markAllMessagesRead(), child: const Text('Mark all read', style: TextStyle(color: AppColors.goldDark))),
            ]),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
              child: state.conversations.isEmpty
                  ? const Center(child: Text('No messages yet', style: TextStyle(color: AppColors.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: state.conversations.length + 1,
                      itemBuilder: (_, i) {
                        if (i == 0) {
                          // Message Center entry (demo §5)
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
                        final c = state.conversations[i - 1];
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
                              Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: c.peer)));
                            },
                          ),
                        );
                      },
                    ),
            ),
          ),
        ]),
      ),
    );
  }
}
