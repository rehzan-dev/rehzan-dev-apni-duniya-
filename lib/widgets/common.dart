import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

/// Light pastel page background (pearl -> light pink -> lavender) with a
/// standard app bar. Title and back icon are dark plum — never white,
/// because the background is light.
class GradientScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBack;
  const GradientScaffold({super.key, required this.title, required this.body, this.actions, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    if (showBack)
                      IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepPurple, size: 20), onPressed: () => Navigator.pop(context))
                    else
                      const SizedBox(width: 12),
                    Expanded(child: Text(title, style: const TextStyle(color: AppColors.deepPurple, fontSize: 19, fontWeight: FontWeight.w700))),
                    ...?actions,
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.bgSoft,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                  ),
                  child: body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular avatar with deterministic gradient from the user's name,
/// replaced by the real photo once profile photos are uploaded.
class UserAvatar extends StatelessWidget {
  final AppUser user;
  final double size;
  final bool showFrame;
  const UserAvatar({super.key, required this.user, this.size = 48, this.showFrame = false});

  @override
  Widget build(BuildContext context) {
    // Medium pastel tones — white initials stay readable on all of them.
    final colors = [
      const Color(0xFFE85AA0), const Color(0xFF359DEB), const Color(0xFF8D55CE),
      const Color(0xFFC2185B), const Color(0xFF0277BD), const Color(0xFFD81B60),
    ];
    final c = colors[user.name.hashCode.abs() % colors.length];
    final initials = user.name.trim().isEmpty ? '?' : user.name.trim().split(' ').map((w) => w[0]).take(2).join();
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [c, c.withOpacity(0.65)]),
        border: showFrame ? Border.all(color: AppColors.gold, width: 2.5) : null,
      ),
      alignment: Alignment.center,
      child: Text(initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.38)),
    );
  }
}

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  const GoldButton({super.key, required this.label, this.onPressed, this.icon, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))]),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          child: Padding(
            padding: compact ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8) : const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, color: AppColors.deepPurple, size: compact ? 15 : 19), const SizedBox(width: 6)],
              Text(label, style: TextStyle(color: AppColors.deepPurple, fontWeight: FontWeight.w800, fontSize: compact ? 12.5 : 15)),
            ]),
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
      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
      child: Text('Lv.$level', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.deepPurple)),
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

/// Glossy 3D-style icon chip — the client's rule is NO emojis anywhere,
/// so every visual symbol in the app is a rendered icon like this one.
class GlossyIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Gradient? gradient;
  final Color? color;
  const GlossyIcon({super.key, required this.icon, this.size = 48, this.gradient, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient ?? AppColors.pinkGradient,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Stack(alignment: Alignment.center, children: [
        Positioned(
          top: size * 0.08,
          child: Container(
            width: size * 0.55, height: size * 0.26,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.35), borderRadius: BorderRadius.circular(size)),
          ),
        ),
        Icon(icon, color: color ?? Colors.white, size: size * 0.52),
      ]),
    );
  }
}

/// Icon for a gift (by catalog id) — replaces the old emoji artwork.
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
      _ => AppColors.pinkGradient,
    };

/// Circular country badge with the ISO code (flag emojis are not used —
/// client rule: no emojis anywhere in the app).
class CountryBadge extends StatelessWidget {
  final String code;
  final double size;
  const CountryBadge({super.key, required this.code, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.blueGradient,
        border: Border.all(color: AppColors.gold, width: 1.6),
      ),
      alignment: Alignment.center,
      child: Text(code, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.32)),
    );
  }
}
