import 'package:material_ui/material_ui.dart';
import 'package:flutter_svga/flutter_svga.dart';

/// Real SVGA playback on mobile (Android/iOS) via flutter_svga.
///
/// The animation is muted: Hoby's effect files are visual garnish and
/// some carry an audio track — playing it at full volume for every
/// tab icon or background effect would be a surprise. Visual quality
/// is unchanged; only the audio track is silenced.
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
    // A fixed square box: icon slots get exactly `size`, and
    // Positioned.fill backgrounds are stretched to fill by their tight
    // parent constraints. SVGAEasyPlayer decodes the asset, loops it
    // and disposes its own controller; a decode failure is reported
    // by the player and simply leaves the box empty.
    return SizedBox(
      width: size,
      height: size,
      child: SVGAEasyPlayer(
        assetsName: asset,
        fit: BoxFit.contain,
        loops: true,
        muted: true,
      ),
    );
  }
}
