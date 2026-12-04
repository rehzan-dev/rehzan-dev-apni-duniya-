import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'royal_ui.dart';

/// Royal cosmic gradient page scaffold matching the Apni Duniya luxury design system.
class GradientScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBack;
  const GradientScaffold({super.key, required this.title, required this.body, this.actions, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepPurple,
      body: RoyalBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                child: Row(
                  children: [
                    if (showBack)
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.cardGlassGradient,
                            border: Border.all(color: AppColors.gold, width: 1.5),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new, color: AppColors.goldLight, size: 16),
                        ),
                      )
                    else
                      const SizedBox(width: 8),
                    const SizedBox(width: 10),
                    const AdCrownLogo(size: 32, showCrown: false),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ShaderMask(
                        shaderCallback: (b) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white, Color(0xFFFFE58F)],
                        ).createShader(b),
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                    ...?actions,
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular avatar with deterministic rich gradient and optional metallic gold crown ring.
class UserAvatar extends StatelessWidget {
  final AppUser user;
  final double size;
  final bool showFrame;
  const UserAvatar({super.key, required this.user, this.size = 48, this.showFrame = false});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFF2E93), const Color(0xFF2456E6), const Color(0xFF7B1FE0),
      const Color(0xFFB5179E), const Color(0xFF00A8E8), const Color(0xFFE0218A),
    ];
    final c = colors[user.name.hashCode.abs() % colors.length];
    final initials = user.name.trim().isEmpty ? '?' : user.name.trim().split(' ').where((w) => w.isNotEmpty).map((w) => w[0]).take(2).join().toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: showFrame ? AppColors.goldBorderGradient : LinearGradient(colors: [AppColors.gold.withOpacity(0.65), AppColors.pink.withOpacity(0.65)]),
        boxShadow: [
          if (showFrame) BoxShadow(color: AppColors.gold.withOpacity(0.45), blurRadius: 10, spreadRadius: 1),
          const BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      padding: EdgeInsets.all(showFrame ? 2.6 : 1.5),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c, c.withOpacity(0.55), AppColors.deepPurple],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.35,
            shadows: const [Shadow(color: Colors.black45, blurRadius: 3)],
          ),
        ),
      ),
    );
  }
}

/// 3D Bevelled Metallic Gold Glossy Button matching Verify / Save / Send Gift / Redeem Now.
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  const GoldButton({super.key, required this.label, this.onPressed, this.icon, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.goldLight, width: 1.5),
        boxShadow: [
          BoxShadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 3)),
          const BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          child: Padding(
            padding: compact ? const EdgeInsets.symmetric(horizontal: 14, vertical: 7) : const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.textOnGold, size: compact ? 15 : 19),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textOnGold,
                      fontWeight: FontWeight.w900,
                      fontSize: compact ? 12.5 : 15.5,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LevelChip extends StatelessWidget {
  final int level;
  const LevelChip({super.key, required this.level});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.goldLight, width: 0.9),
      ),
      child: Text('Lv.$level', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: AppColors.textOnGold)),
    );
  }
}

String formatCount(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

/// Full money formatting with thousands separators — Rs 1,000 not "Rs 1.0K".
String fmtMoney(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return (n < 0 ? '-' : '') + buf.toString();
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}

/// Glossy 3D-style circular icon badge with metallic gold rim.
class GlossyIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Gradient? gradient;
  final Color? color;
  const GlossyIcon({super.key, required this.icon, this.size = 48, this.gradient, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient ?? AppColors.pinkGradient,
        border: Border.all(color: AppColors.gold.withOpacity(0.85), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3)),
          BoxShadow(color: AppColors.gold.withOpacity(0.2), blurRadius: 8),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.08,
            child: Container(
              width: size * 0.54,
              height: size * 0.24,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.32), borderRadius: BorderRadius.circular(size)),
            ),
          ),
          Icon(icon, color: color ?? Colors.white, size: size * 0.5),
        ],
      ),
    );
  }
}

/// Icon for a gift (by catalog id).
IconData giftIcon(Gift g) => switch (g.id) {
      'rose' => Icons.local_florist,
      'heart' => Icons.favorite,
      'teddy' => Icons.toys,
      'ring' => Icons.diamond,
      'perfume' => Icons.spa,
      'car' => Icons.directions_car,
      'crown' => Icons.workspace_premium,
      'castle' => Icons.castle,
      'rocket' => Icons.rocket_launch,
      'yacht' => Icons.sailing,
      _ => Icons.card_giftcard,
    };

Gradient giftGradient(Gift g) => switch (g.id) {
      'rose' => AppColors.pinkGradient,
      'heart' => AppColors.pinkGradient,
      'ring' => AppColors.blueGradient,
      'car' => AppColors.blueGradient,
      'yacht' => AppColors.blueGradient,
      'crown' => AppColors.goldGradient,
      'castle' => AppColors.goldGradient,
      _ => AppColors.purpleGradient,
    };

/// Circular country badge with ISO code and gold rim.
class CountryBadge extends StatelessWidget {
  final String code;
  final double size;
  const CountryBadge({super.key, required this.code, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.blueGradient,
        border: Border.all(color: AppColors.gold, width: 1.8),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 2))],
      ),
      alignment: Alignment.center,
      child: Text(code, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: size * 0.32)),
    );
  }
}
