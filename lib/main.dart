import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'widgets/royal_ui.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';
import 'screens/events_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/me_screen.dart';
import 'screens/voice_room_screen.dart';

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
      builder: (context, child) => ColoredBox(
        color: AppColors.midnightIndigo,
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

/// Splash Screen matched to 01-splash.webp: ornate gold frame, AD crown emblem,
/// embossed "Apni Duniya" title, Connect · Chat · Enjoy ribbon, and Earning App pill.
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
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              children: [
                const Spacer(flex: 2),
                const AdCrownLogo(size: 126),
                const SizedBox(height: 18),
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Color(0xFFFFEE9C), Color(0xFFF5C542)],
                  ).createShader(b),
                  child: const Text(
                    'Apni Duniya',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, 4))],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold, width: 1.6),
                  ),
                  child: const Text(
                    'Connect  •  Chat  •  Enjoy',
                    style: TextStyle(color: AppColors.royalBlue, fontSize: 13.5, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGlassGradient,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.gold, width: 1.3),
                  ),
                  child: const Text(
                    'New Chat and Enjoy Life',
                    style: TextStyle(color: AppColors.goldLight, fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 16),
                const RoyalRibbon(
                  text: 'Earning App',
                  leadingIcon: Icons.favorite,
                  trailingIcon: Icons.favorite,
                ),
                const Spacer(flex: 2),
                // 3 glowing dots matching 01-splash.webp
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _dot(AppColors.pink),
                    const SizedBox(width: 10),
                    _dot(AppColors.goldBright),
                    const SizedBox(width: 10),
                    _dot(AppColors.skyBlue),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(Color c) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: c.withOpacity(0.7), blurRadius: 8, spreadRadius: 1)],
        ),
      );
}

/// Main shell with Royal gold-bordered bottom dock: My Home / Event / Message / Me.
/// Shows a floating royal mini-bar while a room is minimised (background mode).
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pages = [
      const HomeScreen(),
      const EventsScreen(),
      const MessagesScreen(),
      const MeScreen(),
    ];
    return Scaffold(
      backgroundColor: AppColors.deepPurple,
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.activeRoom != null && state.roomMinimised)
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.cardMagentaGradient,
                border: Border(top: BorderSide(color: AppColors.gold, width: 1.5)),
              ),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.mic, color: AppColors.goldBright),
                title: Text(state.activeRoom!.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                subtitle: const Text('Room is live in background', style: TextStyle(color: AppColors.goldLight, fontSize: 11)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    icon: const Icon(Icons.open_in_full, color: AppColors.goldLight),
                    onPressed: () {
                      state.roomMinimised = false;
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceRoomScreen()));
                    },
                  ),
                  IconButton(icon: const Icon(Icons.call_end, color: AppColors.danger), onPressed: () => state.leaveRoom()),
                ]),
              ),
            ),
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.navBarGradient,
              border: Border(top: BorderSide(color: AppColors.gold, width: 1.8)),
              boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, -3))],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    _navItem(0, Icons.home_rounded, 'My Home'),
                    _navItem(1, Icons.card_giftcard_rounded, 'Event'),
                    _navItem(2, Icons.chat_bubble_rounded, 'Message', badge: state.unreadMessages),
                    _navItem(3, Icons.person_rounded, 'Me'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, {int badge = 0}) {
    final active = _tab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: active
              ? BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.goldLight, width: 1.2),
                  boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 10)],
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: AppColors.pink,
                label: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                child: Icon(icon, size: 22, color: active ? AppColors.textOnGold : AppColors.goldLight),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                  color: active ? AppColors.textOnGold : Colors.white.withOpacity(0.88),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
