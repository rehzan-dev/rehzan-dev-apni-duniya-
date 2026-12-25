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
  LevelLabelStyle(Color(0xFF1386BD), Color(0xFF8DE8FF)),
  LevelLabelStyle(Color(0xFF175ACA), Color(0xFF499FFF)),
  LevelLabelStyle(Color(0xFF6726B9), Color(0xFFA764FF)),
  LevelLabelStyle(Color(0xFFAB176D), Color(0xFFEC469B)),
  LevelLabelStyle(Color(0xFF946000), Color(0xFFDEA12A)),
  LevelLabelStyle(Color(0xFF076240), Color(0xFF18AA6B)),
  LevelLabelStyle(Color(0xFFA11C2A), Color(0xFFE34947)),
  LevelLabelStyle(Color(0xFF142E85), Color(0xFF357AD7)),
  LevelLabelStyle(Color(0xFF650E62), Color(0xFFB32C9C)),
  LevelLabelStyle(Color(0xFF873708), Color(0xFFE27310)),
];
const charmLabelStyles = <LevelLabelStyle>[
  LevelLabelStyle(Color(0xFFFFA4C5), Color(0xFFFFF0F5)),
  LevelLabelStyle(Color(0xFFFFD471), Color(0xFFFFFBE1)),
  LevelLabelStyle(Color(0xFFB99AFF), Color(0xFFF8EEFF)),
  LevelLabelStyle(Color(0xFFF9ACA0), Color(0xFFFFF2ED)),
  LevelLabelStyle(Color(0xFFFB83BC), Color(0xFFFFE4F0)),
  LevelLabelStyle(Color(0xFFEDBB4B), Color(0xFFFFF6D9)),
  LevelLabelStyle(Color(0xFF84CFAA), Color(0xFFE5FFF5)),
  LevelLabelStyle(Color(0xFF81BDEE), Color(0xFFEAF6FF)),
  LevelLabelStyle(Color(0xFFD98BDC), Color(0xFFFFE4FF)),
  LevelLabelStyle(Color(0xFFFF9870), Color(0xFFFFE5CC)),
];
LevelLabelStyle labelStyleFor({required bool wealth, required int level}) {
  final idx = ((level - 1) ~/ 10).clamp(0, 9);
  return wealth ? wealthLabelStyles[idx] : charmLabelStyles[idx];
}
