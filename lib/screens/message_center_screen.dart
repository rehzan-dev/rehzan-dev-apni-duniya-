import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';

/// Message Center (demo §5): 9 category chips, message list with unread
/// dots, detail view and Mark all read. (Private chats live on the
/// Messages tab; this is the notification-style center from the demo.)
class MessageCenterScreen extends StatefulWidget {
  const MessageCenterScreen({super.key});
  @override
  State<MessageCenterScreen> createState() => _MessageCenterScreenState();
}

class _MessageCenterScreenState extends State<MessageCenterScreen> {
  final List<CenterMessage> _messages = seedCenterMessages();
  String _category = 'All';

  int get _unread => _messages.where((m) => !m.read).length;

  @override
  Widget build(BuildContext context) {
    final shown = _category == 'All' ? _messages : _messages.where((m) => m.category == _category).toList();
    return GradientScaffold(
      title: 'Messages',
      body: Column(children: [
        // Summary card
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Message Center', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                Text('$_unread unread messages', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ])),
              TextButton(
                onPressed: () => setState(() {
                  for (final m in _messages) {
                    m.read = true;
                  }
                }),
                child: const Text('Mark all read'),
              ),
            ]),
          ),
        ),
        // Category chips
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.45,
          children: messageCategories.map((c) {
            final selected = _category == c;
            return InkWell(
              onTap: () => setState(() => _category = c),
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? AppColors.gold.withValues(alpha: 0.25) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: selected ? AppColors.goldDark : AppColors.purple.withValues(alpha: 0.15)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(c == 'All' ? Icons.mail : centerCategoryIcon(c), size: 21, color: AppColors.purple),
                  const SizedBox(height: 3),
                  Text(c, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ),
            );
          }).toList(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Align(alignment: Alignment.centerLeft, child: Text('All Messages', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
        ),
        Expanded(
          child: shown.isEmpty
              ? const Center(child: Text('No messages in this category', style: TextStyle(color: AppColors.textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final m = shown[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.purple.withValues(alpha: 0.1),
                          child: Icon(centerCategoryIcon(m.category), color: AppColors.purple, size: 21),
                        ),
                        title: Text(m.sender, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${m.title} — ${m.body}', maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(m.time, style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
                          const SizedBox(height: 5),
                          if (!m.read) Container(width: 9, height: 9, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                        ]),
                        onTap: () {
                          setState(() => m.read = true);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => _MessageDetail(message: m)));
                        },
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _MessageDetail extends StatelessWidget {
  final CenterMessage message;
  const _MessageDetail({required this.message});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Apni Duniya - Message Center',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              backgroundColor: AppColors.purple.withValues(alpha: 0.1),
              child: Icon(centerCategoryIcon(message.category), color: AppColors.purple),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(message.sender, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(message.time, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                showToast(context, 'Message deleted');
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Delete'),
            ),
          ]),
          const SizedBox(height: 14),
          Text(message.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 8),
          Text(message.body, style: const TextStyle(fontSize: 14.5, height: 1.45)),
        ]),
      ),
    );
  }
}
