import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'chat_screen.dart';
import 'message_center_screen.dart';

/// Messages matched to 19-messages.webp: AD header, Messages gold ribbon,
/// pinned Apni Duniya Official / Message Center royal-blue gold-trimmed card,
/// and dark-purple gold-bordered conversation rows with pink unread badges.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return RoyalBackground(
      child: SafeArea(
        child: Column(children: [
          RoyalBrandHeader(
            showBack: false,
            subtitle: 'Inbox & Official Broadcasts',
            trailing: TextButton(
              onPressed: () => state.markAllMessagesRead(),
              child: const Text('Read All', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 12.5)),
            ),
          ),
          const Center(child: RoyalRibbon(text: 'MESSAGES', leadingIcon: Icons.chat_bubble_rounded)),
          const SizedBox(height: 10),
          Expanded(
            child: state.conversations.isEmpty
                ? const Center(child: Text('No messages yet', style: TextStyle(color: AppColors.textMuted)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 18),
                    itemCount: state.conversations.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        // Pinned Official Broadcast / Message Center card matching 19-messages.webp
                        return RoyalCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          gradient: AppColors.cardBlueGradient,
                          borderWidth: 2,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageCenterScreen())),
                          child: Row(children: [
                            const GlossyIcon(icon: Icons.verified_rounded, size: 48, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Apni Duniya Official', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900, fontSize: 15.5)),
                                Text('Official Broadcast • Message Center', style: TextStyle(color: Colors.white70, fontSize: 12)),
                              ]),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.goldLight)),
                              child: const Text('15', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
                            ),
                          ]),
                        );
                      }
                      final c = state.conversations[i - 1];
                      return RoyalCard(
                        margin: const EdgeInsets.only(bottom: 9),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        onTap: () {
                          state.openConversation(c);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: c.peer)));
                        },
                        child: Row(children: [
                          UserAvatar(user: c.peer, size: 48, showFrame: true),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(child: Text(c.peer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5))),
                                if (c.peer.verified) const Icon(Icons.verified, color: AppColors.goldBright, size: 15),
                              ]),
                              const SizedBox(height: 3),
                              Text(
                                c.lastMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: c.unread > 0 ? Colors.white : AppColors.textMuted, fontSize: 12.5, fontWeight: c.unread > 0 ? FontWeight.w700 : FontWeight.normal),
                              ),
                            ]),
                          ),
                          const SizedBox(width: 8),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text('${c.lastTime.hour}:${c.lastTime.minute.toString().padLeft(2, '0')}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11)),
                            const SizedBox(height: 4),
                            if (c.unread > 0)
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  gradient: AppColors.pinkGradient,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.goldLight, width: 1.2),
                                ),
                                alignment: Alignment.center,
                                child: Text('${c.unread}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                              ),
                          ]),
                        ]),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
