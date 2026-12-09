import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Room Manager (Hoby-style, v1.6.0) — host controls: mute / kick /
/// block seats, blacklist view. Wired to the existing AppState seat
/// methods (toggleSeatMute, kickFromSeat, blockUserFromRoom).
class RoomManagerScreen extends StatelessWidget {
  const RoomManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) return const GradientScaffold(title: 'Room Manager', body: Center(child: Text('No active room')));
    final occupied = state.seats.where((s) => s.user != null).toList();
    final banned = state.bannedUserIds;
    return GradientScaffold(
      title: 'Room Manager',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('${room.name} — host controls', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 4),
        const Text('Only the room host can mute, kick or block.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 12),
        const Text('On the mic', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        if (occupied.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('Nobody is on the mic yet', style: TextStyle(color: AppColors.textMuted)))))
        else
          ...occupied.map((seat) {
            final u = seat.user!;
            final mine = u.id == state.currentUser?.id;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  UserAvatar(user: u, size: 42),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('Mic ${seat.index + 1} · ${seat.muted ? 'Muted' : 'Live'}${mine ? ' · You' : ''}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ])),
                  if (state.iAmHost && !mine) ...[
                    IconButton(icon: Icon(seat.muted ? Icons.mic : Icons.mic_off, color: AppColors.purple), tooltip: seat.muted ? 'Unmute' : 'Mute', onPressed: () => state.toggleSeatMute(seat.index)),
                    IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.orange), tooltip: 'Kick from mic', onPressed: () {
                      state.kickFromSeat(seat.index);
                      showToast(context, '${u.name} was removed from the mic');
                    }),
                    IconButton(icon: const Icon(Icons.block, color: Colors.red), tooltip: 'Block from room', onPressed: () {
                      state.blockUserFromRoom(u);
                      showToast(context, '${u.name} blocked — removed from the room');
                    }),
                  ],
                ]),
              ),
            );
          }),
        const SizedBox(height: 14),
        const Text('Blacklist', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        if (banned.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('Blacklist is empty — blocked users appear here.', style: TextStyle(color: AppColors.textMuted)))))
        else
          ...banned.map((id) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.block, color: Colors.red),
                  title: Text('User ID: $id', style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: TextButton(
                    onPressed: () async {
                      await state.unbanUser(id);
                      if (context.mounted) showToast(context, 'User $id unbanned');
                    },
                    child: const Text('Unban'),
                  ),
                ),
              )),
      ]),
    );
  }
}
