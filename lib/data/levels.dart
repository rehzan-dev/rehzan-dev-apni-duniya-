import 'package:material_ui/material_ui.dart';

/// Official Sending (Wealth) level table — client 2026-12-21.
/// Cumulative coins sent required to reach each level:
/// L1 1 lakh ... L10 10 lakh (1M), L11 5M, +5M to L20 50M,
/// L21 60M, +10M to L50 350M, L51 370M, +20M to L100 1350M.
final List<int> sendingLevelThresholds = () {
  final t = <int>[0]; // index 0 unused; t[level] = coins to reach level
  for (var l = 1; l <= 100; l++) {
    if (l <= 10) {
      t.add(l * 100000);
    } else if (l <= 20) {
      t.add((l - 10) * 5000000);
    } else if (l <= 50) {
      t.add(50000000 + (l - 20) * 10000000);
    } else {
      t.add(350000000 + (l - 50) * 20000000);
    }
  }
  return t;
}();

/// Wealth level from real total coins sent. Client table semantics:
/// reaching 1,00,000 sent = Level 1. Below that the user is Level 0
/// (in progress toward Lv.1) — shown as Lv.0 everywhere (Me badge,
/// Level page) so all screens agree. At exactly 1,00,000 = Lv.1,
/// next is Lv.2 at 2,00,000.
int wealthLevelForSending(int totalSent) {
  var level = 0;
  for (var l = 1; l <= 100; l++) {
    if (totalSent >= sendingLevelThresholds[l]) level = l;
  }
  return level;
}

/// Next threshold above [totalSent] (null at max).
int? nextSendingThreshold(int totalSent) {
  for (var l = 1; l <= 100; l++) {
    if (totalSent < sendingLevelThresholds[l]) {
      return sendingLevelThresholds[l];
    }
  }
  return null;
}

/// Charm/Receiving: client has not sent an official receiving table
/// yet, so this sample constant stays (labelled on screen). Level =
/// whole multiples received; below the first multiple = Level 0,
/// same semantics as Wealth so badge/page/progress always agree.
const charmCoinsPerLevel = 53988;

int charmLevelForReceiving(int totalReceived) {
  final level = totalReceived ~/ charmCoinsPerLevel;
  return level > 100 ? 100 : level;
}

/// Decade label colours from the client's label images (2026-12-21).
/// Wealth = diamond labels; Charm = heart labels, LIGHT colours and
/// the heart in the same colour as the label (client instruction).
class LevelLabelStyle {
  final Color label; // main label colour
  final Color light; // light background tint
  const LevelLabelStyle(this.label, this.light);
}

const wealthLabelStyles = <LevelLabelStyle>[
  LevelLabelStyle(Color(0xFF29B6F6), Color(0xFFE1F5FE)), // 1-10 light blue
  LevelLabelStyle(Color(0xFF1E88E5), Color(0xFFE3F2FD)), // 11-20 blue
  LevelLabelStyle(Color(0xFF8E24AA), Color(0xFFF3E5F5)), // 21-30 purple
  LevelLabelStyle(Color(0xFFEC407A), Color(0xFFFCE4EC)), // 31-40 pink
  LevelLabelStyle(Color(0xFFFFB300), Color(0xFFFFF8E1)), // 41-50 gold
  LevelLabelStyle(Color(0xFF43A047), Color(0xFFE8F5E9)), // 51-60 green
  LevelLabelStyle(Color(0xFFE53935), Color(0xFFFFEBEE)), // 61-70 red
  LevelLabelStyle(Color(0xFF1E88E5), Color(0xFFE3F2FD)), // 71-80 blue
  LevelLabelStyle(Color(0xFFEC407A), Color(0xFFFCE4EC)), // 81-90 pink
  LevelLabelStyle(Color(0xFFFF8F00), Color(0xFFFFF3E0)), // 91-100 gold
];

const charmLabelStyles = <LevelLabelStyle>[
  LevelLabelStyle(Color(0xFFF48FB1), Color(0xFFFFF0F5)), // 1-10 light pink
  LevelLabelStyle(Color(0xFFFFD54F), Color(0xFFFFFBEB)), // 11-20 light gold
  LevelLabelStyle(Color(0xFFBA68C8), Color(0xFFF8F0FA)), // 21-30 light purple
  LevelLabelStyle(Color(0xFFBCAAA4), Color(0xFFFAF5F2)), // 31-40 light brown
  LevelLabelStyle(Color(0xFFF48FB1), Color(0xFFFFF0F5)), // 41-50 light pink
  LevelLabelStyle(Color(0xFFFFD54F), Color(0xFFFFFBEB)), // 51-60 light gold
  LevelLabelStyle(Color(0xFFBA68C8), Color(0xFFF8F0FA)), // 61-70 light purple
  LevelLabelStyle(Color(0xFF64B5F6), Color(0xFFEFF7FE)), // 71-80 light blue
  LevelLabelStyle(Color(0xFF64B5F6), Color(0xFFEFF7FE)), // 81-90 light blue
  LevelLabelStyle(Color(0xFFF06292), Color(0xFFFFF0F5)), // 91-100 light pink-red
];

LevelLabelStyle labelStyleFor({required bool wealth, required int level}) {
  final idx = ((level - 1) ~/ 10).clamp(0, 9);
  return wealth ? wealthLabelStyles[idx] : charmLabelStyles[idx];
}
