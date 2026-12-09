import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Blind Box (gacha) — Hoby-style, v1.6.0. Buy a mystery box, watch the
/// opening animation, collect items in a gallery; completing the
/// collection gives a bonus. Demo logic and demo prices.
class BlindBoxScreen extends StatefulWidget {
  const BlindBoxScreen({super.key});
  @override
  State<BlindBoxScreen> createState() => _BlindBoxScreenState();
}

class _BlindBoxScreenState extends State<BlindBoxScreen> {
  bool _opening = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final last = state.lastBlindBoxItem;
    return GradientScaffold(
      title: 'Blind Box',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Gallery-top banner (Hoby starfield video, looped) on a Hoby
        // violet gradient (v1.6.0 fix) — never a black void if the video
        // is slow to load or its frames are dark.
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 110,
            decoration: const BoxDecoration(gradient: AppColors.violetGradient),
            child: const Row(children: [
              Expanded(child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('Blind Box Gallery', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                  SizedBox(height: 2),
                  Text('Open boxes, collect them all', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              )),
              Padding(
                padding: EdgeInsets.only(right: 8),
                child: SizedBox(height: 96, child: AlphaVideo(asset: AnimCatalog.videoGalleryTop, loop: true)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
          // Hoby blind-box broadcast SVGA (staged) behind the card.
          child: Stack(children: [
            const Positioned.fill(child: Center(child: Opacity(opacity: 0.3, child: LottieAnim(asset: AnimCatalog.lottieBlindBoxComboBg, size: 220)))),
            const Positioned.fill(child: Center(child: Opacity(opacity: 0.25, child: SvgaAnim(asset: AnimCatalog.svgaBlindBoxBroadcast, size: 220, fallbackIcon: null)))),
            Column(children: [
              if (_opening)
                const LottieAnim(asset: AnimCatalog.lottieBlindBoxSettlementWaiting, size: 150)
              else if (last != null)
                _wonItem(last)
              else
                const LottieAnim(asset: AnimCatalog.lottieBlindBoxNormal, size: 150, repeat: false),
              if (_opening) ...[
                const SizedBox(height: 4),
                const LottieAnim(asset: AnimCatalog.lottieBlindBoxComboCountDown, size: 64),
              ],
              const SizedBox(height: 10),
              Text(
                _opening ? 'Opening your blind box...' : (last != null ? 'You won: ${last.name}!' : 'What will you get?'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _opening ? 'Good luck!' : (last != null ? '${last.rarity} item · added to your gallery' : 'Mystery items inside — Common, Rare, Epic or Legendary.'),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Stack(alignment: Alignment.center, children: [
                GoldButton(
                  label: 'Open Box · ${HobyData.blindBoxPrice} coins',
                  onPressed: _opening ? null : () async {
                    setState(() => _opening = true);
                    await Future.delayed(const Duration(milliseconds: 1400));
                    if (!context.mounted) return;
                    final err = state.openBlindBox();
                    setState(() => _opening = false);
                    if (err != null) {
                      showToast(context, err);
                    } else {
                      if (state.lastBlindBoxItem != null) _showSettlementDialog(context, state.lastBlindBoxItem!);
                      if (state.blindBoxCollectionComplete) {
                        showToast(context, 'Collection complete! Bonus reward coming soon.');
                      }
                    }
                  },
                ),
                if (_opening) const LottieAnim(asset: AnimCatalog.lottieBlindBoxComboClick, size: 64),
              ]),
              const SizedBox(height: 6),
              Text('Your balance: ${formatCount(state.coins)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        // Magic Box + Combo Show video tiles (Hoby MP4s).
        Row(children: [
          Expanded(child: _videoTile(context, 'Magic Box', AnimCatalog.videoMagicBox, Icons.auto_awesome)),
          const SizedBox(width: 10),
          Expanded(child: _videoTile(context, 'Combo Show', AnimCatalog.videoBlindBoxCombo, Icons.bolt)),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text('My Gallery  (${state.blindBoxCollection.length}/${HobyData.blindBoxItems.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          // Glowing progress border (Hoby gallery Lottie).
          const LottieAnim(asset: AnimCatalog.lottieGalleryProgress, size: 30),
          if (state.blindBoxCollectionComplete)
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(10)),
                child: const Text('COMPLETE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 4),
        const Text('Complete the whole collection to unlock a bonus reward.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.6),
          itemCount: HobyData.blindBoxItems.length,
          itemBuilder: (_, i) {
            final item = HobyData.blindBoxItems[i];
            final owned = state.blindBoxCollection.any((o) => o.id == item.id);
            final rarityColor = switch (item.rarity) {
              'Common' => AppColors.textMuted,
              'Rare' => AppColors.royalBlue,
              'Epic' => AppColors.purple,
              _ => AppColors.goldDark,
            };
            return Container(
              decoration: BoxDecoration(
                color: owned ? Colors.white : Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: owned ? rarityColor.withValues(alpha: 0.6) : Colors.black12),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(item.icon, color: owned ? rarityColor : AppColors.textMuted, size: 30),
                const SizedBox(height: 4),
                Text(item.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: owned ? AppColors.textDark : AppColors.textMuted)),
                Text(owned ? item.rarity : 'Not collected yet', style: TextStyle(fontSize: 11, color: owned ? rarityColor : AppColors.textMuted, fontWeight: FontWeight.w700)),
              ]),
            );
          },
        ),
      ]),
    );
  }

  Widget _wonItem(BlindBoxItem item) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (_, scale, __) => Transform.scale(
        scale: scale,
        child: GlossyIcon(icon: item.icon, size: 84, gradient: AppColors.goldGradient, color: AppColors.deepPurple),
      ),
    );
  }

  /// Video tile that plays a Hoby MP4 in a dialog.
  Widget _videoTile(BuildContext context, String label, String asset, IconData icon) {
    return InkWell(
      onTap: () => showDialog(context: context, builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AlphaVideo(asset: asset, loop: true),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ]),
          ),
        ]),
      )),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
        child: Row(children: [
          GlossyIcon(icon: icon, color: AppColors.purple, size: 34),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
          const Icon(Icons.play_circle_filled, color: AppColors.goldDark),
        ]),
      ),
    );
  }

  /// Settlement video dialog after a successful blind-box open.
  void _showSettlementDialog(BuildContext context, BlindBoxItem item) {
    showDialog(context: context, builder: (ctx) => Dialog(
      backgroundColor: Colors.black,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const AlphaVideo(asset: AnimCatalog.videoBlindBoxSettlement),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            Text('You won: ${item.name}!', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            Text('${item.rarity} item · added to your gallery', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            const SizedBox(height: 10),
            GoldButton(label: 'Collect', onPressed: () => Navigator.pop(ctx)),
          ]),
        ),
      ]),
    ));
  }
}
