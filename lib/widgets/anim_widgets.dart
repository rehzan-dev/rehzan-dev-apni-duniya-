import 'package:flutter/material.dart';
import 'package:pag/pag.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// SVGA playback is NOT available in this build (v1.6.0) — there is no
/// SVGA player package that works on this toolchain (Flutter 3.24.5 /
/// Dart 3.5.4): svgaplayer_flutter is archived and conflicts with lottie
/// (it pins http 0.13 while lottie needs http 1.x, and its SDK
/// constraint is pre-null-safety), and every flutter_svga release needs
/// Dart >=3.6.1. All 60 SVGA files are copied into
/// assets/animations/svga/ and wired through this widget, so a Flutter
/// upgrade only changes this one widget to play them for real. Until
/// then it renders a glossy fallback icon (or nothing for backgrounds).
class SvgaAnim extends StatelessWidget {
  final String asset;
  final double size;
  final IconData? fallbackIcon;
  final Color fallbackColor;
  const SvgaAnim({super.key, required this.asset, this.size = 60, this.fallbackIcon = Icons.auto_awesome, this.fallbackColor = AppColors.goldDark});

  @override
  Widget build(BuildContext context) {
    // TODO(flutter-upgrade): replace with flutter_svga SVGAImage once
    // the toolchain is Dart >=3.6.1. Asset path is already wired.
    if (fallbackIcon == null) return const SizedBox.shrink();
    return GlossyIcon(icon: fallbackIcon!, color: fallbackColor, size: size);
  }
}

/// PAG (Tencent libpag) — plays natively on Android/iOS. On web the
/// plugin has no implementation, so the Lottie fallback plays instead
/// (defaultBuilder). Every PAG file is wired through here.
class PagAnim extends StatelessWidget {
  final String asset;
  final double size;
  final bool loop;
  final String fallbackLottie;
  const PagAnim({
    super.key,
    required this.asset,
    this.size = 120,
    this.loop = false,
    this.fallbackLottie = 'assets/animations/lottie/luckyGift_cannon_fire.json',
  });

  @override
  Widget build(BuildContext context) {
    return PAGView.asset(
      asset,
      width: size,
      height: size,
      autoPlay: true,
      repeatCount: loop ? PAGView.REPEAT_COUNT_LOOP : PAGView.REPEAT_COUNT_DEFAULT,
      defaultBuilder: (_) => LottieAnim(asset: fallbackLottie, size: size),
    );
  }
}

/// Hoby's effect MP4s are side-by-side color+alpha videos: the left
/// half is the picture, the right half is the alpha mask. This widget
/// plays the asset (muted) and crops to the left (color) half only.
class AlphaVideo extends StatefulWidget {
  final String asset;
  final bool loop;
  final bool autoPlay;
  const AlphaVideo({super.key, required this.asset, this.loop = false, this.autoPlay = true});

  @override
  State<AlphaVideo> createState() => _AlphaVideoState();
}

class _AlphaVideoState extends State<AlphaVideo> {
  late final VideoPlayerController _ctrl;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.asset(widget.asset)
      ..setLooping(widget.loop)
      ..setVolume(0)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _ready = true);
        if (widget.autoPlay) _ctrl.play();
      }).catchError((_) {
        if (mounted) setState(() => _failed = true);
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const GlossyIcon(icon: Icons.play_circle_filled, color: AppColors.goldDark, size: 48);
    }
    if (!_ready) {
      return const LottieAnim(asset: 'assets/animations/lottie/loading.json', size: 64);
    }
    final full = _ctrl.value.size;
    if (full.width == 0 || full.height == 0) {
      return const LottieAnim(asset: 'assets/animations/lottie/loading.json', size: 64);
    }
    // Outer box has the color-half aspect; the full-frame video is
    // twice as wide, left-aligned, right half clipped away.
    return AspectRatio(
      aspectRatio: (full.width / 2) / full.height,
      child: ClipRect(
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 0.5,
          child: AspectRatio(aspectRatio: full.width / full.height, child: VideoPlayer(_ctrl)),
        ),
      ),
    );
  }
}
