import 'dart:io';

import 'package:apni_duniya/data/demo_data.dart';
import 'package:apni_duniya/data/event_art.dart';
import 'package:apni_duniya/data/seed.dart';
import 'package:apni_duniya/models/models.dart';
import 'package:apni_duniya/screens/event_detail_screen.dart';
import 'package:apni_duniya/screens/voice_room_screen.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Results implements EventResults {
  @override
  Stream<Standings> watch(String event, {String? country}) => Stream.value(
    Standings(
      [
        for (int i = 21; i >= 1; i--)
          Standing(i, 'Rank $i', '$i', country: country ?? 'pk', id: '$i'),
      ],
      self: const Standing(30, 'Current user', '3'),
      monthlyRecharge: 'Verified total',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppState state;
  setUpAll(() async {
    await (FontLoader(
      'Barlow',
    )..addFont(rootBundle.load('assets/fonts/BarlowMedium.ttf'))).load();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'QA',
      'user_id': '112',
      'pk_manager': true,
      'coin_seller': true,
    });
    state = AppState();
    await state.restoreSession();
  });
  test('New and restored accounts have no free credits, roles, claims or sample records', () async {
    expect(
      [state.coins, state.diamonds, state.rubies, state.sellerBalance],
      [0, 0, 0, 0],
    );
    expect(
      state.isCoinSeller || state.isPkManager || state.canSeeAgency,
      false,
    );
    expect([
      ...state.giftRecords,
      ...state.redPackets,
      ...state.ledger,
      ...state.sellerTransfers,
      ...state.moments,
    ], isEmpty);
    // v2.8.0: sample catalog (people/rooms) is loaded so Popular > Hot
    // lists rooms; it carries no credits or records for the account.
    expect(state.users, isNotEmpty);
    expect(state.allRooms, isNotEmpty);
    await state.signIn(name: 'Test');
    expect(state.coins, 0);
    expect(state.ledger, isEmpty);
    state.coins = 90000;
    state.diamonds = 2000;
    state.rubies = 300;
    for (final m in PaymentMethod.values) {
      await state.attemptRecharge(coins: 100000, pricePkr: 1000, method: m);
      expect(state.ledger.first.type, LedgerType.rechargePending);
    }
    expect(state.claimDailyReward(), isNull);
    expect(state.claimEventTask('mic1000'), isFalse);
    expect(
      state.sendGift(gift: Seed.gifts.first, receiver: state.currentUser!),
      isNotNull,
    );
    expect(state.buyMallItem('Frame', 'Test', 100), isNotNull);
    expect(state.exchangeDiamondsToCoins(130), isNotNull);
    expect(state.exchangeRubiesToCoins(100), isNotNull);
    expect(state.openTreasureChest(1), isNotNull);
    expect(state.claimRedPacket('pending'), isNotNull);
    expect(state.sellerTransfer('123', 500), isNotNull);
    expect(state.activateVip(1, 100), isNotNull);
    expect(state.withdraw(50, 'pending'), isNotNull);
    expect(state.completeTask('pending'), isNotNull);
    expect([state.coins, state.diamonds, state.rubies], [90000, 2000, 300]);
    expect(state.activeOwnedItems, isEmpty);
    expect(
      state.ledger.every((e) => e.type == LedgerType.rechargePending),
      true,
    );
  });
  test('Shared event and gift artwork, all flags, VIP and package prices', () {
    expect(eventIcons.keys.toSet(), eventCatalog.map((e) => e.key).toSet());
    expect(eventCatalog.length, 22);
    expect(
      giftGroups.keys.toList().indexOf('Country'),
      giftGroups.keys.toList().indexOf('Custom') + 1,
    );
    expect(giftGroups['Country']!, hasLength(249));
    for (final id in giftGroups['Country']!) {
      expect(gallery[id]!.price, 50000);
    }
    expect(gallery.values.where((g) => g.star).length, 3);
    expect(giftGroups['Gift']!.take(8).map((id) => gallery[id]!.price), [
      12949,
      23589,
      32905,
      32589,
      67789,
      91591,
      107989,
      107989,
    ]);
    expect(gallery['golden_microphone']!.price, 10800);
    expect(gallery['lucky_star']!.price, 21600);
    expect(rewardLevels, [5, 3, 1]);
    expect(Seed.rechargePackages, [
      for (int n = 1; n <= 20; n++) {'rs': n * 1000, 'coins': n * 100000},
    ]);
    final ids = giftGroups.values.expand((v) => v).toSet();
    for (final key in eventGiftIds.keys) {
      expect(ids.containsAll(eventGiftIds[key]!), true, reason: key);
    }
    for (final p in [
      for (final id in ids) gallery[id]!.asset,
      for (final key in eventIcons.keys) eventArt(key),
      for (final key in eventIcons.keys)
        for (final level in rewardLevels)
          for (final k in [...rewardKinds.keys, 'vip'])
            rewardArt(key, level, k),
      for (int v = 1; v <= 7; v++)
        for (final k in [...rewardKinds.keys, 'mic', 'profile'])
          art('vip_priv_${v}_$k'),
    ]) {
      expect(File(p).existsSync(), true, reason: p);
    }
  });
  Future<void> mount(
    WidgetTester t,
    Widget screen, {
    bool results = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: Provider<EventResults?>.value(
          value: results ? _Results() : null,
          child: MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.light(),
            home: screen,
          ),
        ),
      ),
    );
    await t.pump();
  }

  Future<void> tap(WidgetTester t, String label) async {
    final f = find.text(label).last;
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    expect(t.takeException(), isNull);
  }

  for (final event in eventCatalog) {
    testWidgets('Narrow phone • ${event.title} • three tabs', (t) async {
      await mount(t, EventDetailScreen(event: event));
      expect(find.textContaining('Sample board'), findsNothing);
      expect(find.text('Last week'), findsNothing);
      await tap(t, event.tabs[1]);
      if (event.key == 'premium_id') {
        for (final k in ['0', '9', '7', '8', '5']) {
          await tap(t, k);
        }
        expect(find.text('0978'), findsOneWidget);
      }
      if (event.key == 'global_star') {
        await tap(t, 'National Star');
        expect(find.textContaining('National Star'), findsWidgets);
      }
      await tap(t, 'Rewards');
      for (final v in [5, 3, 1]) {
        final f = find.text('VIP $v');
        await t.ensureVisible(f);
        await t.pump();
        expect(f, findsOneWidget);
      }
      expect(find.text('Customized Gift'), findsNothing);
    });
  }
  testWidgets('Only verified Top 20 and own position are rendered', (t) async {
    await mount(t, EventDetailScreen(event: eventCatalog.first), results: true);
    await t.pump();
    expect(find.text('Rank 1'), findsOneWidget);
    expect(find.text('Rank 20'), findsOneWidget);
    expect(find.text('Rank 21'), findsNothing);
    expect(find.text('Current user'), findsOneWidget);
    await tap(t, 'National Star');
  });
  testWidgets(
    'Gift selection resets between categories and search, flags are searchable',
    (t) async {
      await mount(t, const Scaffold(body: GiftGallery()));
      await tap(t, 'Golden Apple');
      expect(find.text('Preview · 23,589'), findsOneWidget);
      await tap(t, 'Custom');
      expect(find.text('Select a gift'), findsOneWidget);
      await tap(t, 'Country');
      await t.enterText(find.byType(TextField), 'pakistan');
      await t.pump();
      await tap(t, 'Pakistan');
      expect(find.text('Preview · 50,000'), findsOneWidget);
      await tap(t, 'Preview · 50,000');
      expect(find.text('PREVIEW'), findsOneWidget);
      expect(state.coins, 0);
      expect(state.ledger, isEmpty);
    },
  );
}
