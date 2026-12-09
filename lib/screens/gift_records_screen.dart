import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Gift Records (Hoby-style, v1.6.0) — sent and received gift history.
class GiftRecordsScreen extends StatefulWidget {
  const GiftRecordsScreen({super.key});
  @override
  State<GiftRecordsScreen> createState() => _GiftRecordsScreenState();
}

class _GiftRecordsScreenState extends State<GiftRecordsScreen> {
  int _tab = 0; // 0 All, 1 Sent, 2 Received

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final records = state.giftRecords.where((r) => _tab == 0 || (_tab == 1 ? r.sent : !r.sent)).toList();
    return GradientScaffold(
      title: 'Gift Records',
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(children: [
            _tabChip(0, 'All'),
            const SizedBox(width: 8),
            _tabChip(1, 'Sent'),
            const SizedBox(width: 8),
            _tabChip(2, 'Received'),
          ]),
        ),
        Expanded(
          child: records.isEmpty
              ? const Center(child: Text('No gift records yet', style: TextStyle(color: AppColors.textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: records.length,
                  itemBuilder: (_, i) {
                    final r = records[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: GlossyIcon(icon: r.sent ? Icons.outgoing_mail : Icons.move_to_inbox, size: 42, gradient: r.sent ? AppColors.pinkGradient : AppColors.blueGradient),
                        title: Text('${r.sent ? 'Sent' : 'Received'} ${r.giftName}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text('${r.sent ? 'To' : 'From'} ${r.otherParty} · ${r.time.day}/${r.time.month}/${r.time.year}'),
                        trailing: Text('${r.sent ? '-' : '+'}${fmtMoney(r.coins)}', style: TextStyle(fontWeight: FontWeight.w800, color: r.sent ? AppColors.danger : AppColors.success)),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }

  Widget _tabChip(int index, String label) {
    final selected = _tab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.pinkGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: selected ? Colors.white : AppColors.textDark)),
        ),
      ),
    );
  }
}
