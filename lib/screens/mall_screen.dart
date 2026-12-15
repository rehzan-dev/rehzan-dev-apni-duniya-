import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'wallet_screen.dart';
import 'my_pocket_screen.dart';

/// Mall (demo §6.5): 6 categories x 6 items, every item 7 days,
/// Send / Purchase with real coin balance + ledger.
class MallScreen extends StatefulWidget {
  const MallScreen({super.key});
  @override
  State<MallScreen> createState() => _MallScreenState();
}

class _MallScreenState extends State<MallScreen> {
  int _cat = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final category = mallCatalog[_cat];
    return GradientScaffold(
      title: 'Mall',
      actions: [
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(16)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 22, fallback: Icons.monetization_on),
              const SizedBox(width: 4),
              Text(fmtMoney(state.coins), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.deepPurple)),
              const Icon(Icons.add, size: 15, color: AppColors.deepPurple),
            ]),
          ),
        ),
      ],
      body: Column(children: [
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text('Buy • Send • Use', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        ),
        // v1.8.0 — My Pocket button BEFORE the Frames category: the
        // user's owned frames / entry effects / sound room cards
        // (free rewards + purchases) live here.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
          child: SizedBox(
            width: double.infinity,
            child: GoldButton(
              label: 'My Pocket (${state.ownedMallItems.length + state.myPocket.length + state.nobilityBackpack.length})',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyPocketScreen())),
            ),
          ),
        ),
        // Category tabs
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: mallCatalog.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = mallCatalog[i];
              final selected = i == _cat;
              return InkWell(
                onTap: () => setState(() => _cat = i),
                child: Container(
                  width: 86,
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.pinkGradient : null,
                    color: selected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: selected ? Colors.transparent : AppColors.purple.withValues(alpha: 0.2)),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(c.icon, color: selected ? Colors.white : AppColors.purple, size: 24),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 78,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(c.name, maxLines: 1, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: selected ? Colors.white : AppColors.textDark)),
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            Icon(category.icon, color: AppColors.purple, size: 22),
            const SizedBox(width: 8),
            Text(category.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.purple)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.purple.withValues(alpha: 0.2))),
              child: Text('Total ${mallCatalog.fold(0, (s, c) => s + c.items.length)} Items', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.82),
            itemCount: category.items.length,
            itemBuilder: (_, i) => _itemCard(context, state, category, category.items[i], i),
          ),
        ),
      ]),
    );
  }

  // Medium-tone preview gradients — the white gift icon stays readable.
  static const _previewGradients = <LinearGradient>[
    AppColors.pinkGradient, AppColors.blueGradient, _violetGradient,
    AppColors.pinkGradient, AppColors.blueGradient, _violetGradient,
  ];
  static const _violetGradient = LinearGradient(colors: [Color(0xFFBF94FF), Color(0xFF7F8DF5)]);

  Widget _itemCard(BuildContext context, AppState state, MallCategory category, MallItem item, int index) {
    final gradient = _previewGradients[index % _previewGradients.length];
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.purple.withValues(alpha: 0.15))),
      child: Column(children: [
        Expanded(
          child: Stack(children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(gradient: gradient, borderRadius: const BorderRadius.vertical(top: Radius.circular(18))),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5)),
                  child: Icon(item.icon, color: Colors.white, size: 44),
                ),
              ),
            ),
            Positioned(
              top: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(10)),
                child: const Text('7 Days', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(children: [
            Text(item.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 22, fallback: Icons.monetization_on),
              const SizedBox(width: 4),
              Text(fmtMoney(item.price), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _smallButton('Send', AppColors.skyBlue, () => _send(context, category, item))),
              const SizedBox(width: 8),
              Expanded(child: _smallButton('Purchase', AppColors.goldDark, () => _purchase(context, state, category, item))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _smallButton(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
      ),
    );
  }

  void _purchase(BuildContext context, AppState state, MallCategory category, MallItem item) {
    // v1.8.0 — a purchase lands in My Pocket so the user can see it.
    final err = state.buyMallItem(category.name, item.name, item.price);
    showToast(context, err ?? '${item.name} purchased for ${fmtMoney(item.price)} coins (7 days) — added to My Pocket');
  }

  void _send(BuildContext context, MallCategory category, MallItem item) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Send ${category.name}'),
      content: Text('Choose a friend in the app to send "${item.name}" (${fmtMoney(item.price)} coins, 7 days).'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ));
  }
}
