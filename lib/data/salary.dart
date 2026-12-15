/// Client Salary Sheet — NEW sheet received 2026-12-13 (v1.9.0),
/// replacing the 2026-12-04 sheet. Values below are the PRINTED values
/// from the client's sheet image verbatim (20 tiers, Target PKR
/// 100,000 → 38,200,000; Exchange = 20% of target; 1 USD = 280 PKR).
/// Tiers 11–13 printed USD values do not follow the formula the other
/// tiers use — the printed sheet governs, so every column is stored
/// exactly as printed, never recomputed.
/// Coin Sheet rate: 100 coins = 1 PKR, so a target in PKR equals
/// target x 100 in gift coins.
class SalaryTier {
  final int targetPkr;
  final int exchangePkr;
  final double exchangeUsd;
  final double hostUsd;
  final double agentUsd;
  final double totalUsd;
  const SalaryTier(this.targetPkr, this.exchangePkr, this.exchangeUsd,
      this.hostUsd, this.agentUsd, this.totalUsd);

  int get targetCoins => targetPkr * 100;
}

/// The client's official 20-tier sheet, verbatim (2026-12-13).
const List<SalaryTier> salaryTiers = [
  SalaryTier(100000, 20000, 0.71, 1.43, 0.29, 1.72),
  SalaryTier(300000, 60000, 2.14, 4.29, 0.86, 5.15),
  SalaryTier(800000, 160000, 5.71, 11.43, 2.29, 13.72),
  SalaryTier(1400000, 280000, 10.00, 20.00, 4.00, 24.00),
  SalaryTier(2200000, 440000, 15.71, 31.43, 6.29, 37.72),
  SalaryTier(3200000, 640000, 22.86, 45.71, 9.14, 54.85),
  SalaryTier(4400000, 880000, 31.43, 62.86, 12.57, 75.43),
  SalaryTier(5800000, 1160000, 41.43, 82.86, 16.57, 99.43),
  SalaryTier(7400000, 1480000, 52.86, 105.71, 21.14, 126.85),
  SalaryTier(9200000, 1840000, 65.71, 131.43, 26.29, 157.72),
  SalaryTier(11000000, 2200000, 80.00, 160.00, 32.00, 192.00),
  SalaryTier(13000000, 2600000, 95.71, 191.43, 38.29, 229.72),
  SalaryTier(15000000, 3000000, 112.86, 225.71, 45.14, 270.85),
  SalaryTier(18400000, 3680000, 131.43, 262.86, 52.57, 315.43),
  SalaryTier(21400000, 4280000, 152.86, 305.71, 61.14, 366.85),
  SalaryTier(24200000, 4840000, 172.86, 345.71, 69.14, 414.85),
  SalaryTier(27400000, 5480000, 195.71, 391.43, 78.29, 469.72),
  SalaryTier(30400000, 6080000, 217.14, 434.29, 86.86, 521.15),
  SalaryTier(34400000, 6880000, 245.71, 491.43, 98.29, 589.72),
  SalaryTier(38200000, 7640000, 272.86, 545.71, 109.14, 654.85),
];

/// Highest tier whose target is met by [achievedPkr] (null = below
/// tier 1). Salary is paid for the target actually achieved
/// (client, 2026-12-13).
SalaryTier? salaryTierFor(double achievedPkr) {
  SalaryTier? best;
  for (final t in salaryTiers) {
    if (achievedPkr >= t.targetPkr) best = t;
  }
  return best;
}

/// PKR value of a gift-coin amount (100 coins = 1 PKR).
double pkrFromCoins(int coins) => coins / 100.0;

/// Salary (USD) for an achieved monthly gift value in PKR, from the
/// official sheet tier actually achieved (0 below tier 1).
double salaryTotalUsdFor(double pkrValue) => salaryTierFor(pkrValue)?.totalUsd ?? 0;
double hostSalaryUsdFor(double pkrValue) => salaryTierFor(pkrValue)?.hostUsd ?? 0;
double agentSalaryUsdFor(double pkrValue) => salaryTierFor(pkrValue)?.agentUsd ?? 0;

String fmtUsd(double v) => '\$${v.toStringAsFixed(2)}';
String fmtPkr(num v) {
  final s = v.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}
