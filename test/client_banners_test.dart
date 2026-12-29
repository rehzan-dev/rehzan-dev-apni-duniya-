import 'package:apni_duniya/data/hoby_data.dart';
import 'package:apni_duniya/widgets/weekly_rooms.dart';

import 'dart:convert';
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
import 'package:apni_duniya/screens/event_detail_screen.dart';
import 'package:apni_duniya/screens/rooms_tab_screen.dart';
import 'package:apni_duniya/main.dart';

class _Scores implements WeeklyRoomSource {
  int calls = 0;
  @override
  Future<RoomWeek> fetch() async {
    calls++;
    return parse([
      ('A', calls == 1 ? 16500000 : 73000000),
      ('B', 62500000),
      ('C', 5100000),
      ('D', 200),
    ]);
  }
}

RoomWeek parse(List<(String, int)> values, {bool expired = false}) {
  final now = DateTime.now().toUtc();
  final start = now.subtract(Duration(days: expired ? 8 : 1));
  return RoomWeek.decode(
    jsonEncode({
      'weekStart': start.toIso8601String(),
      'weekEnd': start.add(const Duration(days: 7)).toIso8601String(),
      'rooms': [
        for (final e in values)
          {'roomId': e.$1, 'name': 'Room ${e.$1}', 'sendingCoins': e.$2},
      ],
    }),
    now,
  );
}

void main() {
  test('Weekly standings reject expired, duplicate or invalid rankings and skip zero totals', () {
    expect(() => parse([('a', 1)], expired: true), throwsFormatException);
    expect(() => parse([('a', 1), ('a', 2)]), throwsFormatException);
    expect(() => parse([('a', -1)]), throwsFormatException);
    expect(parse([('a', 0)]).leaders, isEmpty);
    expect(
      parse([('b', 3), ('a', 3), ('c', 5), ('d', 1)]).leaders.map((e) => e.id),
      ['c', 'b', 'a'],
    );
  });

  testWidgets('Popular slider, all event links and weekly room updates', (
    t,
  ) async {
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
          .whereType<ImageProvider>()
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
        await Directory('build/banners').create(recursive: true);
        await File('build/banners/$id.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await state.signIn(name: 'QA');
    await mount(const Scaffold(body: RoomsTabScreen()));
    final slider = find.byKey(const ValueKey('popular-slider'));
    const slides = HobyData.popularBanners;
    const targets = [
      'lucky_star',
      'customized_gift_battle',
      'royal_glory',
      'weekly_star',
      'global_star',
      'weekly_cp',
      'recharge_activity',
      'weekly_cp',
      'recharge_activity',
      'pk_battle',
      'premium_id',
      'game_winner',
      'room_activities',
      'ramadan',
      'eid',
      'christmas',
      'diwali',
      'new_year',
      'world_festivals',
      'room_party',
      'room_star',
      'room_activities',
    ];
    expect(slides.length, 30);
    expect(slides.map((b) => b.asset).toSet(), hasLength(30));
    expect(slides.first.kind, 'weekly');
    expect(slides[1].kind, 'logo');
    expect(slides[2].kind, 'coins');
    expect(slides[3].kind, 'asia');
    expect(slides[4].kind, 'pk');
    expect(slides.any((b) => b.asset.contains('banner_toppers')), false);
    final controller = t.widget<PageView>(slider).controller!;
    final start = controller.page!;
    void checkIndex(int i) {
      expect(find.text('${i + 1} / 30'), findsOneWidget);
      expect(controller.page!.round() % 30, i);
      expect(t.takeException(), isNull);
    }

    Future<void> advance() async {
      await t.pump(const Duration(seconds: 4));
      await t.pump(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 350));
    }

    checkIndex(0);
    await capture('00_ThisWeekPending');
    expect(find.text('Pending'), findsNWidgets(3));
    for (int i = 1; i <= 30; i++) {
      await advance();
      checkIndex(i % 30);
      expect(controller.page, closeTo(start + i, .01));
      if (i == 1) await capture('01_Logo');
      if (i < 5 || i > 26) continue;
      final b = slides[i];
      expect(b.isClientSlide, isTrue);
      final id = targets[i - 5];
      expect(b.payload, id);
      final card = find.byKey(ValueKey(b.asset));
      expect(card.hitTestable(), findsOneWidget);
      final photo = t.widget<Image>(
        find.descendant(of: slider, matching: find.byType(Image)).first,
      );
      expect(photo.fit, BoxFit.contain);
      expect(
        ((photo.image as ResizeImage).imageProvider as AssetImage).assetName,
        b.asset,
      );
      await capture('${(i - 1).toString().padLeft(2, '0')}_$id');
      await t.tap(card);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(
        t.widget<EventDetailScreen>(find.byType(EventDetailScreen)).event.key,
        id,
      );
      await t.pump(const Duration(seconds: 4));
      await t.pageBack();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      checkIndex(i);
    }
    t.view.physicalSize = const Size(320, 700);
    await t.pump();
    for (final delta in [260.0, -260.0]) {
      await t.drag(slider, Offset(delta, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 800));
      checkIndex(delta > 0 ? 29 : 0);
    }
    await advance();
    checkIndex(1);
    await t.tap(find.text('Mine').first);
    await t.pump();
    await t.pump(const Duration(seconds: 6));
    await t.tap(find.text('Popular').first);
    await t.pump();
    checkIndex(0);
    expect(state.coins, 0);
    t.view.physicalSize = const Size(390, 844);
    final feed = _Scores();
    await mount(
      Provider<WeeklyRoomSource>.value(
        value: feed,
        child: const Scaffold(body: RoomsTabScreen()),
      ),
    );
    await capture('QA_Weekly_Before');
    expect(find.text('62.5M'), findsOneWidget);
    expect(t.getCenter(find.text('Room B')).dx, closeTo(193, 3));
    await t.pump(const Duration(seconds: 2));
    await t.pump();
    await capture('QA_Weekly_After');
    expect(find.text('73M'), findsOneWidget);
    expect(t.getCenter(find.text('Room A')).dx, closeTo(193, 3));
    expect(t.getCenter(find.text('Room B')).dx, lessThan(130));
    expect(state.coins, 0);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump();
  });
}
