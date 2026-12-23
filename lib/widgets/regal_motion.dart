import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/event_art.dart';

const gold = Color(0xffffd780),
    pearl = Color(0xfffff3de),
    ink = Color(0xff180e1b);
const gilded = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xffffedaf), Color(0xffffc343), Color(0xffed9b13)],
);
const lead = TextStyle(color: pearl, fontWeight: FontWeight.w800, fontSize: 18);
const soft = TextStyle(color: Color(0xffe3cbd2), height: 1.35, fontSize: 14);
BoxDecoration panel() => BoxDecoration(
  gradient: const LinearGradient(
    colors: [Color(0xff462233), Color(0xff241724)],
  ),
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: const Color(0xff986534)),
);

class RegalMotion extends StatefulWidget {
  final String asset, kind;
  final bool loop;
  const RegalMotion(
    this.asset, {
    super.key,
    this.kind = 'gift',
    this.loop = true,
  });
  @override
  State<RegalMotion> createState() => _RegalMotionState();
}

class _RegalMotionState extends State<RegalMotion>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      clock.value = .5;
    } else if (!clock.isAnimating) {
      if (widget.loop) {
        clock.repeat();
      } else {
        clock.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.kind.toLowerCase().contains('entry');
    final mic = widget.kind.toLowerCase().contains('mic');
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: clock,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(widget.asset, fit: BoxFit.contain),
        ),
        builder: (_, child) {
          final t = clock.value;
          final phase = math.sin(t * 2 * math.pi);
          return CustomPaint(
            foregroundPainter: _Glints(t, mic),
            child: FractionalTranslation(
              translation: Offset(
                entry ? -.24 * math.pow(1 - (t * 4).clamp(0, 1), 3) : 0,
                -.012 * phase,
              ),
              child: Transform.scale(scale: .956 + .035 * phase, child: child),
            ),
          );
        },
      ),
    );
  }
}

class _Glints extends CustomPainter {
  final double t;
  final bool mic;
  _Glints(this.t, this.mic);
  @override
  void paint(Canvas c, Size size) {
    final paint = Paint()..strokeCap = StrokeCap.round;
    final s = size.shortestSide;
    for (var i = 0; i < 14; i++) {
      final a = 2 * math.pi * i / 14 + .12 * math.sin(2 * math.pi * t);
      final pulse = math
          .pow(math.sin(math.pi * (t * 2 + i * .38)), 6)
          .toDouble();
      final p = Offset(
        size.width * (.5 + .4 * math.cos(a)),
        size.height * (.5 + .4 * math.sin(a)),
      );
      final r = s * .028 * pulse;
      paint
        ..color = pearl.withValues(alpha: pulse)
        ..strokeWidth = math.max(1, s * .006);
      c.drawLine(p - Offset(r, 0), p + Offset(r, 0), paint);
      c.drawLine(p - Offset(0, r * 1.5), p + Offset(0, r * 1.5), paint);
    }
    if (mic) {
      paint
        ..color = gold
        ..strokeWidth = s * .014;
      for (int i = 0; i < 25; i++) {
        final p = Offset(size.width * (.14 + .03 * i), size.height * .84);
        final d = Offset(
          0,
          s * (.012 + .07 * math.sin(2 * math.pi * (3 * t + i * .19)).abs()),
        );
        c.drawLine(p - d, p + d, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Glints old) => old.t != t || old.mic != mic;
}

void previewArt(
  BuildContext context,
  String label,
  String asset, {
  String? kind,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: ink,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: gold),
        borderRadius: BorderRadius.circular(28),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const SizedBox(width: 48),
                const Expanded(
                  child: Text(
                    'PREVIEW',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, color: pearl),
                ),
              ],
            ),
            SizedBox.square(
              dimension: math.min(290, MediaQuery.sizeOf(ctx).width * .6),
              child: RegalMotion(asset, kind: kind ?? label),
            ),
            Text(label, textAlign: TextAlign.center, style: lead),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
}

class ArtButton extends StatelessWidget {
  final String asset, label;
  final Widget child;
  final String? kind;
  const ArtButton(
    this.label,
    this.asset, {
    super.key,
    required this.child,
    this.kind,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Preview $label',
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => previewArt(context, label, asset, kind: kind),
      child: child,
    ),
  );
}

class RewardShelf extends StatelessWidget {
  final String event;
  final int rank;
  const RewardShelf(this.event, this.rank, {super.key});
  @override
  Widget build(BuildContext context) {
    final vip = rewardLevels[rank - 1];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
      decoration: panel(),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 40,
                child: RegalMotion(art('fest_14')),
              ),
              const SizedBox(width: 8),
              Text('TOP $rank', style: lead.copyWith(color: gold)),
              const Spacer(),
              const Text('7 Days', style: soft),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (_, box) {
              final w =
                  box.maxWidth /
                  (box.maxWidth < 275 ||
                          MediaQuery.textScalerOf(context).scale(14) > 17
                      ? 3
                      : 5);
              return Wrap(
                alignment: WrapAlignment.center,
                runSpacing: 12,
                children: [
                  for (final k in [...rewardKinds.keys, 'vip'])
                    Builder(
                      builder: (_) {
                        final label = rewardKinds[k] ?? 'VIP $vip';
                        final asset = rewardArt(event, vip, k);
                        return SizedBox(
                          width: w,
                          child: ArtButton(
                            label,
                            asset,
                            child: Column(
                              children: [
                                Container(
                                  width: w - 5,
                                  height: w - 5,
                                  decoration: BoxDecoration(
                                    color: ink,
                                    border: Border.all(
                                      color: const Color(0xffbb884c),
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(13),
                                    child: Image.asset(
                                      asset,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: pearl,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
