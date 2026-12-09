import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';
import '../data/demo_data.dart';

/// Honor / Earn (demo §6.3): 15 achievement badges + 4 identity badges,
/// rendered as glossy medallions (client rule: no emojis anywhere).
class HonorScreen extends StatelessWidget {
  const HonorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Honor',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Honor effect (Hoby chibang SVGA, staged).
        const Row(children: [
          SvgaAnim(asset: AnimCatalog.svgaChibang, size: 40, fallbackIcon: Icons.emoji_events, fallbackColor: AppColors.goldDark),
          SizedBox(width: 8),
          Text('Honor & Achievement', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        ]),
        const SizedBox(height: 10),
        _sectionTitle('Achievement Badges'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.78),
          itemCount: honorBadges.length,
          itemBuilder: (_, i) => _badgeCard(honorBadges[i]),
        ),
        const SizedBox(height: 18),
        _sectionTitle('My Identity'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.72),
          itemCount: identityBadges.length,
          itemBuilder: (_, i) => _badgeCard(identityBadges[i], small: true),
        ),
        const SizedBox(height: 14),
        const Center(child: Text('Apni Duniya • Honor & Achievement', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
      ]),
    );
  }

  Widget _sectionTitle(String t) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(22)),
      child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AppColors.deepPurple)),
    );
  }

  Widget _badgeCard(HonorBadge b, {bool small = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.55))),
      padding: const EdgeInsets.all(8),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: small ? 44 : 56, height: small ? 44 : 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: b.colors),
            border: Border.all(color: AppColors.gold, width: 2),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 2))],
          ),
          child: Icon(b.icon, color: Colors.white, size: small ? 22 : 28),
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
          decoration: BoxDecoration(gradient: AppColors.pinkGradient, borderRadius: BorderRadius.circular(6)),
          child: Text(b.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white, fontSize: small ? 8.5 : 10, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
