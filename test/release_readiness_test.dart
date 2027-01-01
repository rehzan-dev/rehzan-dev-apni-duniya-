import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:apni_duniya/theme/app_theme.dart';

import 'package:apni_duniya/data/seed.dart';
import 'package:apni_duniya/main.dart';
import 'package:apni_duniya/models/models.dart';
import 'package:apni_duniya/screens/auth_screens.dart';
import 'package:apni_duniya/screens/room_contribution_sheet.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ContributionFixture implements RoomContributionSource {
  final requests = <(String, ContributionPeriod)>[];
  final responses = <Completer<List<ContributionEntry>>>[];

  @override
  Future<List<ContributionEntry>> load(
    String roomId,
    ContributionPeriod period,
  ) {
    requests.add((roomId, period));
    final c = Completer<List<ContributionEntry>>();
    responses.add(c);
    return c.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'Non-review mode ignores fixture profiles and local wallet credentials',
    () async {
      SharedPreferences.setMockInitialValues({
        'user_id': 'legacy',
        'user_name': 'Old device-only account',
        'wallet_coins': 123456,
      });
      final state = AppState(enableLocalReview: false);
      await state.restoreSession();
      expect(state.localReviewEnabled, isFalse);
      expect(state.isSignedIn, isFalse);
      expect(state.users, isEmpty);
      expect(state.allRooms, isEmpty);
      expect(state.events, isEmpty);
      expect(state.coins, 0);
      await expectLater(
        state.signIn(name: 'Not authenticated'),
        throwsStateError,
      );
      expect(await state.signInWithGoogle(), AppState.authenticationPending);
      expect(state.currentUser, isNull);
      expect(
        (await SharedPreferences.getInstance()).getString('user_id'),
        'legacy',
        reason:
            'Do not erase existing data before authoritative reconciliation',
      );
      state.dispose();
    },
  );

  testWidgets(
    'Non-review mode cannot enter home via sign-in or direct review routes',
    (t) async {
      final state = AppState(enableLocalReview: false);
      const capture = bool.fromEnvironment('CAPTURE');
      final screenshotKey = GlobalKey();
      if (capture) {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(390, 844);
        addTearDown(t.view.reset);
        for (final pair in [
          ('Barlow', 'BarlowMedium'),
          ('Roboto', 'BarlowMedium'),
        ]) {
          await (FontLoader(
            pair.$1,
          )..addFont(rootBundle.load('assets/fonts/${pair.$2}.ttf'))).load();
        }
        await (FontLoader(
          'MaterialIcons',
        )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      }
      Future<void> mount(Widget screen) async {
        await t.pumpWidget(
          ChangeNotifierProvider.value(
            value: state,
            child: RepaintBoundary(
              key: screenshotKey,
              child: MaterialApp(
                theme: AppTheme.light(),
                debugShowCheckedModeBanner: false,
                home: screen,
              ),
            ),
          ),
        );
        await t.pump(const Duration(milliseconds: 350));
      }

      await mount(const SignInScreen());
      expect(find.text(AppState.authenticationPending), findsOneWidget);
      expect(find.text('Browse events'), findsNothing);
      if (capture) {
        await t.runAsync(
          () => precacheImage(
            const AssetImage('assets/generated/apni_duniya_logo.webp'),
            screenshotKey.currentContext!,
          ),
        );
        await t.pump(const Duration(milliseconds: 300));
        await t.runAsync(() async {
          final render =
              screenshotKey.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final img = await render.toImage(pixelRatio: 2);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          await Directory('build/readiness').create(recursive: true);
          await File('build/readiness/Release_SignIn_Pending.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          img.dispose();
        });
      }
      await t.tap(find.text('Continue with Mobile Number'));
      await t.pump();
      expect(find.byType(MobileSignInScreen), findsNothing);
      await mount(MobileSignInScreen(key: UniqueKey()));
      expect(find.byType(TextField), findsNothing);
      await mount(
        OtpScreen(country: Seed.countries.first, number: '3012345678'),
      );
      expect(find.text('Verify & Continue'), findsNothing);
      await mount(ProfileSetupScreen(country: Seed.countries.first));
      expect(find.text('Start Exploring'), findsNothing);
      await mount(const MainShell());
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(state.currentUser, isNull);
      await t.pumpWidget(const SizedBox.shrink());
      state.dispose();
    },
  );

  test(
    'Device account room theme survives restart, invalid index rejected',
    () async {
      final state = AppState();
      await state.signIn(name: 'Theme QA');
      await state.createRoom(name: 'Studio');
      final id = state.activeRoom!.id;
      expect(await state.setRoomTheme(id, 12), isTrue);
      expect(await state.setRoomTheme(id, 9999), isFalse);
      expect(await state.setRoomTheme('other-room', 3), isFalse);
      expect(state.roomBgIndex[id], 12);
      await state.leaveRoom();
      final restored = AppState();
      await restored.restoreSession();
      await restored.enterRoom(restored.myRoom!);
      expect(restored.roomBgIndex[id], 12);
      await restored.leaveRoom();
      state.dispose();
      restored.dispose();
    },
  );

  testWidgets(
    'Contribution scope, stale requests, tie order and invalid response',
    (t) async {
      final source = _ContributionFixture();
      final room = Room(
        id: 'QA-room',
        name: 'QA',
        owner: AppUser(id: 'owner', name: 'Owner'),
        category: 'Chat',
      );
      ContributionEntry row(String id, String name, int coins) =>
          ContributionEntry(AppUser(id: id, name: name), coins);
      await t.pumpWidget(
        Provider<RoomContributionSource>.value(
          value: source,
          child: MaterialApp(
            home: Scaffold(body: RoomContributionScreen(room: room)),
          ),
        ),
      );
      expect(source.requests, [('QA-room', ContributionPeriod.daily)]);
      await t.tap(find.text('Weekly'));
      await t.pump();
      expect(source.requests.last, ('QA-room', ContributionPeriod.weekly));
      source.responses[0].complete([row('old', 'Stale result', 1000)]);
      source.responses[1].complete([
        row('a', 'First tied', 10),
        row('b', 'Second tied', 10),
        row('c', 'Leader', 50),
      ]);
      await t.pumpAndSettle();
      expect(find.text('Stale result'), findsNothing);
      expect(
        t.getTopLeft(find.text('Leader')).dy,
        lessThan(t.getTopLeft(find.text('First tied')).dy),
      );
      expect(
        t.getTopLeft(find.text('First tied')).dy,
        lessThan(t.getTopLeft(find.text('Second tied')).dy),
      );
      await t.tap(find.text('Monthly'));
      await t.pump();
      source.responses.last.complete([
        row('a', 'Duplicate', 100),
        row('a', 'Duplicate', 999),
      ]);
      await t.pumpAndSettle();
      expect(find.text('Duplicate'), findsNothing);
      expect(find.text('Unable to load rankings. Retry'), findsOneWidget);
    },
  );
}
