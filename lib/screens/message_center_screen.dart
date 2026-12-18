import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';

/// v2.1.0 (client points 9/10) — the old 9-category page
/// (All/Friends/System/App/Coins/Target/Events/Games/Level Up) is
/// DELETED. Each row on the Message tab now opens ONLY its own
/// thread: Official, Message Center, or System Notification.
/// Messages are the real [InboxMessage]s created by actual in-app
/// events (reward claimed, item/frame received, agency joined,
/// payment pending…) via [AppState.addInboxMessage] — no demo
/// messages are seeded here.
class InboxThreadScreen extends StatefulWidget {
  final InboxThread thread;
  const InboxThreadScreen({super.key, required this.thread});

  @override
  State<InboxThreadScreen> createState() => _InboxThreadScreenState();
}

/// Back-compat entry point (voice-room mail button, older routes):
/// opens the Message Center thread by default, or [thread] when given.
class MessageCenterScreen extends StatelessWidget {
  final InboxThread thread;
  const MessageCenterScreen({
    super.key,
    this.thread = InboxThread.messageCenter,
  });

  @override
  Widget build(BuildContext context) => InboxThreadScreen(thread: thread);
}

String inboxThreadTitle(InboxThread t) => switch (t) {
  InboxThread.official => 'Apni Duniya Official',
  InboxThread.messageCenter => 'Message Center',
  InboxThread.system => 'System Notification',
};

String _threadIconAsset(InboxThread t) => switch (t) {
  InboxThread.official => 'assets/generated/icon_official_medallion.webp',
  InboxThread.messageCenter => 'assets/generated/icon_envelope_purple.webp',
  InboxThread.system => 'assets/generated/icon_bell_blue.webp',
};

IconData _threadFallbackIcon(InboxThread t) => switch (t) {
  InboxThread.official => Icons.campaign,
  InboxThread.messageCenter => Icons.mail,
  InboxThread.system => Icons.notifications,
};

/// "10:25 PM" today, "Yesterday 10:25 PM", else "12 Dec 2026, 10:25 PM".
String formatInboxTime(DateTime t) {
  final now = DateTime.now();
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final ampm = t.hour < 12 ? 'AM' : 'PM';
  final hm = '$hour12:${t.minute.toString().padLeft(2, '0')} $ampm';
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final diffDays = today.difference(day).inDays;
  if (diffDays == 0) return hm;
  if (diffDays == 1) return 'Yesterday, $hm';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${t.day} ${months[t.month - 1]} ${t.year}, $hm';
}

class _InboxThreadScreenState extends State<InboxThreadScreen> {
  /// Ids that were unread when the thread was opened — they keep
  /// their gold highlight for this visit even though opening the
  /// thread marks everything read for real.
  Set<String> _wasUnread = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppState>();
      _wasUnread = state
          .messagesFor(widget.thread)
          .where((m) => !m.read)
          .map((m) => m.id)
          .toSet();
      state.markThreadRead(widget.thread);
      if (mounted) setState(() {});
    });
  }

  String get _emptyText => switch (widget.thread) {
    InboxThread.official => 'No official announcements yet.',
    InboxThread.messageCenter =>
      'No messages yet. Task and payment updates will appear here.',
    InboxThread.system => 'No system notifications yet. Rewards, frames and other items you receive will appear here.',
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final messages = state.messagesFor(widget.thread);
    final cpFrom = widget.thread == InboxThread.system
        ? state.cpRequestFrom
        : null;
    return GradientScaffold(
      title: inboxThreadTitle(widget.thread),
      headerGradient: AppColors.goldGradient,
      headerColor: AppColors.goldText,
      actions: [
        IconButton(
          icon: const Icon(Icons.done_all, color: AppColors.goldText),
          tooltip: 'Mark all read',
          onPressed: () {
            state.markThreadRead(widget.thread);
            setState(() => _wasUnread = {});
            showToast(context, 'All messages marked as read');
          },
        ),
      ],
      body: Container(
        color: AppColors.creamBg,
        child: (messages.isEmpty && cpFrom == null)
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AssetIcon(
                        asset: _threadIconAsset(widget.thread),
                        size: 72,
                        fallback: _threadFallbackIcon(widget.thread),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _emptyText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                itemCount: messages.length + (cpFrom != null ? 1 : 0),
                itemBuilder: (_, i) {
                  if (cpFrom != null && i == 0) {
                    return _cpRequestCard(context, state, cpFrom);
                  }
                  final m = messages[i - (cpFrom != null ? 1 : 0)];
                  return _messageCard(m);
                },
              ),
      ),
    );
  }

  /// A real pending CP request surfaces at the top of the System
  /// Notification thread with working Accept / Decline.
  Widget _cpRequestCard(BuildContext context, AppState state, AppUser from) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(user: from, size: 48, showFrame: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CP Request',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${from.name} wants to be your CP with you.',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF555555),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    state.declineCp();
                    showToast(context, 'CP request declined');
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppColors.goldBorder,
                      width: 1.6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Decline',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GoldButton(
                  label: 'Accept',
                  compact: true,
                  onPressed: () {
                    state.acceptCp();
                    showToast(context, 'CP partnership started — Level 1');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _messageCard(InboxMessage m) {
    final wasUnread = _wasUnread.contains(m.id);
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AssetIcon(
            asset: _threadIconAsset(widget.thread),
            size: 46,
            fallback: _threadFallbackIcon(widget.thread),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        m.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: Colors.black,
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (wasUnread) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldBorder,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (m.body.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    m.body,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF444444),
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 7),
                Text(
                  formatInboxTime(m.time),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
