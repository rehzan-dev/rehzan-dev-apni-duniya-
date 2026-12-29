import 'dart:math';

/// Lucky gift working (client Ali videos 2026-12-29, v2.7.0).
///
/// Catalog names/prices are exact from the client video gallery
/// (24 gifts, 3 pages of 4x2). The win-back mechanic shown in the
/// video is: sender pays the gift price, a randomized multiplier can
/// win back price x multiplier coins (verified: Fire Knife 77 x 20 =
/// 1,540; 77 x 250 = 19,250; Flower Bunch 50 x 20 = 1,000).
///
/// IMPORTANT: the real odds, jackpot-pool rules and live coin
/// deduction/credit are NOT confirmed by the client and need the
/// backend (server-owned balance + randomness). Until then this runs
/// as a clearly test-labelled preview only: NO balance deduction, NO
/// win credit, ledger untouched. The odds below are a documented
/// PLACEHOLDER for the test preview, pending Ali confirmation —
/// never present them as final.
class LuckyGifts {
  /// 24 Lucky gifts in exact video page order (4x2 x 3 pages).
  static const List<String> ids = [
    // Page 1
    'lucky_butterfly', 'lucky_icecream', 'lucky_sunflower', 'magic_snow',
    'lucky_chicken', 'pigeon', 'flower_bunch', 'lucky_clover',
    // Page 2
    'golden_rocket', 'golden_microphone', 'lucky_star', 'lucky_rose',
    'football', 'magic_ball', 'lucky_microphone', 'lucky_kiss',
    // Page 3
    'mask', 'ice_sword', 'ice_totem', 'ice_wand',
    'fire_knife', 'fire_totem', 'fire_wand', 'lucky_crown',
  ];

  /// Test-preview label shown wherever the simulated working runs.
  static const String testLabel =
      'Test preview — live service not connected. No coins deducted or won.';

  /// Fair-randomized disclaimer (wording from client video; final
  /// legal wording pending client confirmation).
  static const String disclaimer =
      'Lucky gifts are based on a fair randomized mechanism with '
      'independent and unpredictable results. Participation is voluntary.';

  /// Jackpot pool figure shown in the client video (~2.91M rising).
  /// Sample/test figure only until pool rules are confirmed.
  static const int samplePoolCoins = 2913934;
  static const String poolHeadline = 'TOP to get 1000 times';

  /// PLACEHOLDER test-preview odds: multiplier -> chance per gift.
  /// Pending Ali confirmation; generous so the preview can be seen
  /// working. Real odds must come from the client + backend.
  static const List<(int, double)> placeholderOdds = [
    (1000, 0.001),
    (250, 0.005),
    (100, 0.02),
    (20, 0.10),
  ];

  /// Combo stays alive while sends keep coming inside this window.
  static const Duration comboWindow = Duration(seconds: 8);

  /// Roll one gift. Returns the multiplier won, or null for no win.
  static int? rollMultiplier(Random random) {
    final roll = random.nextDouble();
    var cumulative = 0.0;
    for (final (multiplier, chance) in placeholderOdds) {
      cumulative += chance;
      if (roll < cumulative) return multiplier;
    }
    return null;
  }

  /// Win-back coins for one gift: full price x multiplier (video maths).
  static int winBackCoins(int price, int multiplier) => price * multiplier;

  /// Congrats line exactly as in the client video.
  static String congratsText(String giftName, int multiplier, int price) =>
      'Congrats! send lucky gift $giftName win ${multiplier}x times back '
      '${winBackCoins(price, multiplier)} coins';

  /// Golden top banner line exactly as in the client video.
  static String bannerText(String senderName, String giftName, int multiplier) =>
      '$senderName send lucky gift $giftName won a ${multiplier}X times bonus';
}

/// Combo counter: repeated sends inside [LuckyGifts.comboWindow]
/// stack the counter (video: x1, x5, x17 ... x595); after the window
/// expires the next send starts again from its own quantity.
class LuckyCombo {
  int count = 0;
  DateTime? _lastSend;

  int add(int quantity, DateTime now) {
    if (_lastSend == null ||
        now.difference(_lastSend!) > LuckyGifts.comboWindow) {
      count = 0;
    }
    count += quantity;
    _lastSend = now;
    return count;
  }

  bool isAlive(DateTime now) =>
      _lastSend != null &&
      now.difference(_lastSend!) <= LuckyGifts.comboWindow;
}

/// Result of one test-preview Lucky send (quantity gifts rolled).
class LuckySendResult {
  final String giftId;
  final String giftName;
  final String giftAsset;
  final int price;
  final int quantity;
  final int comboCount;

  /// Multipliers won across the quantity, best first.
  final List<int> wins;
  const LuckySendResult({
    required this.giftId,
    required this.giftName,
    required this.giftAsset,
    required this.price,
    required this.quantity,
    required this.comboCount,
    required this.wins,
  });

  int? get bestMultiplier => wins.isEmpty ? null : wins.first;
  int get totalWinBack =>
      wins.fold(0, (sum, m) => sum + LuckyGifts.winBackCoins(price, m));

  static LuckySendResult simulate({
    required String giftId,
    required String giftName,
    required String giftAsset,
    required int price,
    required int quantity,
    required int comboCount,
    Random? random,
  }) {
    final rng = random ?? Random();
    final wins = <int>[
      for (var i = 0; i < quantity; i++)
        if (LuckyGifts.rollMultiplier(rng) case final m?) m,
    ]..sort((a, b) => b.compareTo(a));
    return LuckySendResult(
      giftId: giftId,
      giftName: giftName,
      giftAsset: giftAsset,
      price: price,
      quantity: quantity,
      comboCount: comboCount,
      wins: wins,
    );
  }
}
