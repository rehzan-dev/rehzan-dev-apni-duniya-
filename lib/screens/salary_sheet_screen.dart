import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../data/salary.dart';

/// Official Salary Sheet screen — the client's confirmed 20-tier table
/// (Target / Exchange / Agent Salary / Host Salary / Total Salary).
class SalarySheetScreen extends StatelessWidget {
  const SalarySheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Salary Sheet',
      body: ListView(padding: const EdgeInsets.all(16), children: [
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
        const Text('Exchange = 20% of target (points) · Salary pool = 0.5% of target · Host 90% / Agent 10%',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(gradient: AppColors.cardGlassGradient, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.4)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.pink),
              headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
              dataTextStyle: const TextStyle(fontSize: 12, color: AppColors.textDark),
              columnSpacing: 18,
              columns: const [
                DataColumn(label: Text('No.')),
                DataColumn(label: Text('Target (PKR)')),
                DataColumn(label: Text('Exchange (PKR)')),
                DataColumn(label: Text('Agent Salary (USD)')),
                DataColumn(label: Text('Host Salary (USD)')),
                DataColumn(label: Text('Total Salary (USD)')),
              ],
              rows: [
                for (var i = 0; i < salaryTiers.length; i++)
                  DataRow(cells: [
                    DataCell(Text('${i + 1}')),
                    DataCell(Text(fmtPkr(salaryTiers[i].targetPkr))),
                    DataCell(Text(fmtPkr(salaryTiers[i].exchangePkr))),
                    DataCell(Text(fmtUsd(salaryTiers[i].agentUsd))),
                    DataCell(Text(fmtUsd(salaryTiers[i].hostUsd))),
                    DataCell(Text(fmtUsd(salaryTiers[i].totalUsd), style: const TextStyle(fontWeight: FontWeight.w800))),
                  ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(child: ListTile(
          leading: Icon(Icons.favorite, color: AppColors.pink),
          title: Text('Play · Earn · Grow'),
          subtitle: Text('Complete your monthly target to unlock your salary tier. Salary is shared between the host (90%) and the agent (10%).'),
        )),
      ]),
    );
  }
}
