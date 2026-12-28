import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum RoomScene { vip, box, birthday, gift }

const sceneLabels = {
  RoomScene.vip: 'VIP 1 · Entry',
  RoomScene.box: 'Box opening',
  RoomScene.birthday: 'Happy Birthday',
};
const sceneLengths = {
  RoomScene.vip: 5500,
  RoomScene.box: 8000,
  RoomScene.birthday: 10000,
  RoomScene.gift: 2400,
};

void showMagicMenu(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in sceneLabels.entries)
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(entry.value),
              onTap: () {
                Navigator.pop(ctx);
                previewMagic(context, entry.key);
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> previewMagic(BuildContext context, RoomScene scene) {
  return showGeneralDialog<void>(
    context: context,
    barrierLabel: 'Close',
    barrierDismissible: true,
    barrierColor: Colors.black54,
    pageBuilder: (ctx, _, _) => Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: RoomMagic(
                scene: scene,
                onEnd: () {
                  if (ctx.mounted && ModalRoute.of(ctx)?.isCurrent == true) {
                    Navigator.pop(ctx);
                  }
                },
              ),
            ),
            Positioned(
              left: 16,
              top: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PREVIEW',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: 4,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The clip is applied only at display time. The source art stays untouched.
class RoomIconClip extends CustomClipper<Path> {
  final String asset;
  const RoomIconClip(this.asset);
  @override
  Path getClip(Size size) {
    final p = Path();
    if (asset.contains('chat')) {
      p
        ..moveTo(18, 109)
        ..lineTo(25, 84)
        ..quadraticBezierTo(-3, 58, 11, 26)
        ..quadraticBezierTo(22, 0, 62, 3)
        ..quadraticBezierTo(111, 5, 112, 49)
        ..quadraticBezierTo(115, 96, 48, 94)
        ..close();
    } else if (asset.contains('mute')) {
      p
        ..addRect(const Rect.fromLTWH(0, 0, 120, 104))
        ..addRect(const Rect.fromLTWH(46, 103, 25, 11))
        ..addOval(const Rect.fromLTWH(41, 109, 37, 8));
    } else if (asset.contains('gift')) {
      p
        ..moveTo(0, 12)
        ..lineTo(120, 12)
        ..lineTo(120, 98)
        ..lineTo(65, 115)
        ..lineTo(0, 100)
        ..close();
    } else if (asset.contains('speaker')) {
      p
        ..moveTo(0, 0)
        ..lineTo(120, 0)
        ..lineTo(120, 76)
        ..lineTo(80, 66)
        ..lineTo(70, 91)
        ..lineTo(54, 80)
        ..lineTo(57, 98)
        ..lineTo(29, 99)
        ..lineTo(12, 74)
        ..lineTo(0, 70)
        ..close();
    } else if (asset.contains('mail')) {
      p.addRect(const Rect.fromLTWH(0, 19, 120, 85));
    } else if (asset.contains('emoji')) {
      p.addOval(const Rect.fromLTWH(7, 2, 105, 107));
    } else {
      p.addOval(const Rect.fromLTWH(15, 23, 88, 88));
    }
    return p.transform(
      Matrix4.diagonal3Values(size.width / 120, size.height / 120, 1).storage,
    );
  }

  @override
  bool shouldReclip(RoomIconClip old) => asset != old.asset;
}

/// Paint a cell of the bundled 2 x 2 atlas without a second decode.
class _Cell extends StatelessWidget {
  final int cell;
  final bool world;
  const _Cell(this.cell, {this.world = false});
  @override
  Widget build(BuildContext context) => ClipRect(
    child: Align(
      alignment: Alignment(cell.isOdd ? 0.99 : -.99, cell < 2 ? -.99 : .99),
      widthFactor: .495,
      heightFactor: .495,
      child: Image.asset(
        'assets/generated/room_${world ? "worlds" : "magic"}.webp',
        filterQuality: FilterQuality.medium,
        fit: BoxFit.contain,
      ),
    ),
  );
}

class RoomMagic extends StatelessWidget {
  final RoomScene scene;
  final String? detail;
  final VoidCallback onEnd;
  const RoomMagic({
    super.key,
    required this.scene,
    this.detail,
    required this.onEnd,
  });
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: still ? 1800 : sceneLengths[scene]!),
      onEnd: onEnd,
      builder: (_, value, _) =>
          RoomFrame(scene: scene, t: still ? 0.78 : value, detail: detail),
    );
  }
}

