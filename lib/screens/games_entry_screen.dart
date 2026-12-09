import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// In-room games picker (Hoby-style shell, v1.6.0).
///
/// PLACEHOLDER ONLY — the user instructed that no games are to be built
/// until the client names them. This screen is a UI shell listing the
/// game entries Hoby offers; tapping one shows that message. No game
/// logic exists behind these entries.
class GamesEntryScreen extends StatelessWidget {
  const GamesEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Room Games',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
          // Game-matching + game-loading effects (Hoby SVGA, staged).
          child: const Stack(children: [
            Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaGameLoading, size: 120, fallbackIcon: null)),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('Play with the room', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                SvgaAnim(asset: AnimCatalog.svgaGameMatching, size: 34, fallbackIcon: Icons.sports_esports, fallbackColor: AppColors.purple),
              ]),
              SizedBox(height: 4),
              Text('Game entries are shown here as a preview. Real games will be added once the client names them — no game is playable yet.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        ...HobyData.gameEntries.map((g) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                // Per-game effect (Hoby SVGA, staged) behind the icon,
                // plus the Lucky Number Lottie on its tile.
                leading: Stack(alignment: Alignment.center, children: [
                  SvgaAnim(asset: _gameSvga(g.$1), size: 56, fallbackIcon: null),
                  if (g.$1 == 'Lucky Number')
                    const LottieAnim(asset: AnimCatalog.lottieLuckyNumber, size: 46)
                  else
                    GlossyIcon(icon: g.$2, size: 46, gradient: AppColors.blueGradient),
                ]),
                title: Text(g.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                subtitle: Text(g.$3),
                trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(10)),
                    child: const Text('SOON', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.goldDark))),
                onTap: () => showToast(context, '${g.$1} — game names to be confirmed by client'),
              ),
            )),
        const SizedBox(height: 6),
        const Center(child: Text('Games module — game names to be confirmed by client.', style: TextStyle(color: AppColors.textMuted, fontSize: 12))),
        const SizedBox(height: 8),
        // Extra game effects (Hoby SVGA, staged): seed-bean broadcast
        // and the lucky-number mic effect.
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SvgaAnim(asset: AnimCatalog.svgaSeedBeanBroadcast, size: 40, fallbackIcon: null),
          SizedBox(width: 12),
          SvgaAnim(asset: AnimCatalog.svgaLuckyNumberMic, size: 40, fallbackIcon: null),
        ]),
      ]),
    );
  }

  /// Hoby SVGA effect per game entry (staged until SVGA playback works).
  String _gameSvga(String name) {
    return switch (name) {
      'Bomb Game' => AnimCatalog.svgaBombGameOut,
      'Dice' => AnimCatalog.svgaDice,
      'Lucky Number' => AnimCatalog.svgaLuckyNumber,
      _ => AnimCatalog.svgaCommonBroadcast,
    };
  }
}
