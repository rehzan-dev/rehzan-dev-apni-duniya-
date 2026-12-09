import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Nobility / Aristocracy (Hoby-style, v1.6.0) — 5 levels, giftable
/// noble cards, backpack storage, renewal discount within 7 days of
/// expiry. Prices are DEMO values — the client has not confirmed them.
class NobilityScreen extends StatefulWidget {
  const NobilityScreen({super.key});
  @override
  State<NobilityScreen> createState() => _NobilityScreenState();
}

class _NobilityScreenState extends State<NobilityScreen> {
  bool _showSuccess = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    const levels = HobyData.nobilityLevels;
    return GradientScaffold(
      title: 'Nobility',
      // Hoby gold header (fix): the top bar is a gold gradient with
      // dark-brown text — the coral-red default header stays for the
      // other screens.
      headerGradient: AppColors.goldGradient,
      headerColor: AppColors.goldText,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Current nobility — Hoby aristocracy header: gold gradient
        // with dark-brown text (v1.6.0 restyle; was a dark purple card).
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.workspace_premium, color: AppColors.goldText, size: 28),
              const SizedBox(width: 10),
              Expanded(child: Text(
                state.hasActiveNobility ? 'You are ${levels[state.nobilityLevel - 1].name}' : 'Become a Noble',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.goldText),
              )),
            ]),
            const SizedBox(height: 6),
            Text(
              state.hasActiveNobility
                  ? 'Valid until ${state.nobilityExpiresAt!.day}/${state.nobilityExpiresAt!.month}/${state.nobilityExpiresAt!.year}${state.nobilityRenewalDiscount ? ' · Renewal discount available' : ''}'
                  : 'Five levels of aristocracy — badges, frames, entry effects and noble cards.',
              style: const TextStyle(color: AppColors.goldText, fontSize: 12.5),
            ),
            if (state.nobilityRenewalDiscount)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('Renewal discount: 20% off within 7 days after expiry.', style: TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        if (_showSuccess) ...[
          const Center(child: LottieAnim(asset: 'assets/animations/lottie/noble_buy_success.json', size: 130, repeat: false)),
          const SizedBox(height: 6),
        ],
        const Text('Choose Your Nobility', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 4),
        const Text('Prices are demo values — final prices to be confirmed by the client.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        const SizedBox(height: 10),
        ...levels.map((lv) {
          final owned = state.nobilityLevel == lv.level;
          final price = (state.nobilityRenewalDiscount && owned) ? (lv.priceCoins * 0.8).round() : lv.priceCoins;
          final gradient = [AppColors.chestGreenGradient, AppColors.blueGradient, AppColors.goldGradient, AppColors.chestPurpleGradient, AppColors.chestRedGoldGradient][lv.level - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  // Hoby aristocracy medal SVGA for this level (staged).
                  Stack(alignment: Alignment.center, children: [
                    SvgaAnim(asset: AnimCatalog.svgaNobleMedal(lv.level), size: 64, fallbackIcon: null),
                    GlossyIcon(icon: Icons.workspace_premium, size: 48, gradient: gradient, color: lv.level == 3 ? AppColors.deepPurple : Colors.white),
                  ]),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('Lv${lv.level} · ${lv.name}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      if (owned) ...[
                        const SizedBox(width: 6),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(8)),
                            child: const Text('ACTIVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    Row(children: [const Icon(Icons.monetization_on, color: AppColors.goldDark, size: 16), Text(' ${fmtMoney(price)} coins', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark))]),
                  ])),
                ]),
                const SizedBox(height: 8),
                ...lv.perks.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(children: [const Icon(Icons.check_circle, color: AppColors.success, size: 15), const SizedBox(width: 6), Expanded(child: Text(p, style: const TextStyle(fontSize: 12.5)))]),
                    )),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: GoldButton(label: owned ? 'Renew' : 'Buy Now', compact: true, onPressed: () {
                    final err = state.buyNobilityLevel(lv.level);
                    if (err != null) {
                      showToast(context, err);
                    } else {
                      setState(() => _showSuccess = true);
                      showToast(context, '${lv.name} activated for 30 days');
                    }
                  })),
                  const SizedBox(width: 10),
                  Expanded(child: GoldButton(label: 'Gift Card', compact: true, onPressed: () => _giftDialog(context, state, lv.level, lv.name, lv.priceCoins))),
                ]),
              ]),
            ),
          );
        }),
        const SizedBox(height: 6),
        const Text('My Backpack — noble cards', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        if (state.nobilityBackpack.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(18), child: Center(child: Text('No noble cards yet — gifted cards appear here.', style: TextStyle(color: AppColors.textMuted)))))
        else
          ...state.nobilityBackpack.map((c) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(leading: const Icon(Icons.card_giftcard, color: AppColors.goldDark), title: Text(c, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
              )),
      ]),
    );
  }

  void _giftDialog(BuildContext context, AppState state, int level, String name, int price) {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Gift $name'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('$name card — ${fmtMoney(price)} coins. The card goes into the receiver\'s backpack.'),
        const SizedBox(height: 10),
        TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'User ID')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final id = ctrl.text.trim();
          Navigator.pop(ctx);
          if (id.isEmpty) {
            showToast(context, 'Please enter a User ID.');
            return;
          }
          final err = state.giftNobilityCard(level, id);
          showToast(context, err ?? 'Noble card gifted to User $id');
        }, child: const Text('Gift')),
      ],
    ));
  }
}
