import 'dart:async';

import 'package:apni_duniya/models/models.dart';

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
import 'package:apni_duniya/main.dart';
import 'package:apni_duniya/widgets/room_magic.dart';
import 'package:apni_duniya/screens/room_settings_screen.dart';

class _TestFeed implements RoomAnnouncements {
  final controller = StreamController<RoomNotice>.broadcast();
  @override
  Stream<RoomNotice> watch(String roomId) => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Room layout, durable settings, verified events and native effects',
    (t) async {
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
          await Directory('build/rooms').create(recursive: true);
          await File('build/rooms/$id.png')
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

      await state.createRoom(name: 'Studio');
      final room = state.activeRoom!;
      final feed = _TestFeed();
      Future<void> showRoom() async {
        await mount(
          Provider<RoomAnnouncements>.value(
            value: feed,
            child: const VoiceRoomScreen(),
          ),
        );
        await t.pump(const Duration(seconds: 3));
      }

      await showRoom();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Invite'), findsNothing);
      expect(state.roomChat.last.text, 'QA Enter the Room');
      await capture('01_Room');
      state.listenersInRoom[me.id] = me;
      for (int i = 1; i <= 6; i++) {
        state.listenersInRoom['person-$i'] = AppUser(
          id: 'person-$i',
          name: 'Listener $i',
        );
      }
      state.touchRoom();
      await t.pump();
      expect(state.roomParticipants.length, 7);
      expect(find.text(' 7'), findsOneWidget);
      await capture('01a_Listener_count');
      state.listenersInRoom.clear();
      state.touchRoom();
      await t.pump();
      await tap(find.byTooltip('More actions'));
      expect(find.text('Invite'), findsOneWidget);
      await capture('01b_Mic_controls');
      await t.tapAt(const Offset(10, 30));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      for (final size in const [
        Size(320, 568),
        Size(360, 800),
        Size(390, 844),
      ]) {
        t.view.physicalSize = size;
        await t.pump();
        await tap(find.byTooltip('Send gift'));
        final panel = t.getTopLeft(find.byKey(const Key('gift-panel'))).dy;
        for (int i = 0; i < 20; i++) {
          expect(
            t.getBottomLeft(find.byKey(ValueKey('seat-$i'))).dy,
            lessThanOrEqualTo(panel + 1),
          );
        }
        final tiles = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith('tile-'),
        );
        final rects = tiles
            .evaluate()
            .map((e) => t.getRect(find.byWidget(e.widget)))
            .where((r) => r.left >= 0 && r.right <= size.width)
            .toList();
        expect(rects.length, 8);
        expect(rects.map((r) => r.top).toSet().length, 2);
        final controls = t.getTopLeft(find.byType(DropdownButton<int>)).dy;
        expect(rects.every((r) => r.bottom <= controls + 1), isTrue);
        await t.tap(find.text('Happy Birthday'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
        await capture('02_Gifts_${size.width.toInt()}');
        await tap(find.text('Send · 107,989'));
        expect(find.byKey(const Key('gift-panel')), findsNothing);
        expect(state.coins, 0);
        expect(state.ledger, isEmpty);
        expect(state.roomChat.where((m) => m.isGift), isEmpty);
        await t.pump(const Duration(seconds: 6));
        await t.pump(const Duration(seconds: 1));
      }
      await tap(find.byTooltip('Chat'));
      await t.enterText(find.byType(TextField), 'Hello');
      await tap(find.byTooltip('Send'));
      expect(state.roomChat.last.text, 'Hello');
      expect(find.byType(TextField), findsNothing);
      await tap(find.byTooltip('Room menu'));
      await tap(find.text('Animation previews'));
      await tap(find.text('VIP 1 · Entry'));
      expect(find.text('PREVIEW'), findsOneWidget);
      await tap(find.byTooltip('Close'));
      await mount(const RoomSettingsScreen());
      await tap(find.text('Mic Seat Settings'));
      await tap(find.byKey(const ValueKey('mic-2')));
      expect(find.text('Occupied seats must stay visible.'), findsOneWidget);
      for (int i in [5, 6, 7, 8, 10, 14, 15, 16, 18, 19]) {
        await tap(find.byKey(ValueKey('mic-$i')));
      }
      await capture('03_Mic_settings');
      await tap(find.text('Apply Changes'));
      expect(room.hiddenSeats.length, 10);
      state.setAnnouncement('Welcome home');
      await t.pump();
      await state.leaveRoom();
      room.hiddenSeats.clear();
      await state.enterRoom(room);
      expect(room.hiddenSeats.length, 10);
      expect(state.roomChat.first.text, 'Welcome home');
      state.takeSeat(7);
      expect(state.seats[7].user, isNull);
      await showRoom();
      expect(find.byKey(const ValueKey('seat-7')), findsNothing);
      await capture('04_Custom_seats');
      expect(await state.applySeatLayout(room, 30, {}), isTrue);
      await t.pump();
      expect(find.byKey(const ValueKey('seat-29')), findsOneWidget);
      await capture('05_30_seats');
      expect(await state.applySeatLayout(room, 20, {}), isTrue);
      await t.pump();
      feed.controller.add(
        RoomNotice(
          id: 'a',
          roomId: room.id,
          giftId: 'golden_apple',
          sender: me,
          recipient: me,
          count: 2,
        ),
      );
      await t.pump();
      await t.pump(const Duration(seconds: 3));
      expect(state.roomChat.last.text, 'Golden Apple  ×2  to  QA');
      await capture('06_QA_gift');
      await tap(find.byTooltip('Pause announcements'));
      await tap(find.text('20 minutes'));
      await tap(find.text('Confirm'));
      expect(find.byTooltip('Pause announcements'), findsNothing);
      await tap(find.byTooltip('Room menu'));
      await tap(find.text('Do Not Disturb · On'));
      await tap(find.text('Turn off'));
      await t.pump(const Duration(seconds: 4));
      feed.controller.add(
        RoomNotice(
          id: 'b',
          roomId: 'QA',
          sender: me,
          kind: NoticeKind.win,
          global: true,
          count: 10,
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 800));
      expect(find.text('WON 10'), findsOneWidget);
      await capture('07_QA_win');
      await t.pump(const Duration(seconds: 4));
      feed.controller.add(
        RoomNotice(
          id: 'c',
          roomId: 'QA',
          sender: me,
          kind: NoticeKind.box,
          global: true,
        ),
      );
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 1450));
      expect(find.text('5'), findsOneWidget);
      await capture('08_QA_opening');
      await t.pump(const Duration(seconds: 8));
      final visitor = AppUser(id: 'listener', name: 'Visitor', vipLevel: 1);
      feed.controller.add(
        RoomNotice(
          id: 'd',
          roomId: room.id,
          sender: visitor,
          kind: NoticeKind.entry,
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 700));
      expect(state.roomParticipants.length, 2);
      expect(state.roomChat.last.text, 'Visitor Enter the Room');
      expect(find.text('VIP 1'), findsOneWidget);
      await t.pump(const Duration(seconds: 6));
      feed.controller.add(
        RoomNotice(
          id: 'e',
          roomId: room.id,
          sender: visitor,
          kind: NoticeKind.exit,
        ),
      );
      await t.pump();
      expect(state.roomParticipants.length, 1);
      await feed.controller.close();
      expect(state.coins, 0);
      await showRoom();
      await state.enterRoom(room);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      int frame = 0;
      for (final scene in sceneLabels.keys) {
        final ctx = t.element(find.byType(VoiceRoomScreen));
        await t.runAsync(() async {
          for (final a in [
            'room_magic.webp',
            'room_worlds.webp',
            'gift_birthday.webp',
          ]) {
            await precacheImage(AssetImage('assets/generated/$a'), ctx);
          }
        });
        previewMagic(ctx, scene);
        await t.pump();
        final duration = sceneLengths[scene]!;
        if (const bool.fromEnvironment('MOVIE')) {
          for (int i = 0; i < duration * 20 ~/ 1000; i++) {
            await t.pump(const Duration(milliseconds: 50));
            expect(t.takeException(), isNull);
            await t.runAsync(() async {
              final img =
                  await (key.currentContext!.findRenderObject()
                          as RenderRepaintBoundary)
                      .toImage(pixelRatio: 2);
              final bytes = await img.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              );
              await Directory('build/frames').create(recursive: true);
              await File('build/frames/${frame++}.rgba')
                  .writeAsBytes(bytes!.buffer.asUint8List());
              img.dispose();
            });
          }
        } else {
          await t.pump(Duration(milliseconds: duration * 3 ~/ 10));
          await capture('09_${scene.name}_a');
          await t.pump(Duration(milliseconds: duration * 4 ~/ 10));
          await capture('10_${scene.name}_b');
          await t.pump(Duration(milliseconds: duration));
        }
        await t.pump(const Duration(seconds: 1));
        await t.pump();
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
    timeout: const Timeout(Duration(minutes: 12)),
  );
}
