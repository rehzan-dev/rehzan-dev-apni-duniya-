import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

/// Purple gradient page background with a standard app bar.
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
                      IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20), onPressed: () => Navigator.pop(context))
                    else
                      const SizedBox(width: 12),
                    Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700))),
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
    final colors = [
      const Color(0xFF7B1FA2), const Color(0xFF00897B), const Color(0xFF3949AB),
      const Color(0xFFC2185B), const Color(0xFF6D4C41), const Color(0xFF00838F),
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
  const GoldButton({super.key, required this.label, this.onPressed, this.icon});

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
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, color: AppColors.deepPurple, size: 19), const SizedBox(width: 8)],
              Text(label, style: const TextStyle(color: AppColors.deepPurple, fontWeight: FontWeight.w800, fontSize: 15)),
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

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}
