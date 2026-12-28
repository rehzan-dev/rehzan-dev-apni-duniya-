import 'dart:async';

import 'package:apni_duniya/models/models.dart';
import 'package:apni_duniya/screens/me_screen.dart';
import 'package:apni_duniya/screens/family_screen.dart';
import 'package:apni_duniya/screens/levels_screen.dart';
import 'package:apni_duniya/screens/recharge_center_screen.dart';
import 'package:apni_duniya/data/levels.dart';
import 'package:apni_duniya/widgets/room_activity.dart';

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
import 'package:apni_duniya/screens/voice_room_screen.dart';
import 'package:apni_duniya/screens/rooms_tab_screen.dart';
import 'package:apni_duniya/main.dart';

class _TestFeed implements RoomAnnouncements {
  final controller = StreamController<RoomNotice>.broadcast();
  @override
  Stream<RoomNotice> watch(String roomId) => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 100 client thresholds, on each side of every boundary', () {
    const lakh = [
      0,
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      50,
      100,
      150,
      200,
      250,
      300,
      350,
      400,
      450,
      500,
      600,
      700,
      800,
      900,
      1000,
      1100,
      1200,
      1300,
      1400,
      1500,
      1600,
      1700,
      1800,
      1900,
      2000,
      2100,
      2200,
      2300,
      2400,
      2500,
      2600,
      2700,
      2800,
      2900,
      3000,
      3100,
      3200,
      3300,
      3400,
      3500,
      3700,
      3900,
      4100,
      4300,
      4500,
      4700,
      4900,
      5100,
      5300,
      5500,
      5700,
      5900,
      6100,
      6300,
      6500,
      6700,
      6900,
      7100,
      7300,
      7500,
      7700,
      7900,
      8100,
      8300,
      8500,
      8700,
      8900,
      9100,
      9300,
      9500,
      9700,
      9900,
      10100,
      10300,
      10500,
      10700,
      10900,
      11100,
      11300,
      11500,
      11700,
      11900,
      12100,
      12300,
      12500,
      12700,
      12900,
      13100,
      13300,
      13500,
    ];
    expect(lakh.length, 101);
    for (var i = 1; i <= 100; i++) {
      final n = lakh[i] * 100000;
      expect(sendingLevelThresholds[i], n);
      expect(nextSendingThreshold(n - 1), n);
      for (final get in [wealthLevelForSending, charmLevelForReceiving]) {
        expect(get(n - 1), i - 1);
        expect(get(n), i);
        expect(get(n + 1), i);
      }
    }
    expect(nextSendingThreshold(1350000000), isNull);
  });

  testWidgets('Family, profile, country, room and badge visuals', (t) async {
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
        await Directory('build/dec25').create(recursive: true);
        await File('build/dec25/$id.png')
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

    await state.signIn(name: 'QA');
    final me = state.currentUser!;
    await mount(const FamilyScreen());
    await capture('01_FamilyEmpty');
    await t.enterText(find.byType(TextField), 'Studio');
    await tap(find.text('Create Family').last);
    expect(state.myFamily?.name, 'Studio');
    expect(state.myFamily?.members.length, 1);
    await t.pump(const Duration(seconds: 5));
    await t.pump(const Duration(milliseconds: 500));
    await capture('02_FamilyJoined');
    final peers = [
      for (final (i, n) in ['Orchid', 'Pearl', 'Ruby'].indexed)
        AppUser(id: 'QA0$i', name: n, countryCode: ['IN', 'JP', 'PK'][i]),
    ];
    for (final (i, u) in peers.indexed) {
      state.demoFamilies.add(
        Family(
          id: 'group$i',
          name: '${u.name} Club',
          owner: u,
          members: [u],
          monthlyContribution: [5, 1, 6][i],
        ),
      );
      state.allRooms.add(
        Room(
          id: 'test$i',
          owner: u,
          name: '${u.name} Room',
          countryName: ['India', 'Japan', 'Pakistan'][i],
        ),
      );
    }
    await mount(const FamilyScreen());
    await capture('03_QA_FamilyRanks');
    expect(
      t.getCenter(find.text('Orchid Club').first).dx,
      lessThan(t.getCenter(find.text('Ruby Club').first).dx),
    );
    expect(
      t.getCenter(find.text('Pearl Club').first).dx,
      greaterThan(t.getCenter(find.text('Ruby Club').first).dx),
    );
    await tap(find.text('Total Families'));
    await capture('04_QA_AllFamilies');
    await mount(const Scaffold(body: RoomsTabScreen()));
    await tap(find.text('Country'));
    await capture('05_QA_Pakistan');
    expect(find.text('Ruby Room'), findsOneWidget);
    await tap(find.byKey(const ValueKey('country-in')));
    expect(find.text('Orchid Room'), findsOneWidget);
    expect(find.text('Ruby Room'), findsNothing);
    await capture('06_QA_India');
    await tap(find.text('More'));
    await capture('07_Countries');
    await t.enterText(find.byType(TextField), 'japan');
    await t.pump();
    await tap(find.text('Japan').last);
    expect(find.text('Pearl Room'), findsOneWidget);
    await capture('08_QA_Japan');
    await tap(find.text('More'));
    await t.enterText(find.byType(TextField), 'france');
    await t.pump();
    await tap(find.text('France').last);
    expect(find.text('No rooms available in France.'), findsOneWidget);
    await mount(const Scaffold(body: RoomsTabScreen()));
    await t.drag(find.byType(PageView).first, const Offset(-330, 0));
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    await t.drag(find.byType(PageView).first, const Offset(-330, 0));
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    await capture('09_Popular');
    const sheet = AssetImage('assets/generated/mehwish_dec25.webp');
    await tap(find.image(sheet));
    await capture('10_Recharge');
    expect(find.image(sheet), findsWidgets);
    await mount(const RechargeCenterScreen());
    await capture('11_RechargeHub');
    await mount(const Scaffold(body: MeScreen()));
    await capture('12_Profile');
    for (final send in [true, false]) {
      state.giftRecords.add(
        GiftRecord(
          id: 'test-$send',
          giftName: 'QA',
          otherParty: 'QA',
          coins: send ? 1000000 : 100000,
          time: DateTime(2026),
          sent: send,
        ),
      );
    }
    expect(state.wealthLevel, 10);
    expect(state.charmLevel, 1);
    state.achievedBadges.addAll(['Weekly Star', 'Room Legend', 'Sender Star']);
    me.isAgencyOwner = true;
    me.isOfficial = true;
    state.isCoinSeller = true;
    state.isPkManager = true;
    expect(state.roleTags, [
      'Agency Owner',
      'Coin Seller',
      'Official',
      'PK Manager',
    ]);
    await mount(const Scaffold(body: MeScreen()));
    await capture('13_QA_Roles');
    final strip = find.byKey(const Key('profile_roles'));
    final firstRole = t.getCenter(find.text('Agency Owner').first).dy;
    for (final title in state.roleTags) {
      expect(t.getCenter(find.text(title).first).dy, closeTo(firstRole, .5));
    }
    await t.drag(strip, const Offset(-400, 0));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('PK Manager').first.hitTestable(), findsOneWidget);
    await capture('13b_QA_RolesScrolled');
    me.isAgencyOwner = false;
    me.isHost = true;
    me.isOfficial = false;
    state.isCoinSeller = false;
    state.isPkManager = false;
    expect(state.roleTags, ['Host']);
    await mount(const Scaffold(body: MeScreen()));
    await capture('14_QA_Host');
    for (final wealth in [true, false]) {
      await mount(LevelsScreen(initialWealth: wealth));
      final kind = wealth ? 'Wealth' : 'Charm';
      await capture('15_QA_${kind}Progress');
      expect(find.text('Copy Table'), findsNothing);
      await t.ensureVisible(find.text('91-100'));
      await t.pump();
      await capture('16_${kind}Badges');
    }
    await state.createRoom(name: 'Studio');
    final feed = _TestFeed();
    await mount(
      Provider<RoomAnnouncements>.value(
        value: feed,
        child: const VoiceRoomScreen(),
      ),
    );
    await t.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('empty-throne')), findsNWidgets(19));
    await capture('17_Room');
    await tap(find.byTooltip('Follow room'));
    expect(state.followedRooms, contains(state.activeRoom!.id));
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(milliseconds: 550));
    state.toggleSeatLock(0);
    state.joinedAgencyName = 'QA Agency';
    await tap(find.byTooltip('Chat'));
    await t.enterText(find.byType(TextField), 'Assalamualaikum');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(state.roomChat.last.text, 'Assalamualaikum');
    expect(find.byKey(const Key('empty-throne')), findsNWidgets(18));
    await capture('18_QA_Chat');
    final roomId = state.activeRoom!.id;
    void emit(String id, {int? win, String? room}) => feed.controller.add(
      RoomNotice(
        id: id,
        roomId: room ?? roomId,
        giftId: 'golden_apple',
        sender: me,
        count: 2,
        multiplier: win,
      ),
    );
    emit('other', room: 'wrong');
    await t.pump();
    expect(find.text('×2'), findsNothing);
    emit('1');
    emit('1');
    emit('2', win: 100);
    await t.pump();
    await t.pump(const Duration(milliseconds: 660));
    expect(find.text('×2'), findsOneWidget);
    await capture('19_QA_GiftRibbon');
    await t.pump(const Duration(milliseconds: 3200));
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('100×'), findsOneWidget);
    await capture('20_QA_LuckyRibbon');
    await t.pump(const Duration(seconds: 4));
    expect(state.coins, 0);
    expect(find.text('100×'), findsNothing);
    await feed.controller.close();
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 5));
  });
}
