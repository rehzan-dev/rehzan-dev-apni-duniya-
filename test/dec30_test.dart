import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apni_duniya/data/hoby_data.dart';
import 'package:apni_duniya/main.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/theme/app_theme.dart';
import 'package:apni_duniya/screens/rooms_tab_screen.dart';
import 'package:apni_duniya/screens/voice_room_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('slider duplicates removed, order kept (client 2026-12-30)', () {
    const slides = HobyData.popularBanners;
    expect(slides.length, 27);
    expect(slides[3].kind, 'asia');
    expect(slides[4].kind, 'pk');
    final titles = slides.map((b) => b.title).toList();
    for (final t in ['Weekly CP', 'Room Activities', 'Lucky Star']) {
      expect(titles.where((x) => x == t).length, 1, reason: t);
    }
    // Recharge variants are distinct titles, kept.
    expect(titles.where((x) => x.contains('Recharge Activity')).length, 2);
  });

  test('emoji catalog: 34 exact labels/order, quantities', () async {
    expect(HobyData.roomEmojis.map((e) => e.$1).toList(), [
      'Welcome',
      'Toss coins',
      'Sing',
      'Shy',
      'LOL',
      'Right Kiss',
      'Left Kiss',
      'Hug',
      'Frozen',
      'Fear',
      'Doubt',
      'Dance',
      'Bye',
      'Ask gift',
      'happy',
      'heart eyes',
      'Raise hand',
      'crying',
      'angry',
      'flushed',
      'cool',
      'laughing',
      'laughing tear',
      'vomiting',
      'sleeping',
      'blushing',
      'silly',
      'nose steam',
      'sad',
      'sad tear',
      'shocked',
      'meh',
      'cussing',
      'angle',
    ]);
    for (final (_, asset) in HobyData.roomEmojis) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(1000), reason: asset);
    }
    expect(HobyData.giftQuantities, [1, 5, 10, 50, 100, 200, 300, 500]);
  });

  testWidgets('client batch 2026-12-30 room + popular', (t) async {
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

    // Seed catalog loaded: Hot rooms exist for a fresh user.
    expect(state.users.length, 8);
    expect(state.allRooms.length, 6);

    Future<void> mount(Widget screen) async {
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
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
        await Directory('build/dec30').create(recursive: true);
        await File('build/dec30/$id.png')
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
    expect(state.coins, 0);

    // Popular > Hot lists seed rooms; Games tile on front screen.
    await mount(const Scaffold(body: RoomsTabScreen()));
    await t.pump(const Duration(seconds: 1));
    expect(
      find.text('No rooms available. Tap + to create your room.'),
      findsNothing,
    );
    expect(find.text('Games'), findsWidgets);
    await capture('01_Popular_Hot_Games');
    await tap(find.text('Games').first);
    expect(find.textContaining('pending'), findsWidgets);
    await capture('02_Games_Sheet');
    await tap(find.byTooltip('Close'));

    // Enter own room.
    await state.createRoom(name: 'Studio');
    final room = state.activeRoom!;
    await mount(const VoiceRoomScreen());
    await t.pump(const Duration(seconds: 1));

    // Header: no separate Settings gear, 3-dot present.
    expect(find.byTooltip('Room Settings'), findsNothing);
    expect(find.byTooltip('Room menu'), findsOneWidget);
    expect(find.byTooltip('Keep or Exit room'), findsOneWidget);
    await capture('03_Room');

    // Bottom icons all the same size; mic is the open-mic art.
    for (final tip in ['Chat', 'Mute', 'Emoji', 'Music', 'Messages']) {
      final size = t.getSize(find.byTooltip(tip).first);
      expect(size.width, 46, reason: tip);
      expect(size.height, 46, reason: tip);
    }

    // Chat composer: gallery icon, no @ sign; keyboard inset keeps seats.
    await tap(find.byTooltip('Chat'));
    expect(find.byIcon(Icons.photo_library), findsOneWidget);
    expect(find.byIcon(Icons.alternate_email), findsNothing);
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    for (int i = 0; i < 20; i++) {
      expect(
        find.byKey(ValueKey('seat-$i')),
        findsOneWidget,
        reason: 'seat $i',
      );
    }
    final seatBottom = t
        .getBottomLeft(find.byKey(const ValueKey('seat-19')))
        .dy;
    final fieldTop = t.getTopLeft(find.byType(TextField)).dy;
    expect(seatBottom, lessThan(fieldTop));
    await capture('04_Room_Keyboard');
    await t.enterText(find.byType(TextField), 'Assalamualaikum');
    await tap(find.byTooltip('Send'));
    expect(state.roomChat.last.text, 'Assalamualaikum');
    expect(find.byType(TextField), findsNothing);
    t.view.viewInsets = FakeViewPadding.zero;
    await t.pump();

    // Picture + emoji messages (local).
    state.sendRoomImage(
      Uint8List.fromList(
        await rootBundle
            .load('assets/generated/emoji_welcome.webp')
            .then((d) => d.buffer.asUint8List()),
      ),
    );
    await t.pump();
    expect(state.roomChat.last.imageBytes, isNotNull);

    await capture('04b_AfterImage');
    // Emoji panel: 2 lines, first category only, tap sends.
    await tap(find.byTooltip('Emoji'));
    expect(find.byKey(const ValueKey('emoji-Welcome')), findsOneWidget);
    expect(find.byKey(const ValueKey('emoji-Toss coins')), findsOneWidget);
    await capture('05_Emoji_Panel');
    await tap(find.byKey(const ValueKey('emoji-Welcome')));
    expect(state.roomChat.last.emojiLabel, 'Welcome');
    await t.pump(const Duration(seconds: 2));

    // Share sheet: Invite/Share tabs, note, friend list, WhatsApp.
    await tap(find.byTooltip('Share room'));
    expect(find.text('Invite'), findsOneWidget);
    expect(find.text('Share'), findsWidgets);
    expect(
      find.text('You can only invite people who followed you'),
      findsOneWidget,
    );
    expect(find.text('Search for friends'), findsOneWidget);
    expect(find.textContaining('WhatsApp'), findsOneWidget);
    await capture('06_Share_Sheet');
    await tap(find.text('Share').last);
    expect(state.sentRoomInvites, isNotEmpty);
    expect(find.text('Invited'), findsOneWidget);
    await tap(find.byTooltip('Close'));

    // Rename room (ID unchanged) + DP persist via state.
    await tap(find.text('Studio'));
    expect(find.textContaining('unchanged'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, 'Studio New');
    await tap(find.text('Save'));
    expect(room.name, 'Studio New');
    expect(room.id, isNotEmpty);
    await state.setActiveRoomPhoto(Uint8List.fromList([1, 2, 3]));
    expect(room.photoBytes, isNotNull);
    room.photoBytes = null;

    // Gift panel: receiver mic+DP only, quantities, plus sheet.
    await t.pump(const Duration(seconds: 5));
    state.takeSeat(0);
    await t.pump();
    await capture('06b_BeforeGift');
    await t.tap(find.byTooltip('Send gift'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('gift-panel')), findsOneWidget);
    expect(find.text('All'), findsWidgets);
    expect(find.text('Mic All'), findsNothing);
    // No sender name / sending label in receiver selector area.
    expect(find.textContaining('sending'), findsNothing);
    await capture('07_Gift_Panel');
    await t.ensureVisible(find.text('Lucky'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Lucky'));
    await t.pump(const Duration(milliseconds: 600));
    await capture('07b_Lucky_Panel');
    expect(find.text('Lucky Butterfly'), findsOneWidget);
    await t.ensureVisible(find.text('Gift'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Gift'));
    await t.pump(const Duration(milliseconds: 600));
    await tap(find.byTooltip('Exchange / Diamond / Recharge'));
    expect(find.text('Exchange'), findsOneWidget);
    expect(find.text('Diamond'), findsOneWidget);
    expect(find.text('Recharge'), findsOneWidget);
    await capture('08_Coins_Plus_Sheet');
    await t.tapAt(const Offset(20, 20));
    await t.pump(const Duration(milliseconds: 450));
    // Quantity dropdown contains 200 and 300.
    await tap(find.byType(DropdownButton<int>));
    expect(find.text('200'), findsWidgets);
    expect(find.text('300'), findsWidgets);
    expect(find.text('500'), findsWidgets);
    await capture('09_Gift_Quantities');
    await tap(find.text('500').last);
    await tap(find.byTooltip('Close'));
    expect(state.coins, 0);

    // Keep / Exit overlay.
    await tap(find.byTooltip('Keep or Exit room'));
    expect(find.text('Keep'), findsOneWidget);
    expect(find.text('Exit'), findsOneWidget);
    await capture('10_Keep_Exit');
    await tap(find.text('Keep'));
    expect(state.roomMinimised, isTrue);
    expect(state.activeRoom, isNotNull);

    // Floating pill returns / leaves.
    await mount(
      const Scaffold(
        body: Stack(children: [SizedBox.expand(), MinimisedRoomPill()]),
      ),
    );
    expect(find.byType(MinimisedRoomPill), findsOneWidget);
    expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
    await capture('11_Floating_Pill');
    await tap(find.byIcon(Icons.power_settings_new));
    await t.pump(const Duration(milliseconds: 450));
    expect(state.activeRoom, isNull);
    expect(state.roomMinimised, isFalse);

    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 5));
  });
}
