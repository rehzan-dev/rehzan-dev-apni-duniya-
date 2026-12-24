import 'dart:ui' as ui;

import 'package:apni_duniya/main.dart';
import 'package:apni_duniya/screens/auth_screens.dart';
import 'package:apni_duniya/screens/music_screen.dart';
import 'package:apni_duniya/theme/app_theme.dart';
import 'package:apni_duniya/widgets/brand_interaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' as fixture;

void main() {
  testWidgets('Mobile sign-in opens the number form and supports back', (
    tester,
  ) async {
    await fixture.launch(tester, const Size(360, 740));
    await fixture.advance(tester);
    await tester.tap(find.text('Continue with Mobile Number'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileSignInScreen), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);
    await tester.tap(find.text('Send Code'));
    await tester.pump();
    expect(find.text('Please enter a valid mobile number'), findsOneWidget);
    Navigator.pop(tester.element(find.byType(MobileSignInScreen)));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('Test login: any number + any 6-digit code enters the app '
      'with zero balance', (tester) async {
    final state = await fixture.launch(tester, const Size(390, 844));
    await fixture.advance(tester);
    await tester.tap(find.text('Continue with Mobile Number'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Test login'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '3283604962');
    await tester.tap(find.text('Send Code'));
    await tester.pumpAndSettle();
    expect(find.byType(OtpScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verify & Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Rehan');
    await tester.ensureVisible(find.text('Start Exploring'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Exploring'));
    // MainShell has looping animations; pump fixed frames instead of settling.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MainShell), findsOneWidget);
    // Safeguards: test login grants nothing.
    expect(state.coins, 0);
    expect(state.diamonds, 0);
    expect(state.rubies, 0);
  });

  testWidgets('Hover, tap and reduced motion retain the same hit target', (
    tester,
  ) async {
    var taps = 0;
    Widget app(bool reduce) => MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Center(
            child: BrandInteraction(
              onTap: () => taps++,
              child: const SizedBox(width: 140, height: 50),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(false));
    final item = find.byType(BrandInteraction);
    final bounds = tester.getRect(item);
    final pointer = await tester.createGesture(
      kind: ui.PointerDeviceKind.mouse,
    );
    await pointer.addPointer(location: Offset.zero);
    await pointer.moveTo(bounds.center);
    await tester.pumpAndSettle();
    AnimatedSlide slide() => tester.widget<AnimatedSlide>(
      find.descendant(of: item, matching: find.byType(AnimatedSlide)),
    );
    expect(slide().offset.dy, lessThan(0));
    await tester.pumpWidget(app(true));
    await tester.pumpAndSettle();
    expect(slide().offset, Offset.zero);
    expect(slide().duration, Duration.zero);
    expect(tester.getRect(item), bounds);
    await tester.tap(item);
    expect(taps, 1);
    await pointer.removePointer();
    await tester.pumpAndSettle();
  });

  testWidgets('Music library opens on a narrow phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const MusicScreen()),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(MusicScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
