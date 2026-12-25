import '../data/demo_data.dart' show honorBadges;
import '../data/flag_names.dart';
import '../data/event_art.dart';

import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import 'brand_interaction.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../data/levels.dart';

/// Hoby Lottie animation (v1.6.0) with a graceful fallback: if the asset
/// fails to load, a glossy icon is shown instead so the UI never breaks.
class LottieAnim extends StatelessWidget {
  final String asset;
  final double size;
  final bool repeat;
  const LottieAnim({
    super.key,
    required this.asset,
    this.size = 120,
    this.repeat = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        asset,
        width: size,
        height: size,
        repeat: repeat,
        errorBuilder: (_, __, ___) => GlossyIcon(
          icon: Icons.auto_awesome,
          size: size,
          gradient: AppColors.goldGradient,
          color: AppColors.deepPurple,
        ),
      ),
    );
  }
}

/// High-contrast page header above a pastel reading surface.
class GradientScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBack;
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;

  /// Header gradient/text colour — defaults to the plum and pink
  /// gradient with white text; Nobility passes the Hoby gold gradient
  /// with dark-brown text instead.
  final Gradient? headerGradient;
  final Color headerColor;
  const GradientScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.showBack = true,
    this.onBack,
    this.bottom,
    this.headerGradient,
    this.headerColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: headerGradient ?? AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    if (showBack)
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: headerColor,
                          size: 20,
                        ),
                        onPressed: onBack ?? () => Navigator.pop(context),
                      )
                    else
                      const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: headerColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ...?actions,
                  ],
                ),
              ),
              if (bottom != null) bottom!,
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.bgSoft,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                  ),
                  child: Material(type: MaterialType.transparency, child: body),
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

  /// v1.9.0 — equipped avatar frame art (Daily Reward / Mall frame),
  /// drawn around the DP. Null = plain gold ring when [showFrame].
  final String? frameAsset;
  const UserAvatar({
    super.key,
    required this.user,
    this.size = 48,
    this.showFrame = false,
    this.frameAsset,
  });

  @override
  Widget build(BuildContext context) {
    const colors = [
      AppColors.primary,
      AppColors.purple,
      AppColors.royalBlue,
      AppColors.primaryDark,
      AppColors.success,
      AppColors.goldDark,
    ];
    final c = colors[user.name.hashCode.abs() % colors.length];
    final initials = user.name.trim().isEmpty
        ? '?'
        : user.name
              .trim()
              .split(RegExp(r'\s+'))
              .map((w) => w.characters.first)
              .take(2)
              .join();
    // v1.9.0 — real DP photo when the user picked one.
    final core = user.photoBytes != null
        ? ClipOval(
            child: Image.memory(
              user.photoBytes!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _initials(c, initials),
            ),
          )
        : _initials(c, initials);
    if (frameAsset == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: showFrame
              ? Border.all(color: AppColors.gold, width: 2.5)
              : null,
        ),
        child: core,
      );
    }
    // Frame art has a transparent centre; DP sits inside it.
    return SizedBox(
      width: size * 1.28,
      height: size * 1.28,
      child: Stack(
        alignment: Alignment.center,
        children: [
          core,
          IgnorePointer(
            child: Image.asset(
              frameAsset!,
              width: size * 1.28,
              height: size * 1.28,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _initials(Color c, String initials) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [c, Color.lerp(c, AppColors.launch, 0.28)!],
      ),
    ),
    alignment: Alignment.center,
    child: Text(
      initials,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: size * 0.38,
      ),
    ),
  );
}

/// v1.9.0 — premium generated 3D icon (golden, glossy) with a Material
/// fallback so the UI never breaks if an asset is missing.
class AssetIcon extends StatelessWidget {
  final String asset;
  final double size;
  final IconData fallback;
  const AssetIcon({
    super.key,
    required this.asset,
    this.size = 40,
    this.fallback = Icons.auto_awesome,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => GlossyIcon(
        icon: fallback,
        size: size,
        gradient: AppColors.goldGradient,
        color: AppColors.deepPurple,
      ),
    );
  }
}

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2084460A),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: BrandInteraction(
          radius: 28,
          onTap: onPressed,
          child: Padding(
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
                : const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
            // Center icon+text group even when the button is stretched
            // full-width (Align shrink-wraps under loose constraints,
            // centers under tight ones — size unchanged otherwise).
            child: Align(
              alignment: Alignment.center,
              widthFactor: 1,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: AppColors.goldText,
                      size: compact ? 15 : 19,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.goldText,
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 12.5 : 15,
                      ),
                    ),
                  ),
                ],
              ),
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
      ),
      child: Align(
        alignment: Alignment.center,
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          'Lv.$level',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.goldText,
          ),
        ),
      ),
    );
  }
}

/// v2.0.0 — client golden card: white, rounded, THICK metallic-gold
/// border, soft shadow (LEFT reference pages everywhere).
class GoldCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final VoidCallback? onTap;
  const GoldCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
    this.radius = 18,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: AppColors.goldCardBorder(),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withValues(alpha: 0.055),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    if (onTap == null) return card;
    return BrandInteraction(radius: radius, onTap: onTap, child: card);
  }
}

