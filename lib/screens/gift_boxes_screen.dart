import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Gift & Reward page (demo §3.6): five gift boxes, each opening a prize
/// page with Lv1–Lv5 tabs and 7 prize boxes (5 Days each). The demo keeps
/// the prize boxes empty on purpose — its own Urdu note says so.
class GiftBoxesScreen extends StatelessWidget {
  const GiftBoxesScreen({super.key});

  // Light pastel box gradients (v1.3.0) — dark text on them.
  static const _boxes = <(String, IconData, List<Color>)>[
    ('Gift One', Icons.card_giftcard, [Color(0xFFEDE1FA), Color(0xFFD5B8F5)]),
    ('Gift Two', Icons.card_giftcard, [Color(0xFFF8BBD0), Color(0xFFF48FB1)]),
    ('Gift Three', Icons.diamond, [Color(0xFFDCEEFF), Color(0xFF9ED2F5)]),
    ('Gift Four', Icons.card_giftcard, [Color(0xFFDCEDC8), Color(0xFFAED581)]),
    ('Gift Five', Icons.workspace_premium, [Color(0xFFFFF2DF), Color(0xFFF6D58A)]),
  ];

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Gift & Reward',
      actions: [
        TextButton(
          onPressed: () => showToast(context, 'My Pocket — your purchased gift boxes will appear here'),
          child: const Text('My Pocket', style: TextStyle(color: AppColors.goldDark, fontWeight: FontWeight.w700)),
        ),
      ],
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Apni Duniya — Gift • Coins • Rewards', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 6),
        const Text('Choose Your Gift', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 14),
        ..._boxes.map((b) => InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _PrizeScreen(name: b.$1, icon: b.$2, colors: b.$3))),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(gradient: LinearGradient(colors: b.$3), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                child: Row(children: [
                  GlossyIcon(icon: b.$2, size: 52, gradient: AppColors.goldGradient, color: AppColors.deepPurple),
                  const SizedBox(width: 14),
                  Expanded(child: Text(b.$1, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w900, fontSize: 19))),
                  const Text('Tap to open', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  const Icon(Icons.auto_awesome, color: AppColors.goldDark, size: 18),
                ]),
              ),
            )),
      ]),
    );
  }
}

class _PrizeScreen extends StatefulWidget {
  final String name;
  final IconData icon;
  final List<Color> colors;
  const _PrizeScreen({required this.name, required this.icon, required this.colors});
  @override
  State<_PrizeScreen> createState() => _PrizeScreenState();
}

class _PrizeScreenState extends State<_PrizeScreen> {
  int _level = 1;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: '${widget.name} — Prize',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Level tabs
        Row(children: [1, 2, 3, 4, 5].map((l) {
          final selected = _level == l;
          return Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: () => setState(() => _level = l),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(gradient: selected ? AppColors.pinkGradient : null, color: selected ? null : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.purple.withValues(alpha: 0.2))),
                child: Text('Lv$l', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.textDark)),
              ),
            ),
          ));
        }).toList()),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.15),
          itemCount: 7,
          itemBuilder: (_, i) => InkWell(
            onTap: () => _openBox(context),
            child: Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: widget.colors), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(widget.icon, color: AppColors.deepPurple, size: 34),
                const SizedBox(height: 6),
                Text('Prize Box ${i + 1}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800)),
                const Text('5 Days', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // The demo's own note (kept as-is): boxes stay empty until the
        // client adds gifts / coins / prizes.
        const Text('یہ خانے ابھی خالی رکھے گئے ہیں — بعد میں ان میں Gifts، Coins اور Prize شامل کیے جائیں گے۔',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.6)),
        const Text('(These boxes are empty for now — Gifts, Coins and Prizes will be added later.)',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
    );
  }

  void _openBox(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(widget.name),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.5, end: 1.15),
          duration: const Duration(milliseconds: 700),
          builder: (_, scale, __) => Transform.scale(scale: scale, child: GlossyIcon(icon: widget.icon, size: 84, gradient: LinearGradient(colors: widget.colors))),
        ),
        const SizedBox(height: 12),
        const Text('گفٹ کھولیں اور کوائنز کی اینیمیشن دیکھیں', textAlign: TextAlign.center, style: TextStyle(fontSize: 14)),
        const Text('(Open the gift and watch the coins animation)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ));
  }
}
