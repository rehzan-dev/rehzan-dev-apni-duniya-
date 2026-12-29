import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:apni_duniya/data/event_art.dart';
import 'package:apni_duniya/data/lucky_gifts.dart';
import 'package:apni_duniya/screens/voice_room_screen.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/widgets/lucky_combo.dart';

class _FixedRandom implements Random {
  final double value;
  const _FixedRandom(this.value);
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Lucky catalog: 24 gifts, exact video order, names and prices', () {
    expect(giftGroups['Lucky'], LuckyGifts.ids);
    expect(LuckyGifts.ids.length, 24);
    final items = [for (final id in LuckyGifts.ids) gallery[id]!];
    expect(items.map((g) => (g.name, g.price)).toList(), [
      ('Lucky Butterfly', 2160),
      ('Lucky Icecream', 324),
      ('Lucky Sunflower', 756),
      ('Magic Snow', 540),
      ('Lucky Chicken', 864),
      ('pigeon', 30),
      ('Flower Bunch', 50),
      ('Lucky Clover', 216),
      ('Golden Rocket', 5400),
      ('Golden Microphone', 10800),
      ('LuckyStar', 21600),
      ('Lucky Rose', 540),
      ('football', 1080),
      ('Magic ball', 864),
      ('Lucky microphone', 2700),
      ('Lucky Kiss', 1620),
      ('Mystery Gift', 8400),
      ('Ice Sword', 77),
      ('Ice Totem', 177),
      ('Ice Magic Wand', 277),
      ('Fire Knife', 77),
      ('Fire Totem', 177),
      ('Fire Magic Wand', 277),
      ('Lucky Crown', 3240),
    ]);
    // Artwork + b64 pipeline pair for every Lucky gift.
    for (final item in items) {
      expect(File(item.asset).existsSync(), true, reason: item.asset);
      final b64 = item.asset
          .replaceFirst('assets/generated/', 'assets/generated-b64/')
          .replaceFirst('.webp', '.b64');
      expect(File(b64).existsSync(), true, reason: b64);
    }
  });

  test('Combo stacks inside the window and resets after it', () {
    final combo = LuckyCombo();
    final t0 = DateTime(2026, 12, 29, 21);
    expect(combo.add(1, t0), 1);
    expect(combo.add(5, t0.add(const Duration(seconds: 3))), 6);
    expect(combo.add(10, t0.add(const Duration(seconds: 9))), 16);
    // Window expired: next send starts from its own quantity.
    expect(combo.add(2, t0.add(const Duration(seconds: 30))), 2);
  });

  test('Congrats maths: back = price x multiplier (video verified)', () {
    expect(LuckyGifts.winBackCoins(77, 20), 1540);
    expect(LuckyGifts.winBackCoins(77, 250), 19250);
    expect(LuckyGifts.winBackCoins(50, 20), 1000);
    expect(
      LuckyGifts.congratsText('Fire Knife', 20, 77),
      'Congrats! send lucky gift Fire Knife win 20x times back 1540 coins',
    );
    expect(
      LuckyGifts.bannerText('Ali', 'pigeon', 100),
      'Ali send lucky gift pigeon won a 100X times bonus',
    );
  });

  test('Simulation rolls per quantity; safeguards: balance/ledger untouched',
      () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    final coinsBefore = state.coins;
    final ledgerBefore = state.ledger.length;
    // Fixed roll inside the 100x placeholder band.
    final result = LuckySendResult.simulate(
      giftId: 'pigeon',
      giftName: 'pigeon',
      giftAsset: gallery['pigeon']!.asset,
      price: 30,
      quantity: 5,
      comboCount: 5,
      random: const _FixedRandom(0.01),
    );
    expect(result.wins, [100, 100, 100, 100, 100]);
    expect(result.bestMultiplier, 100);
    expect(result.totalWinBack, 5 * 30 * 100);
    // No-win roll.
    final noWin = LuckySendResult.simulate(
      giftId: 'pigeon',
      giftName: 'pigeon',
      giftAsset: gallery['pigeon']!.asset,
      price: 30,
      quantity: 3,
      comboCount: 3,
      random: const _FixedRandom(0.99),
    );
    expect(noWin.wins, isEmpty);
    expect(state.coins, coinsBefore);
    expect(state.ledger.length, ledgerBefore);
  });

  testWidgets('Lucky tab shows pool ticker, disclaimer and test label',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.signIn(name: 'QA');
    await state.createRoom(name: 'Studio');
    GalleryItem? sent;
    var sentQty = 0;
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => GiftGallery(
                      roomHeight: 844,
                      onLuckySend: (item, qty) {
                        sent = item;
                        sentQty = qty;
                      },
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump(const Duration(milliseconds: 600));
    await t.ensureVisible(find.text('Lucky'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Lucky'));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('TOP to get 1000 times'), findsOneWidget);
    expect(find.textContaining('2,913,934'), findsOneWidget);
    expect(find.textContaining('fair randomized'), findsOneWidget);
    expect(find.textContaining('Test preview'), findsOneWidget);
    expect(find.text('Lucky Butterfly'), findsOneWidget);
    expect(find.text('pigeon'), findsOneWidget);
    // Select pigeon and send: panel closes, callback fires, no coins move.
    await t.tap(find.byKey(const ValueKey('tile-pigeon')));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(find.textContaining('Send · 30'));
    await t.pump(const Duration(milliseconds: 600));
    expect(sent?.id, 'pigeon');
    expect(sentQty, 1);
    expect(state.coins, 0);
    expect(state.ledger, isEmpty);
  });

  testWidgets('Combo overlay: cannon counter, splash, banner, Congrats',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    var ended = false;
    final result = LuckySendResult.simulate(
      giftId: 'fire_knife',
      giftName: 'Fire Knife',
      giftAsset: gallery['fire_knife']!.asset,
      price: 77,
      quantity: 10,
      comboCount: 17,
      random: const _FixedRandom(0.01), // 100x placeholder band
    );
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LuckyComboOverlay(
            result: result,
            senderName: 'Ali',
            onEnd: () => ended = true,
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 1600));
    expect(find.text('x17'), findsOneWidget);
    expect(find.text('x100'), findsOneWidget);
    expect(
      find.text('Ali send lucky gift Fire Knife won a 100X times bonus'),
      findsOneWidget,
    );
    expect(find.textContaining('Congrats! send lucky gift Fire Knife'),
        findsOneWidget);
    expect(find.text(LuckyGifts.testLabel), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(ended, true);
  });
}
