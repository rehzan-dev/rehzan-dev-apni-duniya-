import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'screens/welcome_screen.dart';
import 'widgets/common.dart';
import 'widgets/brand_interaction.dart';
import 'screens/auth_screens.dart';
import 'screens/rooms_tab_screen.dart';
import 'screens/moment_screen.dart';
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

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class ApniDuniyaApp extends StatelessWidget {
  const ApniDuniyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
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
      // WelcomeGate mounts the sign-in navigator only after the full poster.
      builder: (context, child) => WelcomeGate(
        navigator: Stack(children: [child!, const MinimisedRoomPill()]),
      ),
      home: const SignInScreen(),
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

  /// v2.0.0 — one golden bottom-nav item: big 3D icon + bold label;
  /// selected gets a soft golden glow pill behind the icon (reference
  /// Moment/Message selected look). Icon never changes shape.
  Widget _navItem(
    int index,
    String asset,
    IconData fallback,
    String label, {
    int badge = 0,
  }) {
    final selected = _tab == index;
    return Expanded(
      child: BrandInteraction(
        selected: selected,
        radius: 16,
        onTap: () => setState(() => _tab = index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: AppMotion.duration(context),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? AppColors.lightPink : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: AssetIcon(asset: asset, size: 40, fallback: fallback),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.localReviewEnabled) return const SignInScreen();
    final pages = [
      const RoomsTabScreen(),
      const MomentScreen(),
      const MessagesScreen(),
      const MeScreen(),
    ];
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          for (var i = 0; i < pages.length; i++)
            TickerMode(
              enabled: i == _tab,
              child: AnimatedOpacity(
                opacity: i == _tab ? 1 : 0.72,
                duration: AppMotion.duration(context),
                curve: Curves.easeOut,
                child: pages[i],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // v2.0.0 (client) — ALL bottom icons big golden 3D like the
          // Room icon / LEFT references: house, camera, envelope with
          // red badge, person. Same style and size on every tab.
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.goldBorderLight, width: 1.4),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                child: Row(
                  children: [
                    _navItem(
                      0,
                      'assets/generated/nav_room.webp',
                      Icons.home_filled,
                      'Room',
                    ),
                    _navItem(
                      1,
                      'assets/generated/nav_moment.webp',
                      Icons.photo_camera,
                      'Moment',
                    ),
                    _navItem(
                      2,
                      'assets/generated/nav_message.webp',
                      Icons.mail,
                      'Message',
                      badge: state.unreadMessages,
                    ),
                    _navItem(
                      3,
                      'assets/generated/nav_me.webp',
                      Icons.person,
                      'Me',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating minimised-room pill (client 2026-12-30, Hoby picture):
/// after Keep, the room stays live and this pill (room avatar +
/// power) floats over other screens. Tap pill returns to the room;
/// tap power actually leaves.
class MinimisedRoomPill extends StatelessWidget {
  const MinimisedRoomPill({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null || !state.roomMinimised) {
      return const SizedBox.shrink();
    }
    return Positioned(
      right: 14,
      bottom: 96,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff3a2a12), Color(0xff14100a)],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.goldBorder, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  state.roomMinimised = false;
                  appNavigatorKey.currentState?.push(
                    MaterialPageRoute(builder: (_) => const VoiceRoomScreen()),
                  );
                },
                child: room.photoBytes != null
                    ? CircleAvatar(
                        radius: 22,
                        backgroundImage: MemoryImage(room.photoBytes!),
                      )
                    : UserAvatar(user: room.owner, size: 44),
              ),
              const SizedBox(width: 4),
              Tooltip(
                message: 'Leave room',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => state.leaveRoom(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      gradient: AppColors.goldPillGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.power_settings_new,
                      size: 21,
                      color: Color(0xFFB71C1C),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
