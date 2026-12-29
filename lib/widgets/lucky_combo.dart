import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/animation_catalog.dart';
import '../data/event_art.dart' show numberText;
import '../data/lucky_gifts.dart';
import 'common.dart' show LottieAnim;

/// Combo-cannon overlay for a Lucky gift send (client video
/// 2026-12-29): panel closes, cannon bottom-right fires gift icons
/// across the room, combo counter stacks, a win shows the big
/// multiplier splash, the golden "won a NX times bonus" banner and
/// the purple Congrats card. Test-labelled: no coins move until the
/// live service is connected.
class LuckyComboOverlay extends StatefulWidget {
  final LuckySendResult result;
  final String senderName;
  final VoidCallback onEnd;
  const LuckyComboOverlay({
    super.key,
    required this.result,
    required this.senderName,
    required this.onEnd,
  });

  @override
  State<LuckyComboOverlay> createState() => _LuckyComboOverlayState();
}

class _LuckyComboOverlayState extends State<LuckyComboOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..forward().whenComplete(widget.onEnd);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final best = r.bestMultiplier;
    final flyers = min(r.quantity, 12);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        return LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            // Cannon muzzle, bottom-right like the client video.
            final muzzle = Offset(w - 62, h - 150);
            return Stack(
              children: [
                // Flying gift icons arcing from the cannon across the room.
                for (var i = 0; i < flyers; i++)
                  _flyer(i, flyers, t, muzzle, w, h),
                // Cannon (existing lucky-gift cannon animation).
                Positioned(
                  right: 6,
                  bottom: 128,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [Color(0x66ffd94d), Color(0x00ffd94d)],
                          ),
                          border: Border.all(
                            color: const Color(0xffffcf64),
                            width: 1.6,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ClipOval(
                              child: Image.asset(
                                r.giftAsset,
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const LottieAnim(
                              asset: AnimCatalog.lottieCannonFire,
                              size: 92,
                            ),
                          ],
                        ),
                      ),
                      // Combo counter badge.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xffffd94d), Color(0xffe6a600)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white, width: 1.4),
                        ),
                        child: Text(
                          'x${r.comboCount}',
                          style: const TextStyle(
                            color: Color(0xff4a2c00),
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Golden top banner on a 100x-or-bigger win.
                if (best != null && best >= 100 && t > 0.18)
                  Positioned(
                    top: 64,
                    left: 14,
                    right: 14,
                    child: _banner(r, best),
                  ),
                // Big multiplier splash, centre screen.
                if (best != null && t > 0.25 && t < 0.85)
                  Center(child: _splash(best, t)),
                // Purple Congrats card, bottom-left above the controls.
                if (best != null && t > 0.35)
                  Positioned(
                    left: 12,
                    bottom: 150,
                    child: _congrats(r, best),
                  ),
                // Honest test label, always visible during the preview.
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 66,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xd92b1230),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xffffcf64)),
                      ),
                      child: const Text(
                        LuckyGifts.testLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xffffe9a8),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _flyer(int i, int total, double t, Offset muzzle, double w, double h) {
    // Stagger each gift; arc from cannon toward the seats/top-left.
    final start = i * 0.055;
    final local = ((t - start) / 0.55).clamp(0.0, 1.0);
    if (local <= 0 || local >= 1) return const SizedBox.shrink();
    final target = Offset(
      w * (0.16 + 0.62 * ((i * 37) % 10) / 10),
      h * (0.16 + 0.30 * ((i * 53) % 10) / 10),
    );
    final x = muzzle.dx + (target.dx - muzzle.dx) * local;
    final arc = sin(local * pi) * 90;
    final y = muzzle.dy + (target.dy - muzzle.dy) * local - arc;
    final size = 30.0 + 26 * local;
    return Positioned(
      left: x - size / 2,
      top: y - size / 2,
      child: Opacity(
        opacity: local < 0.85 ? 1 : (1 - local) / 0.15,
        child: Transform.rotate(
          angle: (i.isEven ? -1 : 1) * local * 0.7,
          child: ClipOval(
            child: Image.asset(
              widget.result.giftAsset,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _banner(LuckySendResult r, int best) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffffe27a), Color(0xfff5b301), Color(0xffd98e00)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.4),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xff8a4b00),
            ),
            child: Text(
              '$best\nTimes',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1.05,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              LuckyGifts.bannerText(widget.senderName, r.giftName, best),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xff5a3200),
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          ClipOval(child: Image.asset(r.giftAsset, width: 40, height: 40, fit: BoxFit.cover)),
        ],
      ),
    );
  }

  Widget _splash(int best, double t) {
    final pop = Curves.elasticOut.transform(((t - 0.25) / 0.3).clamp(0.0, 1.0));
    final color = switch (best) {
      >= 1000 => const Color(0xffffd94d),
      >= 250 => const Color(0xffff5fa2),
      >= 100 => const Color(0xffb388ff),
      _ => const Color(0xff64b5f6),
    };
    return Transform.scale(
      scale: 0.4 + 0.6 * pop,
      child: Text(
        'x$best',
        style: TextStyle(
          color: color,
          fontSize: 92,
          fontWeight: FontWeight.w900,
          shadows: const [
            Shadow(color: Colors.white, blurRadius: 18),
            Shadow(color: Color(0x99000000), blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
      ),
    );
  }

  Widget _congrats(LuckySendResult r, int best) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 270),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff7b1fa2), Color(0xff4a148c)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xffffcf64), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(child: Image.asset(r.giftAsset, width: 38, height: 38, fit: BoxFit.cover)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '${LuckyGifts.congratsText(r.giftName, best, r.price)}'
              '${r.wins.length > 1 ? ' (+${r.wins.length - 1} more, total back ${numberText(r.totalWinBack)})' : ''}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
