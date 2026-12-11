import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/hoby_data.dart';
import '../widgets/common.dart';

/// My Pocket (v1.8.0 — opened from the Mall, before Frames): the
/// user's OWNED frames / entry effects / sound room cards — free
/// rewards and purchases, read from existing owned state: Mall
/// purchases, VIP items, gifted Noble cards, and the current mic skin.
class MyPocketScreen extends StatelessWidget {
  const MyPocketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final micSkin = HobyData.micSkins[state.micSkinIndex.clamp(0, HobyData.micSkins.length - 1)];
    return GradientScaffold(
      title: 'My Pocket',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Free rewards and purchases appear here — frames, entry effects and sound room cards you own.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 14),
        _section(context, 'Frames & Entries', Icons.image, state.ownedMallItems.isEmpty
            ? ['Nothing here yet — buy a frame or entry from the Mall.']
            : state.ownedMallItems),
        const SizedBox(height: 14),
        _section(context, 'VIP Items', Icons.workspace_premium, state.myPocket.isEmpty
            ? ['Nothing here yet — VIP items you buy appear here.']
            : state.myPocket),
        const SizedBox(height: 14),
        _section(context, 'Noble Cards', Icons.card_membership, state.nobilityBackpack.isEmpty
            ? ['No noble cards yet — gifted noble cards land here.']
            : state.nobilityBackpack),
        const SizedBox(height: 14),
        _section(context, 'Mic Skin', Icons.mic, ['${micSkin.$1} (equipped)']),
      ]),
    );
  }

  Widget _section(BuildContext context, String title, IconData icon, List<String> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      ...items.map((label) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: GlossyIcon(icon: icon, size: 40, gradient: AppColors.goldGradient),
              title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
            ),
          )),
    ]);
  }
}
