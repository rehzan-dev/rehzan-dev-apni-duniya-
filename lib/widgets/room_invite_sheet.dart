import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Invite / Share sheet (client 2026-12-30, Hoby reference image):
/// Invite and Share tabs, friend search, "You can only invite people
/// who followed you", followed/friend list with DP + name + ID and a
/// share button each. Tapping sends an in-app invite (local record,
/// labelled until the live service connects); WhatsApp sharing copies
/// the room link (no share plugin yet — labelled, never fake-sent).
void showRoomInviteSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _RoomInviteSheet(),
  );
}

class _RoomInviteSheet extends StatefulWidget {
  const _RoomInviteSheet();
  @override
  State<_RoomInviteSheet> createState() => _RoomInviteSheetState();
}

class _RoomInviteSheetState extends State<_RoomInviteSheet> {
  int _tab = 1; // 0 Invite, 1 Share (Hoby image opens on Share)
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    final me = state.currentUser;
    // Followed people first, then the rest of the sample friend list.
    final people = state.users.where((u) => u.id != me?.id).toList()
      ..sort((a, b) {
        final fa = state.followedUserIds.contains(a.id) ? 0 : 1;
        final fb = state.followedUserIds.contains(b.id) ? 0 : 1;
        return fa != fb ? fa - fb : a.name.compareTo(b.name);
      });
    final shown = people
        .where(
          (u) =>
              _query.isEmpty ||
              u.name.toLowerCase().contains(_query) ||
              u.id.contains(_query),
        )
        .toList();

    Future<void> invite(AppUser friend) async {
      state.sendRoomInvite(friend);
      showToast(
        context,
        'Invite sent to ${friend.name} (in-app, local until live service)',
      );
    }

    Future<void> whatsapp() async {
      if (room == null) return;
      await Clipboard.setData(
        ClipboardData(
          text:
              'Join my room on Apni Duniya: ${room.name} · Room ID: ${room.id}',
        ),
      );
      if (context.mounted) {
        showToast(context, 'Room link copied — paste it in WhatsApp to share');
      }
    }

    Widget tabBtn(int index, String label) {
      final selected = _tab == index;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _tab = index),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.goldPillGradient : null,
              color: selected ? null : AppColors.bgSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldDeep),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 14,
                color: selected ? AppColors.textDark : AppColors.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    tabBtn(0, 'Invite'),
                    const SizedBox(width: 8),
                    tabBtn(1, 'Share'),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for friends',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.bgSoft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                ),
                const SizedBox(height: 8),
                const Text(
                  'You can only invite people who followed you',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: shown.isEmpty
                      ? const Center(child: Text('No friends found'))
                      : ListView.builder(
                          itemCount: shown.length,
                          itemBuilder: (_, i) {
                            final u = shown[i];
                            final invited = state.hasInvitedToActiveRoom(u);
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: UserAvatar(user: u, size: 44),
                              title: Text(
                                u.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text('ID: ${u.id}'),
                              trailing: InkWell(
                                onTap: invited ? null : () => invite(u),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: invited
                                        ? null
                                        : AppColors.goldPillGradient,
                                    color: invited ? AppColors.bgSoft : null,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.goldDeep,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        invited ? Icons.check : Icons.share,
                                        size: 15,
                                        color: AppColors.textDark,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        invited ? 'Invited' : 'Share',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12.5,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: 'Share on WhatsApp (copy room link)',
                    onPressed: whatsapp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
