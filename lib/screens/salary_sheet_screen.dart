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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.goldBorder, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.pink),
            headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
            dataTextStyle: const TextStyle(fontSize: 12, color: AppColors.textDark),
            columnSpacing: 16,
            columns: [
              const DataColumn(label: Text('No.')),
              const DataColumn(label: Text('Target (PKR)')),
              const DataColumn(label: Text('Exchange (PKR)')),
              const DataColumn(label: Text('Exchange (USD)')),
              DataColumn(label: Text(hostOnly ? 'Host Salary' : 'Host Salary (USD)')),
              if (!hostOnly) const DataColumn(label: Text('Agent Salary & Commission (USD)')),
              if (!hostOnly) const DataColumn(label: Text('Total Salary (USD)')),
            ],
            rows: [
              for (var i = 0; i < salaryTiers.length; i++)
                DataRow(cells: [
                  DataCell(Text('${i + 1}')),
                  DataCell(Text(fmtPkr(salaryTiers[i].targetPkr))),
                  DataCell(Text(fmtPkr(salaryTiers[i].exchangePkr))),
                  DataCell(Text(fmtUsd(salaryTiers[i].exchangeUsd))),
                  DataCell(Text(fmtUsd(salaryTiers[i].hostUsd),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark))),
                  if (!hostOnly) DataCell(Text(fmtUsd(salaryTiers[i].agentUsd))),
                  if (!hostOnly)
                    DataCell(Text(fmtUsd(salaryTiers[i].totalUsd),
                        style: const TextStyle(fontWeight: FontWeight.w800))),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}
