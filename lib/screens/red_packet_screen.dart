import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Lucky Bag (v1.8.0 — was "Red Packets"): cash-gift envelopes sent
/// in a room or chat. Demo logic: equal shares, claimed through the
/// ledger. The screen file keeps its old name; only the label changed.
class RedPacketScreen extends StatefulWidget {
  const RedPacketScreen({super.key});
  @override
  State<RedPacketScreen> createState() => _RedPacketScreenState();
}

class _RedPacketScreenState extends State<RedPacketScreen> {
  int _amount = 1000;
  int _receivers = 10;
  final _msgCtrl = TextEditingController(text: 'Good luck to everyone!');

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Lucky Bag',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.redeem, color: AppColors.goldDark, size: 26),
              SizedBox(width: 10),
              Expanded(child: Text('Send a Lucky Bag', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
              // Hoby red-packet effect (SVGA, staged).
              SvgaAnim(asset: AnimCatalog.svgaRedPacket, size: 32, fallbackIcon: Icons.redeem, fallbackColor: AppColors.goldDark),
            ]),
            const SizedBox(height: 4),
            const Text('Send coins to the room in a lucky bag — everyone grabs a share.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            const SizedBox(height: 12),
            const Text('Amount', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: HobyData.redPacketAmounts.map((a) {
              final selected = _amount == a;
              return InkWell(
                onTap: () => setState(() => _amount = a),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.pinkGradient : null,
                    color: selected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.6)),
                  ),
                  child: Text('${fmtMoney(a)} coins', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: selected ? Colors.white : AppColors.textDark)),
                ),
              );
            }).toList()),
            const SizedBox(height: 12),
            Row(children: [
              const Text('Receivers: ', style: TextStyle(fontWeight: FontWeight.w800)),
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: _receivers > 1 ? () => setState(() => _receivers--) : null),
              Text('$_receivers', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: _receivers < 50 ? () => setState(() => _receivers++) : null),
              const Spacer(),
              Text('Each gets ~${fmtMoney(_amount ~/ _receivers)} coins', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
            const SizedBox(height: 8),
            TextField(controller: _msgCtrl, decoration: const InputDecoration(labelText: 'Blessing message')),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: GoldButton(
                label: 'Send Lucky Bag · ${fmtMoney(_amount)} coins',
                onPressed: () {
                  final err = state.sendRedPacket(amount: _amount, receivers: _receivers, message: _msgCtrl.text.trim());
                  showToast(context, err ?? 'Lucky bag sent to the room!');
                },
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Lucky Bags in this room', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        if (state.redPackets.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('No lucky bags yet', style: TextStyle(color: AppColors.textMuted)))))
        else
          ...state.redPackets.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Row(children: [
                    const GlossyIcon(icon: Icons.redeem, size: 46, gradient: AppColors.chestRedGoldGradient),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${p.sender.name} sent a lucky bag', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      Text('${fmtMoney(p.amount)} coins · ${p.claimedCount}/${p.totalReceivers} claimed${p.message.isNotEmpty ? ' · "${p.message}"' : ''}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    ])),
                    GoldButton(
                      label: p.claimedByMe ? 'Claimed' : 'Grab',
                      compact: true,
                      onPressed: p.claimedByMe ? null : () {
                        final err = state.claimRedPacket(p.id);
                        showToast(context, err ?? 'You grabbed ${fmtMoney(p.amount ~/ p.totalReceivers)} coins!');
                      },
                    ),
                  ]),
                ),
              )),
      ]),
    );
  }
}
