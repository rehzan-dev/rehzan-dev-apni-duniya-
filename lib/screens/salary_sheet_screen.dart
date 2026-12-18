import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/popups.dart';
import '../data/salary.dart';

/// Official Salary Sheet — client's NEW sheet (2026-12-13, v1.9.0),
/// 20 tiers with printed values verbatim. Visibility (client,
/// updated v2.0.0 req 21): agency owner sees the FULL sheet incl.
/// Agent Salary & Commission + Total Salary + sheet image; a host
/// sees No. | Target (PKR) | Exchange (PKR) | Exchange (USD) |
/// Host Salary — Exchange now shows to the host too, only the agent
/// columns stay agency-only.
class SalarySheetScreen extends StatelessWidget {
  final bool hostOnly;
  const SalarySheetScreen({super.key, this.hostOnly = false});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Salary Sheet',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Official sheet visual, exactly as the client sent it
        // (agency owner only — it contains agent data).
        if (!hostOnly) ...[
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.goldBorder, width: 2)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: const GeneratedImage(
                  asset: 'assets/generated/salary_sheet.webp',
                  width: double.infinity, height: 200, fallbackIcon: Icons.receipt_long),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(16)),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.workspace_premium, color: AppColors.deepPurple, size: 20),
            SizedBox(width: 8),
            Text('1 USD = 280 PKR', style: TextStyle(color: AppColors.deepPurple, fontWeight: FontWeight.w900, fontSize: 15)),
          ]),
        ),
        const SizedBox(height: 10),
        Text(
          hostOnly
              ? 'Your complete host sheet: No., Target, Exchange (PKR), Exchange (USD) and Host Salary for every tier. Salary is paid for the target you achieve.'
              : 'Exchange = 20% of target · Host Salary + Agent Salary & Commission = Total Salary',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
        ),
        const SizedBox(height: 14),
        SalarySheetTable(hostOnly: hostOnly),
        const SizedBox(height: 12),
        const GoldCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(Icons.favorite, color: AppColors.pink),
            title: Text('Play · Earn · Grow'),
            subtitle: Text('Complete your monthly target to unlock your salary tier. Grow Together, Earn Together — Our Success, Our Pride.'),
          ),
        ),
      ]),
    );
  }
}

/// The salary table itself, shared with the Host Data Center (client:
/// "this complete sheet must be in Host Data Center", req 21).
/// Host columns exact order/headers: No. | Target (PKR) |
/// Exchange (PKR) | Exchange (USD) | Host Salary.
/// Agency view adds Agent Salary & Commission + Total Salary.
class SalarySheetTable extends StatelessWidget {
  final bool hostOnly;
  const SalarySheetTable({super.key, required this.hostOnly});

  // Point 32: flexible column widths — every column (incl. Host
  // Salary) fits the full table width, nothing cut, no sideways
  // scrolling. Cell text scales down instead of overflowing.
  static const _hostFlex = [7, 22, 22, 19, 19];
  static const _agencyFlex = [6, 19, 19, 16, 16, 20, 16];

  @override
  Widget build(BuildContext context) {
    final flex = hostOnly ? _hostFlex : _agencyFlex;
    final headers = [
      'No.',
      'Target (PKR)',
      'Exchange (PKR)',
      'Exchange (USD)',
      hostOnly ? 'Host Salary' : 'Host Salary (USD)',
      if (!hostOnly) 'Agent Salary & Commission (USD)',
      if (!hostOnly) 'Total Salary (USD)',
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.goldBorder, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: const BoxDecoration(gradient: AppColors.goldGradient),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var c = 0; c < headers.length; c++)
                  Expanded(
                    flex: flex[c],
                    child: Text(headers[c],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.deepPurple,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            height: 1.15)),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < salaryTiers.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
              decoration: BoxDecoration(
                color: i.isOdd ? AppColors.creamBg : Colors.white,
                border: const Border(bottom: BorderSide(color: Color(0xFFE8EAF6))),
              ),
              child: Row(children: [
                _cell(flex[0], '${i + 1}', bold: true),
                _cell(flex[1], fmtPkr(salaryTiers[i].targetPkr)),
                _cell(flex[2], fmtPkr(salaryTiers[i].exchangePkr)),
                _cell(flex[3], fmtUsd(salaryTiers[i].exchangeUsd)),
                _cell(flex[4], fmtUsd(salaryTiers[i].hostUsd),
                    bold: true, color: AppColors.goldDark),
                if (!hostOnly) _cell(flex[5], fmtUsd(salaryTiers[i].agentUsd)),
                if (!hostOnly)
                  _cell(flex[6], fmtUsd(salaryTiers[i].totalUsd), bold: true),
              ]),
            ),
        ]),
      ),
    );
  }

  Widget _cell(int flex, String value, {bool bold = false, Color? color}) {
    return Expanded(
      flex: flex,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(value,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: color ?? AppColors.textDark)),
      ),
    );
  }
}