class RoomFrame extends StatelessWidget {
  final RoomScene scene;
  final double t;
  final String? detail;
  const RoomFrame({
    super.key,
    required this.scene,
    required this.t,
    this.detail,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (ctx, b) {
      final w = b.maxWidth, h = b.maxHeight;
      final d = math.min(w, h * .65);
      double phase(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
      double ease(double a, double b) =>
          Curves.easeOutCubic.transform(phase(a, b));
      final vip = scene == RoomScene.vip,
          box = scene == RoomScene.box,
          party = scene == RoomScene.birthday,
          generic = scene == RoomScene.gift;
      final open = box && t >= .75;
      final glow = vip
          ? const Color(0xff78fbff)
          : party
          ? const Color(0xffffc1b5)
          : const Color(0xffffcd5a);
      Widget layer(
        int index,
        double y,
        double side, {
        bool world = false,
        double alpha = 1,
        double x = 0,
      }) => Positioned(
        left: (w - side) / 2 + x,
        top: h * y - side / 2,
        width: side,
        height: side,
        child: Opacity(
          opacity: alpha.clamp(0.0, 1.0),
          child: FittedBox(
            fit: BoxFit.cover,
            child: world
                ? ShaderMask(
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black,
                        Colors.black,
                        Colors.transparent,
                      ],
                      stops: [0, .18, .85, 1],
                    ).createShader(r),
                    blendMode: BlendMode.dstIn,
                    child: RepaintBoundary(child: _Cell(index, world: true)),
                  )
                : RepaintBoundary(child: _Cell(index)),
          ),
        ),
      );
      Widget title(String text, double y, double size, {double alpha = 1}) =>
          Positioned(
            top: y * h,
            left: 18,
            right: 18,
            child: Opacity(
              opacity: alpha,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: size,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: .8,
                      color: const Color(0xfffff4ca),
                      shadows: [
                        const Shadow(
                          color: Color(0xff6c2e04),
                          offset: Offset(0, 2),
                          blurRadius: 3,
                        ),
                        Shadow(color: glow, blurRadius: 14),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
      final worldSize = math.max(w * 1.02, d * 1.38);
      final flash = box
          ? 0.75
          : party
          ? 0.49
          : .24;
      return ClipRect(
        child: Opacity(
          opacity: ease(0, .09) * (1 - phase(.90, 1)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!generic)
                Positioned.fill(
                  child: ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black,
                        Colors.black,
                        Colors.transparent,
                      ],
                      stops: [0, .22, .81, 1],
                    ).createShader(rect),
                    blendMode: BlendMode.dstIn,
                    child: SizedBox.expand(
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned.fill(
                            child: ColoredBox(
                              color: vip
                                  ? const Color(0xff0c2444)
                                  : box
                                  ? const Color(0xff351505)
                                  : const Color(0xff702647),
                            ),
                          ),
                          layer(
                            vip
                                ? 0
                                : box
                                ? 2
                                : 3,
                            .53,
                            worldSize * (1 + .05 * t),
                            world: true,
                          ),
                          if (party)
                            layer(
                              1,
                              .53,
                              worldSize * (1 + .05 * t),
                              world: true,
                              alpha: phase(.45, .51),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (vip)
                layer(
                  0,
                  .76 - .23 * ease(.04, .35) + .014 * math.sin(12 * t),
                  d * .88,
                  x: d * .31 * (1 - ease(0, .34)),
                  alpha: ease(.04, .23),
                ),
              if (box) ...[
                layer(
                  open ? 2 : 3,
                  .59,
                  d * .72,
                  alpha: open
                      ? 1
                      : .62 +
                            .38 *
                                math
                                    .pow(math.cos(t * math.pi * 8), 2)
                                    .toDouble(),
                  x: open ? 0 : math.sin(t * 80) * phase(.48, .74) * d * .014,
                ),
                if (t >= .125 && !open)
                  title(
                    '${6 - (t * 8).floor()}',
                    .265,
                    d * .24 * (1 + .13 * math.pow(1 - (t * 8) % 1, 3)),
                    alpha: ease(.125, .15),
                  ),
                if (detail != null) title(detail!, .77, 20),
              ],
              if (party) ...[
                if (t < .5)
                  Positioned(
                    top: h * (.62 - .22 * ease(0, .34)),
                    left: w * .18,
                    right: w * .18,
                    child: Opacity(
                      opacity: 1 - phase(.42, .5),
                      child: ClipPath(
                        clipper: const _Cake(),
                        child: Image.asset(
                          'assets/generated/gift_birthday.webp',
                        ),
                      ),
                    ),
                  ),
                if (t >= .45)
                  layer(
                    1,
                    .71 - .15 * ease(.46, .7),
                    d * .91,
                    alpha: ease(.46, .6),
                  ),
                title(
                  'Happy Birthday',
                  .24 - .012 * ease(.03, .28),
                  d * .119,
                  alpha: ease(.03, .27),
                ),
              ],
              if (generic && detail != null)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.asset(detail!, width: d * .66),
                  ),
                ),
              if (vip) ...[
                title('VIP 1', .78, 28),
                if (detail != null) title('$detail Enter the Room', .83, 18),
              ],
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MagicParticles(t, scene, glow, flash),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MagicParticles extends CustomPainter {
  final double t, flash;
  final RoomScene scene;
  final Color tint;
  const _MagicParticles(this.t, this.scene, this.tint, this.flash);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final center = Offset(w / 2, h * .53);
    final paint = Paint();
    final phase = ((t - flash) / .23).clamp(0.0, 1.0);
    final radius = w * (.2 + .64 * phase);
    if (phase > 0 && phase < 1) {
      paint.shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: .85 * (1 - phase)),
          tint.withValues(alpha: .38 * (1 - phase)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
      c.drawCircle(center, radius, paint);
      paint.shader = null;
    }
    if (scene == RoomScene.birthday) {
      for (int i = 0; i < 4; i++) {
        final step = (t * 3 + i * .27) % 1;
        final seed = Offset(
          w * (i.isEven ? 0.15 : 0.85),
          h * (.30 + .12 * (i % 3)),
        );
        for (int j = 0; j < 32; j++) {
          final a = math.pi / 16 * j;
          final len = w * .26 * (1 - math.pow(1 - step, 3)) * (.7 + j % 2 * .3);
          final end =
              seed +
              Offset(
                math.cos(a) * len,
                math.sin(a) * len + h * .14 * step * step,
              );
          paint
            ..color = Color.lerp(
              tint,
              Colors.white,
              step,
            )!.withValues(alpha: 1 - step)
            ..strokeWidth = 1.4;
          c.drawLine(
            end,
            end - Offset(math.cos(a) * 5, math.sin(a) * 5 + 5 * step),
            paint,
          );
        }
      }
    }
    final rnd = math.Random(32);
    for (int i = 0; i < 105; i++) {
      final seed = rnd.nextDouble(), a = rnd.nextDouble() * 2 * math.pi;
      final big = i % 6 == 0;
      final y =
          ((seed +
              (scene == RoomScene.birthday ? t : -t) *
                  (.5 + .7 * rnd.nextDouble())) %
          1);
      final x = (a / (2 * math.pi) + .06 * math.sin(12 * t + seed * 19));
      final opacity =
          (math.sin(math.pi * y) * (.6 + .4 * math.sin(35 * t + a * 19))).clamp(
            0.0,
            1.0,
          );
      final point = Offset(w * x, h * (.12 + .82 * y));
      paint.color = (i.isEven ? tint : Colors.white).withValues(alpha: opacity);
      if (big) {
        final r = 1 + 4 * opacity;
        c.drawLine(
          point - Offset(r, 0),
          point + Offset(r, 0),
          paint..strokeWidth = 1,
        );
        c.drawLine(
          point - Offset(0, r * 1.4),
          point + Offset(0, r * 1.4),
          paint,
        );
      }
      c.drawCircle(point, .7 + seed * 1.3, paint);
      if (phase > 0 && phase < 1) {
        final distance = w * (.2 + .55 * seed) * (1 - math.pow(1 - phase, 2));
        final pos =
            center +
            Offset(
              math.cos(a) * distance,
              math.sin(a) * distance + w * .58 * phase * phase,
            );
        paint.color = (i.isEven ? tint : Colors.white).withValues(
          alpha: 1 - phase,
        );
        c.drawCircle(pos, 1 + seed * 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_MagicParticles old) => old.t != t || old.scene != scene;
}

class _Cake extends CustomClipper<Path> {
  const _Cake();
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(59, 260)
      ..lineTo(68, 211)
      ..lineTo(84, 204)
      ..lineTo(86, 162)
      ..lineTo(105, 156)
      ..lineTo(105, 116)
      ..lineTo(120, 110);
    for (int x = 122; x <= 180; x += 14) {
      path
        ..lineTo(x - 2, 108)
        ..lineTo(x - 2, 69)
        ..lineTo(x + 2, 69)
        ..lineTo(x + 2, 108);
    }
    path
      ..lineTo(195, 116)
      ..lineTo(195, 155)
      ..lineTo(214, 161)
      ..lineTo(216, 204)
      ..lineTo(231, 211)
      ..lineTo(241, 260)
      ..cubicTo(235, 280, 73, 282, 59, 260)
      ..close();
    for (final p in [
      const Offset(90, 74),
      const Offset(155, 41),
      const Offset(213, 85),
    ]) {
      path
        ..addOval(Rect.fromCenter(center: p, width: 37, height: 45))
        ..addRect(Rect.fromLTWH(p.dx - 1, p.dy + 21, 2, 17));
    }
    return path.transform(
      Matrix4.diagonal3Values(size.width / 300, size.height / 300, 1).storage,
    );
  }

  @override
  bool shouldReclip(_Cake old) => false;
}
