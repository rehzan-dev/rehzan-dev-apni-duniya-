import 'package:apni_duniya/main.dart';
import 'package:apni_duniya/screens/auth_screens.dart';
import 'package:apni_duniya/screens/welcome_screen.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> launch(
  WidgetTester tester,
  Size size, {
  bool saved = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
    saved
        ? {'user_name': 'Aisha', 'user_id': '12345', 'wallet_coins': 771}
        : {},
  );
  final state = AppState();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: state,
      child: const RepaintBoundary(child: ApniDuniyaApp()),
    ),
  );
  expect(find.byType(SignInScreen, skipOffstage: false), findsNothing);
  expect(find.byType(MainShell, skipOffstage: false), findsNothing);
  final poster = find.image(const AssetImage(WelcomeGate.poster));
  expect(poster, findsOneWidget);
  expect(tester.widget<Image>(poster).fit, BoxFit.contain);
  final context = tester.element(poster);
  await tester.runAsync(
    () => precacheImage(const AssetImage(WelcomeGate.poster), context),
  );
  await tester.pump();
  final raw = tester.widget<RawImage>(find.byType(RawImage));
  expect(raw.image?.width, 800);
  expect(raw.image?.height, 1600);
  return state;
}

Future<void> advance(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 2999));
  expect(find.byType(SignInScreen, skipOffstage: false), findsNothing);
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(milliseconds: 320));
  expect(find.byType(SignInScreen), findsOneWidget);
  expect(find.byType(MainShell), findsNothing);
  expect(find.image(const AssetImage(WelcomeGate.poster)), findsNothing);
  expect(tester.takeException(), isNull);
}

void main() {
  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(1024, 1366),
  ]) {
    testWidgets('Poster precedes sign-in on $size', (tester) async {
      await launch(tester, size);
      await advance(tester);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Mobile Number'), findsOneWidget);
      expect(
        Navigator.canPop(tester.element(find.byType(SignInScreen))),
        isFalse,
      );
    });
  }

  testWidgets('Background time cannot consume the welcome screen', (
    tester,
  ) async {
    await launch(tester, const Size(360, 740));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(SignInScreen), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await advance(tester);
  });

  testWidgets('Returning account requires a tap and keeps wallet', (
    tester,
  ) async {
    final state = await launch(tester, const Size(390, 844), saved: true);
    await advance(tester);
    await tester.tap(find.text('Continue as Aisha'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    expect(find.byType(MainShell), findsOneWidget);
    expect(state.currentUser?.id, '12345');
    expect(state.coins, 771);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  test('Branded text and button colour contrast', () {
    void check(Color ink, Color surface) {
      final a = ink.computeLuminance() + 0.05;
      final b = surface.computeLuminance() + 0.05;
      expect(
        a > b ? a / b : b / a,
        greaterThanOrEqualTo(4.5),
        reason: '$ink on $surface',
      );
    }

    for (final ink in [
      AppColors.textDark,
      AppColors.textMuted,
      AppColors.primary,
      AppColors.goldDark,
      AppColors.success,
      AppColors.danger,
    ]) {
      for (final bg in [
        Colors.white,
        AppColors.creamBg,
        AppColors.bgSoft,
        ...AppColors.headerGradient.colors,
      ]) {
        check(ink, bg);
      }
    }
    for (final gradient in [
      AppColors.blueGradient,
      AppColors.pinkGradient,
      AppColors.violetGradient,
      AppColors.primaryGradient,
      AppColors.chestGreenGradient,
      AppColors.chestPurpleGradient,
      AppColors.chestRedGoldGradient,
    ]) {
      for (final bg in gradient.colors) {
        check(Colors.white, bg);
      }
    }
    for (final bg in [
      ...AppColors.goldGradient.colors,
      ...AppColors.goldPillGradient.colors,
    ]) {
      check(AppColors.goldText, bg);
    }
  });
}
