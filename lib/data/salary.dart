/// Client-confirmed Salary Sheet (received 2026-12-04).
///
/// Rules from the client's official sheet:
/// - Exchange (PKR) = 20% of the target — the points a host earns.
/// - Total salary pool = 0.5% of the target value, paid in USD at 280 PKR.
/// - Split: Host 90% / Agent (agency) 10%.
/// Coin Sheet rate: 100 coins = 1 PKR, so a target in PKR equals
/// target x 100 in gift coins.
class SalaryTier {
  final int targetPkr;
  const SalaryTier(this.targetPkr);

  int get exchangePkr => (targetPkr * 0.20).round();
  int get targetCoins => targetPkr * 100;
  double get totalUsd => targetPkr * 0.005 / 280;
  double get hostUsd => totalUsd * 0.90;
  double get agentUsd => totalUsd * 0.10;
}

const salaryTargetsPkr = <int>[
  200000, 400000, 600000, 800000, 1000000,
  1500000, 2000000, 2500000, 3000000, 3500000,
  10000000, 20000000, 30000000, 40000000, 50000000,
  60000000, 70000000, 80000000, 90000000, 100000000,
];

final List<SalaryTier> salaryTiers = salaryTargetsPkr.map(SalaryTier.new).toList();

/// PKR value of a gift-coin amount (100 coins = 1 PKR).
double pkrFromCoins(int coins) => coins / 100.0;

/// Salary pool (USD) for any monthly gift value in PKR.
double salaryTotalUsdFor(double pkrValue) => pkrValue * 0.005 / 280;
double hostSalaryUsdFor(double pkrValue) => salaryTotalUsdFor(pkrValue) * 0.90;
double agentSalaryUsdFor(double pkrValue) => salaryTotalUsdFor(pkrValue) * 0.10;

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
