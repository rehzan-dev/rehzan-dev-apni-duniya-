import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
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
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 18, offset: const Offset(0, 8))],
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
                child: const Text('EARNING APP', style: TextStyle(color: AppColors.deepPurple, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2)),
              ),
              const SizedBox(height: 34),
              const CircularProgressIndicator(color: AppColors.goldDark),
            ],
          ),
        ),
      ),
    );
  }
}

/// Main shell with bottom navigation: My Home / Event / Message / Me.
/// Shows a floating mini-bar while a room is minimised (background mode).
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
            indicatorColor: AppColors.lightPink.withOpacity(0.8),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.purple), label: 'My Home'),
              const NavigationDestination(icon: Icon(Icons.celebration_outlined), selectedIcon: Icon(Icons.celebration, color: AppColors.purple), label: 'Event'),
              NavigationDestination(
                icon: Badge(isLabelVisible: state.unreadMessages > 0, label: Text('${state.unreadMessages}'), child: const Icon(Icons.chat_bubble_outline)),
                selectedIcon: const Icon(Icons.chat_bubble, color: AppColors.purple),
                label: 'Message',
              ),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.purple), label: 'Me'),
            ],
          ),
        ],
      ),
    );
  }
}
