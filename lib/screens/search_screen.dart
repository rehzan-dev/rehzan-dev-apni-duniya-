import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'voice_room_screen.dart';
import 'chat_screen.dart';

/// Search users by name/ID and rooms by name/ID (Structure P1, C4).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final users = _q.isEmpty ? state.users : state.users.where((u) => u.name.toLowerCase().contains(_q.toLowerCase()) || u.id == _q).toList();
    final rooms = _q.isEmpty ? state.allRooms : state.allRooms.where((r) => r.name.toLowerCase().contains(_q.toLowerCase()) || r.id.contains(_q)).toList();
    return GradientScaffold(
      title: 'Search',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter a name or ID', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
        const SizedBox(height: 16),
        const Text('Users', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        if (users.isEmpty) const Text('No users found', style: TextStyle(color: AppColors.textMuted)),
        ...users.map((u) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: UserAvatar(user: u, size: 44),
                title: Wrap(spacing: 6, runSpacing: 3, crossAxisAlignment: WrapCrossAlignment.center, children: [Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)), LevelChip(level: u.level)]),
                subtitle: Text('ID: ${u.id} · ${formatCount(u.points)} points'),
                trailing: IconButton(icon: const Icon(Icons.chat, color: AppColors.purple), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peer: u)))),
              ),
            )),
        const SizedBox(height: 14),
        const Text('Rooms', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        if (rooms.isEmpty) const Text('No rooms found', style: TextStyle(color: AppColors.textMuted)),
        ...rooms.map((r) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: UserAvatar(user: r.owner, size: 44),
                title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                subtitle: Text('ID: ${r.id} · ${r.online} online'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () async {
                  await state.enterRoom(r);
                  if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
                },
              ),
            )),
      ]),
    );
  }
}
