import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';

/// Private 1-to-1 chat matched to 20-chat.webp: AD + Coins header, gold-framed contact bar
/// with avatar, Online status & call/block actions, royal-blue incoming & hot-pink outgoing
/// message bubbles, and dark gold-rimmed input bar with mic, gift, and send buttons.
class ChatScreen extends StatefulWidget {
  final AppUser peer;
  const ChatScreen({super.key, required this.peer});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final msgs = state.threads[widget.peer.id] ?? [];
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(children: [
            RoyalBrandHeader(
              subtitle: 'Private Chat',
              trailing: RoyalCurrencyPill(
                icon: Icons.monetization_on_rounded,
                iconColor: AppColors.goldBright,
                text: 'Coins: ${formatCount(state.coins)}',
              ),
            ),
            // Gold-framed Contact Header matching 20-chat.webp
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: RoyalCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(children: [
                  UserAvatar(user: widget.peer, size: 42, showFrame: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.peer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                      const Row(children: [
                        Icon(Icons.circle, color: AppColors.success, size: 8),
                        SizedBox(width: 5),
                        Text('Online • Active now', style: TextStyle(color: AppColors.goldLight, fontSize: 11.5)),
                      ]),
                    ]),
                  ),
                  InkWell(
                    onTap: () => showToast(context, 'Voice call connects via live room'),
                    child: const GlossyIcon(icon: Icons.call_rounded, size: 36, gradient: AppColors.blueGradient),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.block_rounded, color: AppColors.danger, size: 21),
                    tooltip: 'Block user',
                    onPressed: () => showToast(context, '${widget.peer.name} blocked'),
                  ),
                ]),
              ),
            ),
            Expanded(
              child: msgs.isEmpty
                  ? const Center(child: Text('Say hello to start the chat', style: TextStyle(color: AppColors.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: msgs.length,
                      itemBuilder: (_, i) {
                        final m = msgs[i];
                        return Align(
                          alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
                            decoration: BoxDecoration(
                              gradient: m.mine ? AppColors.pinkGradient : AppColors.cardBlueGradient,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(m.mine ? 18 : 4),
                                bottomRight: Radius.circular(m.mine ? 4 : 18),
                              ),
                              border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.2),
                              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
                            ),
                            child: Text(m.text, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                          ),
                        );
                      },
                    ),
            ),
            // Dark gold-rimmed input dock matching 20-chat.webp
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGlassGradient,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.goldLight, width: 1.6),
                ),
                child: Row(children: [
                  InkWell(
                    onTap: () => showToast(context, 'Gallery'),
                    child: const GlossyIcon(icon: Icons.image_rounded, size: 36, gradient: AppColors.pinkGradient),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      ),
                      onSubmitted: (_) => _send(state),
                    ),
                  ),
                  InkWell(
                    onTap: () => showToast(context, 'Send a gift from voice room or profile'),
                    child: const GlossyIcon(icon: Icons.card_giftcard_rounded, size: 36, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _send(state),
                    child: const GlossyIcon(icon: Icons.send_rounded, size: 36, gradient: AppColors.blueGradient),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _send(AppState state) {
    if (_ctrl.text.trim().isEmpty) return;
    state.sendDirectMessage(widget.peer, _ctrl.text.trim());
    _ctrl.clear();
  }
}
