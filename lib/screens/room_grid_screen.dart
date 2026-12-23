import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'voice_room_screen.dart';

/// Hot / New / Country room grids (demo §2): 2-column cards with real
/// cover photos (the same pravatar photos the client's demo uses),
/// rank badges, TOP 1/2/3 frames and visitor counts.
class RoomGridScreen extends StatefulWidget {
  final String title;
  final List<DemoRoom>? rooms;
  final bool countryMode;
  const RoomGridScreen({super.key, required this.title, this.rooms, this.countryMode = false});
  @override
  State<RoomGridScreen> createState() => _RoomGridScreenState();
}

class _RoomGridScreenState extends State<RoomGridScreen> {
  String _country = 'Pakistan';

  @override
  Widget build(BuildContext context) {
    final rooms = widget.countryMode ? countryRooms[_country]!.$2 : (widget.rooms ?? hotRooms);
    return GradientScaffold(
      title: widget.title,
      body: Column(children: [
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text('Apni Duniya — Connect • Chat • Enjoy', style: TextStyle(color: AppColors.pink, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
        if (widget.countryMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
            child: Wrap(spacing: 8, runSpacing: 8, children: countryRooms.entries.map((en) {
              final selected = _country == en.key;
              return ChoiceChip(
                avatar: CountryBadge(code: en.value.$1, size: 20),
                label: Text(en.key),
                selected: selected,
                selectedColor: AppColors.purple,
                labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 12.5),
                onSelected: (_) => setState(() => _country = en.key),
              );
            }).toList()),
          ),
        if (widget.countryMode)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('$_country Rooms', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.purple)),
          ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.86),
            itemCount: rooms.length,
            itemBuilder: (_, i) => _roomCard(context, rooms[i], i + 1),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text('Apni Duniya Community', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        ),
      ]),
    );
  }

  Widget _roomCard(BuildContext context, DemoRoom r, int rank) {
    final isTop = rank <= 3;
    final frameColor = rank == 1 ? AppColors.gold : rank == 2 ? const Color(0xFFB0BEC5) : rank == 3 ? const Color(0xFFBCAAA4) : Colors.transparent;
    return InkWell(
      onTap: () => _enter(context, r),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: frameColor, width: isTop ? 2.5 : 1),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  r.coverUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
                    child: const Center(child: Icon(Icons.mic, color: AppColors.deepPurple, size: 38)),
                  ),
                ),
              ),
              Positioned(
                top: 8, left: 8,
                child: Container(
                  width: 26, height: 26,
                  decoration: BoxDecoration(color: rank == 1 ? AppColors.gold : Colors.black54, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text('$rank', style: TextStyle(color: rank == 1 ? AppColors.deepPurple : Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ),
              if (isTop)
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: frameColor, borderRadius: BorderRadius.circular(9)),
                    child: Text('TOP $rank', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Colors.black87)),
                  ),
                ),
              Positioned(
                bottom: 8, right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(11)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.visibility, color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text('${r.visitors}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          ),
        ]),
      ),
    );
  }

  Future<void> _enter(BuildContext context, DemoRoom r) async {
    final state = context.read<AppState>();
    if(state.users.isEmpty){showToast(context,'Room unavailable.');return;} final owner = state.users[r.img % state.users.length];
    final room = Room(
      id: '9${r.img}${r.visitors}',
      name: r.name,
      owner: owner,
      category: 'Chat',
      countryName: widget.countryMode ? _country : 'Pakistan',
      online: r.visitors,
      seatCount: 20,
    );
    await state.enterRoom(room);
    if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
  }
}
