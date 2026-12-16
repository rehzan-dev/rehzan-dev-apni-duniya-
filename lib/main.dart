import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'data/animation_catalog.dart';
import 'widgets/common.dart';
import 'widgets/anim_widgets.dart';
import 'screens/auth_screens.dart';
import 'screens/rooms_tab_screen.dart';
import 'screens/moment_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/me_screen.dart';
import 'screens/voice_room_screen.dart';
import 'widgets/popups.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const ApniDuniyaApp(),
    ),
  );
}

class ApniDuniyaApp extends StatelessWidget {
  const ApniDuniyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apni Duniya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Web fix (v1.6.0): mouse/trackpad drag must scroll — Flutter web
      // only enables touch-drag scrolling by default, so the mic-control
      // row and long pages could not be dragged with a mouse in a browser.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          ui.PointerDeviceKind.touch,
          ui.PointerDeviceKind.mouse,
          ui.PointerDeviceKind.trackpad,
          ui.PointerDeviceKind.stylus,
        },
      ),
      // Phone-width column on wide screens (web/tablet): the app is
      // designed for phones; without this the layouts stretch and look
      // empty on desktop-width viewports. No effect on phones.
      builder: (context, child) => ColoredBox(
        color: AppColors.pearl,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child ?? const SizedBox(),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final state = context.read<AppState>();
    await state.restoreSession();
    // v1.8.0 QA fix — start decoding the login artwork during the splash
    // (fire-and-forget, so the splash is not delayed) so the AD logo and
    // girls strip are already painted when the sign-in screen appears
    // instead of arriving blank over a slow link.
    if (mounted) {
      // v1.9.0 — combined client logo on sign-in.
      unawaited(precacheImage(const AssetImage('assets/generated/apni_duniya_logo.webp'), context));
    }
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => state.isSignedIn ? const MainShell() : const SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 110, height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.goldGradient,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.workspace_premium, size: 62, color: AppColors.deepPurple),
              ),
              const SizedBox(height: 22),
              const Text('APNI DUNIYA', style: TextStyle(color: AppColors.textDark, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const SizedBox(height: 6),
              const Text('Connect · Chat · Enjoy', style: TextStyle(color: AppColors.goldDark, fontSize: 14, letterSpacing: 2)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(16)),
                child: const Text('EARNING APP', style: TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2)),
              ),
              const SizedBox(height: 34),
              // Launch animation (Hoby loading_new Lottie) + web-loading
              // effect (Hoby SVGA, staged).
              const LottieAnim(asset: AnimCatalog.lottieLoadingNew, size: 90),
              const SvgaAnim(asset: AnimCatalog.svgaWebLoading, size: 40, fallbackIcon: null),
            ],
          ),
        ),
      ),
    );
  }
}

/// Main shell with bottom navigation (v1.7.0):
/// Room / Event / Message / Me. Moment lives inside the Event tab.
/// Shows a floating mini-bar while a room is minimised (background mode).
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  bool _popupsShown = false;

  @override
  void initState() {
    super.initState();
    // v1.7.0: once per launch after sign-in, show the Daily Rewards
    // popup (if not claimed today), then the event popup.
    WidgetsBinding.instance.addPostFrameCallback((_) => _showLaunchPopups());
  }

  Future<void> _showLaunchPopups() async {
    if (_popupsShown || !mounted) return;
    _popupsShown = true;
    final state = context.read<AppState>();
    if (!state.signedInToday) {
      await showDialog(context: context, barrierDismissible: true, builder: (_) => const DailyRewardsPopup());
      if (!mounted) return;
    }
    // v1.8.0 — "Learn More" opens the Room tab's Events top tab.
    await showDialog(context: context, barrierDismissible: true, builder: (_) => EventPopup(onLearnMore: () {
          context.read<AppState>().requestRoomTab(2);
          setState(() => _tab = 0);
        }));
  }

  /// v2.0.0 — one golden bottom-nav item: big 3D icon + bold label;
  /// selected gets a soft golden glow pill behind the icon (reference
  /// Moment/Message selected look). Icon never changes shape.
  Widget _navItem(int index, String asset, IconData fallback, String label, {int badge = 0}) {
    final selected = _tab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _tab = index),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            decoration: BoxDecoration(
              color: selected ? AppColors.goldBorderLight.withValues(alpha: 0.45) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              child: AssetIcon(asset: asset, size: 40, fallback: fallback),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
            color: Colors.black,
          )),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pages = [
      const RoomsTabScreen(),
      const MomentScreen(),
      const MessagesScreen(),
      const MeScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.activeRoom != null && state.roomMinimised)
            Material(
              color: Colors.white,
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.mic, color: AppColors.goldDark),
                title: Text(state.activeRoom!.name, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                subtitle: const Text('Room is live in background', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.open_in_full, color: AppColors.deepPurple), onPressed: () {
                    state.roomMinimised = false;
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
                  }),
                  IconButton(icon: const Icon(Icons.call_end, color: Colors.redAccent), onPressed: () => state.leaveRoom()),
                ]),
              ),
            ),
          // v2.0.0 (client) — ALL bottom icons big golden 3D like the
          // Room icon / LEFT references: house, camera, envelope with
          // red badge, person. Same style and size on every tab.
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.goldBorderLight, width: 1.4)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                child: Row(children: [
                  _navItem(0, 'assets/generated/nav_room.webp', Icons.home_filled, 'Room'),
                  _navItem(1, 'assets/generated/nav_moment.webp', Icons.photo_camera, 'Moment'),
                  _navItem(2, 'assets/generated/nav_message.webp', Icons.mail, 'Message',
                      badge: state.unreadMessages),
                  _navItem(3, 'assets/generated/nav_me.webp', Icons.person, 'Me'),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
