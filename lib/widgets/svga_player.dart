/// Platform-selective SVGA player (v1.6.1).
///
/// On mobile (Android/iOS/desktop — anything with dart:io) the real
/// flutter_svga player is used, so the .svga file actually plays.
/// On web flutter_svga cannot compile (it imports dart:io and has no
/// web implementation), so the glossy-icon fallback is used instead —
/// the web build never imports flutter_svga or dart:io through this
/// file, which is what keeps `flutter build web` working.
///
/// Both implementations expose the same [SvgaPlayerView] widget with
/// the same constructor, so callers never branch on platform.
library;
export 'svga_player_stub.dart'
    if (dart.library.io) 'svga_player_io.dart';
