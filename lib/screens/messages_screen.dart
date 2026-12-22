import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/brand_interaction.dart';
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
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _topTab('Message', 0),
                          const SizedBox(width: 16),
                          _topTab('Friends', 1),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 38,
                      minHeight: 38,
                    ),
                    icon: Badge(
                      isLabelVisible: state.unreadCount(InboxThread.system) > 0,
                      backgroundColor: AppColors.danger,
                      label: Text('${state.unreadCount(InboxThread.system)}'),
                      child: const Icon(
                        Icons.notifications,
                        color: AppColors.deepPurple,
                        size: 28,
                      ),
                    ),
                    // Bell = System Notification thread only (point 9).
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const InboxThreadScreen(thread: InboxThread.system),
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 38,
                      minHeight: 38,
                    ),
                    icon: const Icon(
                      Icons.person_add,
                      color: AppColors.deepPurple,
                      size: 28,
                    ),
                    tooltip: 'Add friend',
                    onPressed: () => showToast(
                      context,
                      'Search a user by ID to add them as a friend',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Builder(
                    builder: (context) {
                      void markRead() {
                        // Real mark-all: friend chats + all three threads.
                        final hadUnread =
                            state.unreadMessages > 0 ||
                            InboxThread.values.any(
                              (t) => state.unreadCount(t) > 0,
                            );
                        state.markAllMessagesRead();
                        for (final t in InboxThread.values) {
                          state.markThreadRead(t);
                        }
                        showToast(
                          context,
                          hadUnread
                              ? 'All messages marked as read'
                              : 'No unread messages',
                        );
                      }

                      if (MediaQuery.sizeOf(context).width < 390 ||
                          MediaQuery.textScalerOf(context).scale(14) > 15) {
                        return IconButton(
                          tooltip: 'Mark all read',
                          icon: const Icon(
                            Icons.done_all,
                            color: AppColors.primary,
                          ),
                          onPressed: markRead,
                        );
                      }
                      return GoldPillButton(
                        label: 'Mark all read',
                        fontSize: 12.5,
                        onPressed: markRead,
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: _tab == 0
                  ? _messageTab(context, state)
                  : _friendsTab(context, state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topTab(String label, int index) {
    final selected = _tab == index;
    return BrandInteraction(
      selected: selected,
      onTap: () => setState(() => _tab = index),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: selected ? AppColors.goldPillGradient : null,
                color: selected ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Red unread badge with golden ring (reference style).
  Widget _unreadBadge(int count) => Container(
    constraints: const BoxConstraints(minWidth: 27, minHeight: 27),
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: AppColors.danger,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.goldBorder, width: 1.6),
    ),
    alignment: Alignment.center,
    child: Text(
      '$count',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12.5,
        fontWeight: FontWeight.w900,
      ),
    ),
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
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16.5,
                          color: AppColors.textDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (verified) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified,
                        color: AppColors.goldDark,
                        size: 16,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: const Color(0xFF555555),
                    fontWeight: boldSubtitle
                        ? FontWeight.w700
                        : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }

  /// Trailing time + real unread badge for one inbox thread row.
  Widget? _threadTrailing(AppState state, InboxThread t) {
    final msgs = state.messagesFor(t);
    final unread = state.unreadCount(t);
    if (msgs.isEmpty && unread == 0) return null;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (msgs.isNotEmpty)
          Text(
            formatInboxTime(msgs.first.time),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
        if (unread > 0) ...[const SizedBox(height: 4), _unreadBadge(unread)],
      ],
    );
  }

  /// Latest real message preview for a thread row (honest fallback
  /// label when the thread is still empty — never a fake message).
  String _threadSubtitle(AppState state, InboxThread t, String emptyLabel) {
    final msgs = state.messagesFor(t);
    if (msgs.isEmpty) return emptyLabel;
    final m = msgs.first;
    return m.body.trim().isEmpty ? m.title : '${m.title} — ${m.body}';
  }

  void _openThread(BuildContext context, InboxThread t) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => InboxThreadScreen(thread: t)),
    );
  }

  Widget _messageTab(BuildContext context, AppState state) {
    // v2.1.0 (client point 9): Official / Message Center / System
    // Notification each open ONLY their own thread — the categories
    // page is deleted. Order: Official, Message Center, System
    // Notification, then friends' messages. A pending CP request
    // shows in the System subtitle and inside the System thread.
    final cpFrom = state.cpRequestFrom;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      itemCount: state.conversations.length + 3,
      itemBuilder: (_, i) {
        if (i == 0) {
          return _row(
            leading: const AssetIcon(
              asset: 'assets/generated/icon_official_medallion.webp',
              size: 58,
              fallback: Icons.campaign,
            ),
            title: 'Apni Duniya Official',
            subtitle: _threadSubtitle(
              state,
              InboxThread.official,
              'Official announcements',
            ),
            boldSubtitle: state.unreadCount(InboxThread.official) > 0,
            trailing: _threadTrailing(state, InboxThread.official),
            onTap: () => _openThread(context, InboxThread.official),
          );
        }
        if (i == 1) {
          return _row(
            leading: const AssetIcon(
              asset: 'assets/generated/icon_envelope_purple.webp',
              size: 58,
              fallback: Icons.mail,
            ),
            title: 'Message Center',
            subtitle: _threadSubtitle(
              state,
              InboxThread.messageCenter,
              'Task and payment updates',
            ),
            boldSubtitle: state.unreadCount(InboxThread.messageCenter) > 0,
            trailing: _threadTrailing(state, InboxThread.messageCenter),
            onTap: () => _openThread(context, InboxThread.messageCenter),
          );
        }
        if (i == 2) {
          return _row(
            leading: const AssetIcon(
              asset: 'assets/generated/icon_bell_blue.webp',
              size: 58,
              fallback: Icons.notifications,
            ),
            title: 'System Notification',
            subtitle: cpFrom != null
                ? '${cpFrom.name} wants to be your CP with you'
                : _threadSubtitle(
                    state,
                    InboxThread.system,
                    'Rewards and items you receive',
                  ),
            boldSubtitle:
                cpFrom != null || state.unreadCount(InboxThread.system) > 0,
            trailing: _threadTrailing(state, InboxThread.system),
            onTap: () => _openThread(context, InboxThread.system),
          );
        }
        final c = state.conversations[i - 3];
        return _row(
          leading: UserAvatar(user: c.peer, size: 56, showFrame: true),
          title: c.peer.name,
          verified: c.peer.verified,
          subtitle: c.lastMessage,
          boldSubtitle: c.unread > 0,
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${c.lastTime.hour}:${c.lastTime.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
              if (c.unread > 0) ...[
                const SizedBox(height: 4),
                _unreadBadge(c.unread),
              ],
            ],
          ),
          onTap: () {
            state.openConversation(c);
            // v1.8.0 — a friend's message opens their profile detail
            // (DP, name, ID, Follow/Unfollow, then their messages).
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FriendProfileScreen(peer: c.peer),
              ),
            );
          },
        );
      },
    );
  }

  /// Country chip (Hoby flag position): golden pill with the
  /// country code — no emoji flags.
  Widget _countryChip(AppUser u) {
    if (u.countryCode.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: AppColors.goldPillGradient,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.goldDeep, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.flag, size: 11, color: AppColors.goldText),
          const SizedBox(width: 3),
          Text(
            u.countryCode.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: AppColors.goldText,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _genderIcon(AppUser u) {
    if (u.gender == 'Female') {
      return const Icon(Icons.female, size: 17, color: Color(0xFFEC407A));
    }
    if (u.gender == 'Male') {
      return const Icon(Icons.male, size: 17, color: Color(0xFF1E88E5));
    }
    return const SizedBox.shrink();
  }

  /// One friend row (client point 11, Hoby reference layout):
  /// DP + name + gender icon + country chip, Sending + Receiving
  /// level badges, ID, and the honor tags line — golden style.
  Widget _friendRow(BuildContext context, AppState state, AppUser u) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => FriendProfileScreen(peer: u)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(user: u, size: 56, showFrame: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        u.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppColors.textDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (u.verified) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified,
                        color: AppColors.goldDark,
                        size: 16,
                      ),
                    ],
                    const SizedBox(width: 5),
                    _genderIcon(u),
                    const SizedBox(width: 5),
                    _countryChip(u),
                  ],
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SmallLevelBadge(level: u.sendingLevel, sending: true),
                    SmallLevelBadge(level: u.receivingLevel, sending: false),
                    Text(
                      'ID: ${u.id}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF555555),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (u.tags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  TagsLine(tags: u.tags),
                ],
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 34),
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.deepPurple,
                ),
                tooltip: 'Chat with ${u.name}',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChatScreen(peer: u)),
                ),
              ),
              // Real Follow/Unfollow state (persisted in AppState).
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  state.toggleFollow(u.id);
                  showToast(
                    context,
                    state.isFollowing(u.id)
                        ? 'You are now following ${u.name}'
                        : 'Unfollowed ${u.name}',
                  );
                },
                child: Text(
                  state.isFollowing(u.id) ? 'Unfollow' : 'Follow',
                  style: const TextStyle(
                    color: AppColors.deepPurple,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _friendsTab(BuildContext context, AppState state) {
    final q = _searchCtrl.text.trim().toLowerCase();
    // Friends = people you have conversations with + people you
    // follow (real follow state), de-duplicated, never yourself.
    final byId = <String, AppUser>{};
    for (final c in state.conversations) {
      byId[c.peer.id] = c.peer;
    }
    for (final u in state.users) {
      if (state.isFollowing(u.id)) byId.putIfAbsent(u.id, () => u);
    }
    byId.remove(state.currentUser?.id);
    final peers = byId.values.toList();
    final shown = q.isEmpty
        ? peers
        : peers
              .where(
                (u) =>
                    u.name.toLowerCase().contains(q) ||
                    u.id.toLowerCase().contains(q),
              )
              .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search by name or ID',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.goldDeep,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.goldBorder,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.goldDeep,
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            GoldPillButton(
              label: 'New Friend',
              onPressed: () => showToast(
                context,
                'Search a user by ID to add them as a friend',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          GoldCard(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Center(
                child: Text(
                  q.isEmpty ? 'No friends yet' : 'No friends found',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          ),
        ...shown.map((u) => _friendRow(context, state, u)),
      ],
    );
  }
}
