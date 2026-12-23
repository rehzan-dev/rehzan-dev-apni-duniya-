import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apni_duniya/theme/app_theme.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/data/demo_data.dart';
import 'package:apni_duniya/screens/event_detail_screen.dart';
import 'package:apni_duniya/screens/events_screen.dart';
import 'package:apni_duniya/screens/voice_room_screen.dart';
import 'package:apni_duniya/screens/vip_screen.dart';
import 'package:apni_duniya/screens/mall_screen.dart';
import 'package:apni_duniya/screens/wallet_screen.dart';
import 'package:apni_duniya/screens/auth_screens.dart';
import 'package:apni_duniya/screens/rooms_tab_screen.dart';
import 'package:apni_duniya/screens/my_pocket_screen.dart';
import 'package:apni_duniya/main.dart';

void main() {
  testWidgets('Visual review of app routes and transitions', (t) async {
    final key = GlobalKey();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    for (final pair in [
      ('Barlow', 'BarlowMedium'),
      ('Roboto', 'BarlowMedium'),
      ('RobotoNumbers', 'RobotoMediumNumbers'),
    ]) {
      final loader = FontLoader(pair.$1)
        ..addFont(rootBundle.load('assets/fonts/${pair.$2}.ttf'));
      await loader.load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    Future<void> mount(Widget screen) async {
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: RepaintBoundary(
            key: key,
            child: screen is ApniDuniyaApp
                ? screen
                : MaterialApp(
                    debugShowCheckedModeBanner: false,
                    key: UniqueKey(),
                    theme: AppTheme.light(),
                    home: screen,
                  ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 350));
    }

    Future<void> capture(String id) async {
      final c = key.currentContext!;
      final imgs = t
          .widgetList<Image>(find.byType(Image))
          .map((e) => e.image)
          .whereType<AssetImage>()
          .toSet();
      await t.runAsync(() async {
        await Future.wait(imgs.map((e) => precacheImage(e, c)));
      });
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: id);
      if (!const bool.fromEnvironment('CAPTURE')) return;
      await t.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('build/review').create(recursive: true);
        await File('build/review/$id.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.first);
      await t.pump();
      await t.tap(f.first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 450));
    }

    await mount(const ApniDuniyaApp());
    await capture('Welcome');
    await mount(const SignInScreen());
    await capture('SignIn');
    await state.signIn(name: 'QA');
    await mount(const Scaffold(body: RoomsTabScreen()));
    await capture('Home');
    await mount(const EventsScreen());
    await capture('Events');
    for (final e in eventCatalog) {
      await mount(EventDetailScreen(event: e));
      await capture(e.key);
      if (e.key == 'global_star') {
        await tap(find.text('National Star'));
        await capture('National');
      }
      for (final tab in e.tabs.skip(1)) {
        await tap(find.text(tab));
        await capture('${e.key}_${tab.replaceAll(' ', '')}');
      }
      if (e.key == 'weekly_cp') {
        await tap(find.text('Entry'));
        expect(find.text('PREVIEW'), findsOneWidget);
        await capture('Entry');
        await t.pump(const Duration(milliseconds: 930));
        await capture('Entry2');
      }
    }
    await state.createRoom(name: 'Studio', category: 'Music');
    await mount(const VoiceRoomScreen());
    await t.pump(const Duration(seconds: 3));
    await capture('Room');
    await tap(find.byTooltip('Send gift'));
    await capture('Gifts');
    for (final name in [
      'Activity',
      'Lucky',
      'Relationship',
      'BlindBox',
      'Custom',
      'Country',
      'CP',
    ]) {
      await tap(find.text(name));
      await capture('Gifts_$name');
    }
    await mount(const MyPocketScreen());
    await capture('Pocket');
    await mount(const WalletScreen());
    await capture('Wallet');
    await mount(const MallScreen());
    await capture('Mall');
    await mount(const VipScreen());
    await capture('VIP');
    await tap(find.text('Mic Sound Wave'));
    expect(find.text('PREVIEW'), findsOneWidget);
    await capture('Wave');
    await t.pump(const Duration(milliseconds: 580));
    await capture('Wave2');
    await tap(find.byTooltip('Close'));
    for (int tier = 2; tier <= 7; tier++) {
      await mount(const VipScreen());
      await tap(find.text('VIP $tier'));
      await capture('VIP$tier');
      await tap(find.text('Frame'));
      expect(find.text('PREVIEW'), findsOneWidget);
      await capture('Frame$tier');
      await tap(find.byTooltip('Close'));
    }
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 5));
  });
}
