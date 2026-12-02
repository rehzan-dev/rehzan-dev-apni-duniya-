import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';

/// Private 1-to-1 chat (Structure J2).
class ChatScreen extends StatefulWidget {
  final AppUser peer;
  const ChatScreen({super.key, required this.peer});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final msgs = state.threads[widget.peer.id] ?? [];
    return GradientScaffold(
      title: widget.peer.name,
      actions: [
        IconButton(icon: const Icon(Icons.block, color: Colors.white), tooltip: 'Block user', onPressed: () => showToast(context, '${widget.peer.name} blocked')),
      ],
      body: Column(children: [
        Expanded(
          child: msgs.isEmpty
              ? const Center(child: Text('Say hello to start the chat 👋', style: TextStyle(color: AppColors.textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: msgs.length,
                  itemBuilder: (_, i) {
                    final m = msgs[i];
                    return Align(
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
                    );
                  },
                ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.emoji_emotions_outlined, color: AppColors.textMuted), onPressed: () => showToast(context, 'Emoji picker')),
            Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(hintText: 'Type a message...', fillColor: AppColors.bgSoft))),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.purple),
              onPressed: () {
                if (_ctrl.text.trim().isEmpty) return;
                state.sendDirectMessage(widget.peer, _ctrl.text.trim());
                _ctrl.clear();
              },
            ),
          ]),
        ),
      ]),
    );
  }
}