/// v2.0.0 — Jutt Sahib style Wealth/Charm badge (client): glossy pill
/// with a star + number ONLY, no "Lv." text. Wealth (sending) is
/// dark/strong, Charm (receiving) is light.
class StarLevelBadge extends StatelessWidget {
  final int level;
  final bool wealth;
  final VoidCallback? onTap;
  const StarLevelBadge({
    super.key,
    required this.level,
    required this.wealth,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = wealth
        ? const [Color(0xFF2E7D32), Color(0xFF43A047), Color(0xFF1B5E20)]
        : const [Color(0xFFF8BBD0), Color(0xFFF48FB1), Color(0xFFFCE4EC)];
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: wealth ? const Color(0xFF1B5E20) : const Color(0xFFF06292),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.star,
                size: 19,
                color: wealth
                    ? const Color(0xFFFFD54F)
                    : const Color(0xFFC2185B),
                shadows: const [
                  Shadow(
                    color: Colors.black26,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              const SizedBox(width: 5),
              Text(
                '$level',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: wealth ? Colors.white : const Color(0xFF880E4F),
                  shadows: wealth
                      ? const [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// v2.0.0 — glossy golden pill button (reference "more >" / "+ Post" /
/// "Mark all read" style): gold gradient, black bold text.
class GoldPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double fontSize;
  const GoldPillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return BrandInteraction(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppColors.goldPillGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.goldDeep, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldBorder.withValues(alpha: 0.35),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.goldText,
              fontWeight: FontWeight.w900,
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}

String formatCount(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

/// Full money formatting with thousands separators — Rs 1,000 not "Rs 1.0K".
/// Indian grouping exactly like the client's coin sheets:
/// 1,00,000 / 10,00,000 / 19,00,000.
String fmtMoney(int n) {
  final s = n.abs().toString();
  if (s.length <= 3) return (n < 0 ? '-' : '') + s;
  final head = s.substring(0, s.length - 3);
  final tail = s.substring(s.length - 3);
  final buf = StringBuffer();
  for (var i = 0; i < head.length; i++) {
    if (i > 0 && (head.length - i) % 2 == 0) buf.write(',');
    buf.write(head[i]);
  }
  return '${n < 0 ? '-' : ''}$buf,$tail';
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

/// Glossy 3D-style icon chip — the client's rule is NO emojis anywhere,
/// so every visual symbol in the app is a rendered icon like this one.
class GlossyIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Gradient? gradient;
  final Color? color;
  const GlossyIcon({
    super.key,
    required this.icon,
    this.size = 48,
    this.gradient,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient ?? AppColors.pinkGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.08,
            child: Container(
              width: size * 0.55,
              height: size * 0.26,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Icon(
            icon,
            color:
                color ??
                (gradient == AppColors.goldGradient
                    ? AppColors.goldText
                    : Colors.white),
            size: size * 0.52,
          ),
        ],
      ),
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
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.blueGradient,
        border: Border.all(color: AppColors.gold, width: 1.6),
      ),
      alignment: Alignment.center,
      child: flagNames.containsKey(code.toLowerCase())
          ? ClipOval(
              child: Image.asset(
                flag(code.toLowerCase()),
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
            )
          : Text(
              code,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.32,
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// v2.1.0 foundation widgets (client points 11/12/13/14/19)
// ---------------------------------------------------------------------------

/// Both profile and table use one winged emblem and band palette.
class SmallLevelBadge extends StatefulWidget {
  final int level;
  final bool sending, table;
  const SmallLevelBadge({
    super.key,
    required this.level,
    required this.sending,
    this.table = false,
  });
  @override
  State<SmallLevelBadge> createState() => _SmallLevelBadgeState();
}

class _SmallLevelBadgeState extends State<SmallLevelBadge>
    with SingleTickerProviderStateMixin {
  late final _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine.stop();
      _shine.value = 0;
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final send = widget.sending;
    final b = labelStyleFor(wealth: send, level: widget.level);
    final big = widget.table;
    final icon = big ? 39.0 : 27.0;
    final h = big ? 27.0 : 19.0;
    return Semantics(
      label: "${send ? 'Sending' : 'Receiving'} level ${widget.level}",
      excludeSemantics: true,
      child: SizedBox(
        width: big ? 80 : 55,
        height: h,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned.fill(
              left: icon * .29,
              top: 1,
              bottom: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(h),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      b.light,
                      b.label,
                      Color.lerp(b.label, Colors.black, send ? 0.32 : 0.06)!,
                    ],
                    stops: const [0, .22, .58, 1],
                  ),
                  border: Border.all(color: const Color(0xffffc34a), width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x402f1406),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(h),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedBuilder(
                        animation: _shine,
                        builder: (_, child) => FractionalTranslation(
                          translation: Offset(-1.2 + 4 * _shine.value, 0),
                          child: child,
                        ),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.transparent,
                                Color(0x70ffffff),
                                Colors.transparent,
                              ],
                              stops: [.32, .48, .64],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: icon * .61,
                          right: 4,
                          top: 1,
                          bottom: 1,
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${widget.level}',
                              style: TextStyle(
                                height: 1,
                                fontSize: big ? 15 : 11.5,
                                fontWeight: FontWeight.w900,
                                color: send
                                    ? Colors.white
                                    : const Color(0xff381432),
                                shadows: send
                                    ? const [
                                        Shadow(
                                          blurRadius: 2,
                                          offset: Offset(0, 1),
                                          color: Colors.black87,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // The original transparent atlas has two square cells with vertical padding.
            SizedBox(
              width: icon,
              height: h,
              child: ClipRect(
                child: OverflowBox(
                  minWidth: icon * 2,
                  maxWidth: icon * 2,
                  minHeight: icon,
                  maxHeight: icon,
                  alignment: send
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Image.asset(
                    'assets/generated/level_wings.webp',
                    cacheWidth: 384,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HonorIcons extends StatelessWidget {
  final Iterable<String> tags;
  const HonorIcons(this.tags, {super.key});
  @override
  Widget build(BuildContext context) {
    final earned = tags.toSet();
    if (earned.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tag in earned)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Tooltip(
                message: tag,
                child: Image.asset(
                  honorBadges.where((b) => b.name == tag).firstOrNull?.asset ??
                      'assets/generated/badge_10.webp',
                  width: 25,
                  height: 25,
                  semanticLabel: tag,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Glossy golden role/achievement chip (Agency / Coin Seller /
/// Manager / Official / honor tags) — client points 13/14.
class RoleTagChip extends StatelessWidget {
  final String label;
  const RoleTagChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE082), Color(0xFFFFB300), Color(0xFFFF8F00)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.goldDeep, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldBorder.withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.center,
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            color: AppColors.goldText,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// One sequence line of achieved tags (client point 14): chips flow
/// in a single line and wrap to the next line beyond screen width.
class TagsLine extends StatelessWidget {
  final List<String> tags;
  const TagsLine({super.key, required this.tags});

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: tags.map((t) => RoleTagChip(label: t)).toList(),
    );
  }
}

/// Golden placeholder shown while an artwork image is still loading
/// (web/slow network) so cards never look blank white or broken.
class GoldenImagePlaceholder extends StatelessWidget {
  final IconData icon;
  const GoldenImagePlaceholder({
    super.key,
    this.icon = Icons.workspace_premium,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3C4), Color(0xFFF6D58A), Color(0xFFFFE9A8)],
        ),
      ),
      child: Center(child: Icon(icon, size: 44, color: AppColors.goldDeep)),
    );
  }
}

/// frameBuilder for Image.asset: golden placeholder until first frame.
Widget goldenFrameBuilder(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) {
  if (wasSynchronouslyLoaded || frame != null) return child;
  return const GoldenImagePlaceholder();
}

/// Payment method sheet (client points 19/23): golden-bordered method
/// tiles with golden icons. Tapping a method calls
/// AppState.attemptRecharge and shows the honest not-connected
/// dialog — it NEVER adds coins. Returns the chosen method or null.
class PaymentMethodSheet {
  static Future<PaymentMethod?> show(
    BuildContext context, {
    required int coins,
    required int pricePkr,
    List<PaymentMethod> methods = PaymentMethod.values,
  }) async {
    final state = context.read<AppState>();
    final method = await showModalBottomSheet<PaymentMethod>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: AppColors.goldCardBorder(width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldBorder.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Payment Method',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${fmtMoney(coins)} coins  ·  Rs ${fmtMoney(pricePkr)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.goldDark,
              ),
            ),
            const SizedBox(height: 12),
            ...methods.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(ctx, m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.creamBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.goldBorder,
                        width: 1.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        GlossyIcon(
                          icon: _methodIcon(m),
                          size: 38,
                          gradient: AppColors.goldGradient,
                          color: AppColors.goldText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            m.label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 15,
                          color: AppColors.goldDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (method == null) return null;
    // Honest pending state: no merchant account connected, no coins.
    final message = await state.attemptRecharge(
      coins: coins,
      pricePkr: pricePkr,
      method: method,
    );
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.goldBorder, width: 2),
          ),
          title: const Row(
            children: [
              GlossyIcon(
                icon: Icons.hourglass_top,
                size: 34,
                gradient: AppColors.goldGradient,
                color: AppColors.goldText,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Payment Pending',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 13.5, height: 1.35),
          ),
          actions: [
            GoldPillButton(label: 'OK', onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      );
    }
    return method;
  }

  static IconData _methodIcon(PaymentMethod m) => switch (m) {
    PaymentMethod.googlePlay => Icons.play_circle_fill,
    PaymentMethod.jazzCash => Icons.phone_android,
    PaymentMethod.easypaisa => Icons.account_balance_wallet,
    PaymentMethod.raast => Icons.account_balance,
    PaymentMethod.creditCard => Icons.credit_card,
    PaymentMethod.visaDebit => Icons.credit_card,
    PaymentMethod.mastercard => Icons.credit_card,
    PaymentMethod.paypal => Icons.paypal,
  };
}
