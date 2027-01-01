import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/demo_data.dart';
import '../data/hoby_data.dart';
import '../widgets/common.dart';

/// Room themes + mic skins (Hoby-style, v1.6.0) — pick a room
/// background with a live preview, and a mic-seat skin. Themes apply
/// to the current room immediately.
class RoomThemesScreen extends StatelessWidget {
  const RoomThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) {
      return const GradientScaffold(
        title: 'Room Themes',
        body: Center(child: Text('No active room')),
      );
    }
    final selected = state.roomBgIndex[room.id] ?? 0;
    return GradientScaffold(
      title: 'Room Themes',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live preview
          Container(
            height: 150,
            decoration: BoxDecoration(
              image: roomBackgroundAsset(selected) != null
                  ? DecorationImage(
                      image: AssetImage(roomBackgroundAsset(selected)!),
                      fit: BoxFit.cover,
                      alignment: Alignment.bottomCenter,
                      colorFilter: const ColorFilter.mode(
                        Color(0x66000000),
                        BlendMode.darken,
                      ),
                    )
                  : null,
              gradient: LinearGradient(
                colors: roomBackgrounds[selected].$2,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.meeting_room,
                    color: roomBackgroundAsset(selected) != null
                        ? Colors.white
                        : AppColors.deepPurple,
                    size: 34,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    room.name,
                    style: TextStyle(
                      color: roomBackgroundAsset(selected) != null
                          ? Colors.white
                          : null,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'Live preview — ${roomBackgrounds[selected].$1}',
                    style: TextStyle(
                      color: roomBackgroundAsset(selected) != null
                          ? Colors.white
                          : AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Room Background',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...roomBackgrounds.asMap().entries.map(
            (en) => InkWell(
              onTap: () async {
                final saved = await state.setRoomTheme(room.id, en.key);
                if (!context.mounted) return;
                showToast(
                  context,
                  saved
                      ? '${en.value.$1} saved on this device'
                      : 'Background could not be saved on this device',
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: en.value.$2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected == en.key
                        ? AppColors.purple
                        : AppColors.gold.withValues(alpha: 0.5),
                    width: selected == en.key ? 2.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    if (roomBackgroundAsset(en.key) != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.asset(
                            roomBackgroundAsset(en.key)!,
                            width: 58,
                            height: 44,
                            fit: BoxFit.cover,
                            alignment: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        en.value.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    if (selected == en.key)
                      const Icon(Icons.check_circle, color: AppColors.purple),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mic Seat Skins',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'The skin changes the frame colour of mic seats in the room.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: HobyData.micSkins.asMap().entries.map((en) {
              final selectedSkin = state.micSkinIndex == en.key;
              return InkWell(
                onTap: () {
                  state.setMicSkin(en.key);
                  showToast(context, '${en.value.$1} mic skin applied');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selectedSkin
                        ? en.value.$2.withValues(alpha: 0.2)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selectedSkin
                          ? en.value.$2
                          : AppColors.gold.withValues(alpha: 0.5),
                      width: selectedSkin ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: en.value.$2,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        en.value.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
