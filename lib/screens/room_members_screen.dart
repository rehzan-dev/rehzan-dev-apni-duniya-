import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

/// Room member list (Hoby-style, v1.6.0) — everyone in the room, with
/// host/admin badges and quick actions (gift, message, follow).
class RoomMembersScreen extends StatelessWidget {
  const RoomMembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) return const GradientScaffold(title: 'Members', body: Center(child: Text('No active room')));
    final onMic = state.seats.where((s) => s.user != null).map((s) => s.user!).toList();
    final others = state.roomParticipants.where((u) => !onMic.any((m) => m.id == u.id)).toList();
    return GradientScaffold(
      title: 'Members · ${state.roomParticipants.length} online',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Online avatars (Hoby online_boy / online_girl Lotties).
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          LottieAnim(asset: AnimCatalog.lottieOnlineBoy, size: 64),
          SizedBox(width: 8),
          Text('Online now', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          SizedBox(width: 8),
          LottieAnim(asset: AnimCatalog.lottieOnlineGirl, size: 64),
        ]),
        const SizedBox(height: 8),
        const Text('On the mic', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        ...onMic.map((u) => _memberTile(context, state, u, isHost: u.id == room.owner.id, onMic: true)),
        const SizedBox(height: 14),
        const Text('Listening', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        ...others.map((u) => _memberTile(context, state, u, isHost: false, onMic: false)),
      ]),
    );
  }

  Widget _memberTile(BuildContext context, AppState state, dynamic user, {required bool isHost, required bool onMic}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: UserAvatar(user: user, size: 44, showFrame: isHost),
        title: Row(children: [
          Flexible(child: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
          if (isHost) ...[
            const SizedBox(width: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(6)),
                child: const Text('HOST', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.deepPurple))),
          ],
          if (onMic && !isHost) ...[
            const SizedBox(width: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(6)),
                child: const Text('MIC', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white))),
          ],
        ]),
        subtitle: Text('ID: ${user.id} · Lv.${user.level}'),
        trailing: IconButton(
          icon: const Icon(Icons.chat, color: AppColors.purple),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: user))),
        ),
        onTap: () => showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: UserAvatar(user: user, size: 40), title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('ID: ${user.id} · Lv.${user.level}')),
          ListTile(leading: const Icon(Icons.chat, color: AppColors.purple), title: const Text('Message'), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: user))); }),
          ListTile(leading: const Icon(Icons.person_add, color: AppColors.purple), title: const Text('Follow'), onTap: () { Navigator.pop(ctx); showToast(context, 'You are now following ${user.name}'); }),
        ]))),
      ),
    );
  }
}
