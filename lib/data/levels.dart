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
  return List<int>.unmodifiable(t);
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

/// Both directions use the same cumulative thresholds (25 December, note 47).
int charmLevelForReceiving(int totalReceived) =>
    wealthLevelForSending(totalReceived);

class LevelLabelStyle {
  final Color label; // main label colour
  final Color light; // light background tint
  const LevelLabelStyle(this.label, this.light);
}

const wealthLabelStyles = <LevelLabelStyle>[
  LevelLabelStyle(Color(0xFF128ABF), Color(0xFF98CFE7)),
  LevelLabelStyle(Color(0xFF4C77E4), Color(0xFFACC0F3)),
  LevelLabelStyle(Color(0xFF9759D4), Color(0xFFCCADEA)),
  LevelLabelStyle(Color(0xFFC73882), Color(0xFFE39DC2)),
  LevelLabelStyle(Color(0xFF995E02), Color(0xFFD1A259)),
  LevelLabelStyle(Color(0xFF037446), Color(0xFF5EB28F)),
  LevelLabelStyle(Color(0xFFB02B37), Color(0xFFD97F88)),
  LevelLabelStyle(Color(0xFF1E54A7), Color(0xFF6E91C6)),
  LevelLabelStyle(Color(0xFF881D7C), Color(0xFFB46CAC)),
  LevelLabelStyle(Color(0xFF742F07), Color(0xFFB26537)),
];
const charmLabelStyles = <LevelLabelStyle>[
  LevelLabelStyle(Color(0xFFFFD2E2), Color(0xFFFFFAFC)),
  LevelLabelStyle(Color(0xFFFED371), Color(0xFFFFF8E6)),
  LevelLabelStyle(Color(0xFFDBCBFF), Color(0xFFF7F4FF)),
  LevelLabelStyle(Color(0xFFFAC0B6), Color(0xFFFEF0ED)),
  LevelLabelStyle(Color(0xFFFDB2D5), Color(0xFFFEEBF4)),
  LevelLabelStyle(Color(0xFFEDBB4B), Color(0xFFFAECCB)),
  LevelLabelStyle(Color(0xFF81CBA7), Color(0xFFD7F0E4)),
  LevelLabelStyle(Color(0xFF7FBBEB), Color(0xFFD6EAF9)),
  LevelLabelStyle(Color(0xFFDD96DF), Color(0xFFF4DDF5)),
  LevelLabelStyle(Color(0xFFEE8E69), Color(0xFFFFD9CA)),
];
LevelLabelStyle labelStyleFor({required bool wealth, required int level}) {
  final idx = ((level - 1) ~/ 10).clamp(0, 9);
  return wealth ? wealthLabelStyles[idx] : charmLabelStyles[idx];
}
