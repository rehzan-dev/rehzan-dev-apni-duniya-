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
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            backgroundColor: Colors.white,
            indicatorColor: AppColors.lightPink.withValues(alpha: 0.8),
            destinations: [
              // Hoby animated tab icons (SVGA, staged until the Flutter
              // upgrade — SvgaAnim shows a glossy icon until then).
              // v1.9.0 (client): Room icon must NOT change into a door
              // when another tab is tapped — same golden house icon in
              // both states, only the indicator changes.
              const NavigationDestination(
                icon: AssetIcon(asset: 'assets/generated/icon_family.webp', size: 28, fallback: Icons.home_filled),
                selectedIcon: AssetIcon(asset: 'assets/generated/icon_family.webp', size: 32, fallback: Icons.home_filled),
                label: 'Room',
              ),
              const NavigationDestination(
                icon: Icon(Icons.photo_camera_outlined),
                selectedIcon: Icon(Icons.photo_camera, color: AppColors.goldDark, size: 26),
                label: 'Moment',
              ),
              NavigationDestination(
                icon: Badge(isLabelVisible: state.unreadMessages > 0, label: Text('${state.unreadMessages}'), child: const Icon(Icons.chat_bubble_outline)),
                selectedIcon: const SvgaAnim(asset: AnimCatalog.svgaTabMessage, size: 26, fallbackIcon: Icons.chat_bubble, fallbackColor: AppColors.pink),
                label: 'Message',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: SvgaAnim(asset: AnimCatalog.svgaTabMe, size: 26, fallbackIcon: Icons.person, fallbackColor: AppColors.pink),
                label: 'Me',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
