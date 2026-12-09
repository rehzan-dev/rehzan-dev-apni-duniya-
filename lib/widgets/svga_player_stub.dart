import 'package:material_ui/material_ui.dart';

import 'common.dart';

/// Web fallback for SVGA: flutter_svga has no web implementation (it
/// imports dart:io), so on web the .svga file cannot play and the
/// glossy fallback icon is shown instead — exactly what v1.6.0 did.
/// The real player lives in svga_player_io.dart and is only compiled
/// on platforms with dart:io.
class SvgaPlayerView extends StatelessWidget {
  final String asset;
  final double size;
  final IconData? fallbackIcon;
  final Color fallbackColor;
  const SvgaPlayerView({
    super.key,
    required this.asset,
    required this.size,
    this.fallbackIcon,
    required this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    if (fallbackIcon == null) return const SizedBox.shrink();
    return GlossyIcon(
      icon: fallbackIcon!,
      color: fallbackColor,
      size: size,
    );
  }
}
