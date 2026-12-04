import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Cosmic magenta-purple-indigo background with subtle stars, bokeh orbs,
/// and optional ornate metallic gold screen frame.
class RoyalBackground extends StatelessWidget {
  final Widget child;
  final bool showGoldFrame;
  final Gradient? gradient;
  const RoyalBackground({
    super.key,
    required this.child,
    this.showGoldFrame = false,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: gradient ?? AppColors.royalBgGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(child: CustomPaint(painter: _SparkleFieldPainter())),
          if (showGoldFrame)
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.gold.withOpacity(0.85), width: 2.2),
                    boxShadow: [
                      BoxShadow(color: AppColors.gold.withOpacity(0.18), blurRadius: 14, spreadRadius: 1),
                    ],
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _SparkleFieldPainter extends CustomPainter {
  const _SparkleFieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Soft ambient radial glows
    final pinkGlow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0x55FF3EA5), const Color(0x00FF3EA5)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.5, size.height * 0.12), radius: size.width * 0.65));
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.12), size.width * 0.65, pinkGlow);

    final blueGlow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0x442979FF), const Color(0x002979FF)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.85, size.height * 0.78), radius: size.width * 0.55));
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.78), size.width * 0.55, blueGlow);

    // Deterministic bokeh dots & 4-point gold sparkles
    final starPaint = Paint()..color = const Color(0xAAFFE89A);
    final bokehPaint = Paint()..color = const Color(0x28FF9CE3);
    final rng = math.Random(42);
    for (int i = 0; i < 28; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = 1.2 + rng.nextDouble() * 2.4;
      if (i % 3 == 0) {
        _drawFourPointStar(canvas, Offset(x, y), r * 2.6, starPaint);
      } else {
        canvas.drawCircle(Offset(x, y), r * 2.2, bokehPaint);
        canvas.drawCircle(Offset(x, y), r * 0.7, starPaint);
      }
    }
  }

  void _drawFourPointStar(Canvas canvas, Offset c, double r, Paint paint) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Signature AD Crown Logo matching all 24 design screens.
class AdCrownLogo extends StatelessWidget {
  final double size;
  final bool showCrown;
  const AdCrownLogo({super.key, this.size = 54, this.showCrown = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: showCrown ? size * 1.15 : size,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldBorderGradient,
              boxShadow: [
                BoxShadow(color: AppColors.gold.withOpacity(0.45), blurRadius: 12, spreadRadius: 1),
                const BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4)),
              ],
            ),
            padding: EdgeInsets.all(size * 0.065),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF2E93), Color(0xFF6B1BD8), Color(0xFF1D4ED8)],
                ),
              ),
              alignment: Alignment.center,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFF5C3), Color(0xFFFFD24C), Color(0xFFFF5DA2)],
                ).createShader(bounds),
                child: Text(
                  'AD',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    height: 1,
                    shadows: const [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                ),
              ),
            ),
          ),
          if (showCrown)
            Positioned(
              top: -size * 0.08,
              child: Icon(
                Icons.workspace_premium,
                color: AppColors.goldLight,
                size: size * 0.42,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
              ),
            ),
        ],
      ),
    );
  }
}

/// Top brand header bar used across Apni Duniya screens (AD Logo + "Apni Duniya"
/// gold-embossed title + subtitle + optional back button & trailing widget).
class RoyalBrandHeader extends StatelessWidget {
  final String subtitle;
  final bool showBack;
  final Widget? trailing;
  final String? customTitle;
  const RoyalBrandHeader({
    super.key,
    this.subtitle = 'Voice · Chat · Earn',
    this.showBack = true,
    this.trailing,
    this.customTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: [
          if (showBack) ...[
            _RoyalCircleBackButton(onTap: () => Navigator.pop(context)),
            const SizedBox(width: 8),
          ],
          const AdCrownLogo(size: 40),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Color(0xFFFFE58F), Color(0xFFF5B82E)],
                  ).createShader(b),
                  child: Text(
                    customTitle ?? 'Apni Duniya',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
                    ),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.goldLight, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _RoyalCircleBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RoyalCircleBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.cardGlassGradient,
          border: Border.all(color: AppColors.gold, width: 1.5),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: const Icon(Icons.arrow_back_ios_new, color: AppColors.goldLight, size: 16),
      ),
    );
  }
}

/// Gold-bordered glossy dark glass card matching the 24 design screens.
class RoyalCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Gradient? gradient;
  final double borderRadius;
  final double borderWidth;
  final Color? borderColor;
  final VoidCallback? onTap;

  const RoyalCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.gradient,
    this.borderRadius = 20,
    this.borderWidth = 1.5,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: gradient ?? AppColors.cardGlassGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? AppColors.gold.withOpacity(0.82), width: borderWidth),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4)),
          BoxShadow(color: AppColors.pink.withOpacity(0.08), blurRadius: 12),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(14),
            child: child,
          ),
        ),
      ),
    );
    return box;
  }
}

/// Ornate metallic gold ribbon banner (e.g. MY WALLET, NOTIFICATIONS, PK BATTLE).
class RoyalRibbon extends StatelessWidget {
  final String text;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  const RoyalRibbon({super.key, required this.text, this.leadingIcon, this.trailingIcon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.goldLight, width: 1.6),
        boxShadow: [
          BoxShadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 3)),
          const BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, color: AppColors.textOnGold, size: 17),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textOnGold,
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
                letterSpacing: 1.0,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 6),
            Icon(trailingIcon, color: AppColors.textOnGold, size: 17),
          ],
        ],
      ),
    );
  }
}

/// Coin / Diamond pill shown in top headers.
class RoyalCurrencyPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final Gradient? gradient;
  final VoidCallback? onTap;
  const RoyalCurrencyPill({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.text,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: gradient ?? AppColors.cardGlassGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gold, width: 1.3),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 2))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 15),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section heading with golden sparkle icon and optional See All action.
class RoyalSectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  const RoyalSectionHeader({super.key, required this.title, this.icon, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.goldBright, size: 18),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 0.3,
              shadows: [Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 1))],
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          InkWell(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                '$actionLabel >',
                style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ),
      ],
    );
  }
}

/// Glossy red LIVE pill badge.
class LiveBadge extends StatelessWidget {
  final String text;
  const LiveBadge({super.key, this.text = 'LIVE'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF2E63), Color(0xFFD50032)]),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white70, width: 0.8),
        boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 6)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.6)),
        ],
      ),
    );
  }
}
