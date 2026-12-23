import 'event_detail_screen.dart';
import '../widgets/regal_motion.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'wallet_screen.dart';
import 'my_pocket_screen.dart';

/// Mall — CLIENT OFFICIAL catalog (2026-12-21 sheets + voice notes):
/// Frame / Entry / Entry Effect / Message Card / Profile Card /
/// Mic Sound Wave, each Normal / Premium / Super at the exact coin
/// prices on the client's sheets, artwork cropped from those sheets.
/// Purchase = pay coins, item into My Pocket (7 days). Send = pay
/// coins, send to another ID. Real deduction + ledger + notification;
/// insufficient balance deducts nothing and says so honestly.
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
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const WalletScreen())),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.goldDeep)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const AssetIcon(
                  asset: 'assets/generated/icon_coins.webp',
                  size: 22,
                  fallback: Icons.monetization_on),
              const SizedBox(width: 4),
              Text(fmtMoney(state.coins),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: AppColors.deepPurple)),
              const Icon(Icons.add, size: 15, color: AppColors.deepPurple),
            ]),
          ),
        ),
      ],
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
          child: SizedBox(
            width: double.infinity,
            child: GoldButton(
              label:
                  'My Pocket (${state.activeOwnedItems.length + state.myPocket.length + state.nobilityBackpack.length})',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MyPocketScreen())),
            ),
          ),
        ),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
            itemCount: mallCatalog.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = mallCatalog[i];
              final selected = i == _cat;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _cat = i),
                child: Container(
                  width: 104,
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.goldGradient : null,
                    color: selected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color:
                            selected ? AppColors.goldDeep : AppColors.goldBorder,
                        width: selected ? 2.2 : 1.6),
                  ),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GlossyIcon(
                            icon: c.icon,
                            size: 38,
                            gradient: AppColors.goldGradient,
                            color: AppColors.goldText),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 98,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(c.name,
                                maxLines: 1,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                    color: selected
                                        ? AppColors.goldText
                                        : AppColors.textDark)),
                          ),
                        ),
                      ]),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            children: [
              TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const EventCollection())), icon:const Icon(Icons.workspace_premium), label:const Text('Event rewards')),
              for (final tier in ['Normal', 'Premium', 'Super']) ...[
                _tierHeader(category.name, tier),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.82),
                  itemCount:
                      category.items.where((i) => i.tier == tier).length,
                  itemBuilder: (_, i) {
                    final items =
                        category.items.where((x) => x.tier == tier).toList();
                    return _itemCard(context, state, category, items[i]);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  Widget _tierHeader(String category, String tier) {
    final icon = tier == 'Super'
        ? Icons.diamond
        : tier == 'Premium'
            ? Icons.workspace_premium
            : Icons.star;
    return Row(children: [
      const Expanded(child: Divider(color: AppColors.goldBorder, thickness: 2)),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.goldBorder, width: 1.8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 17, color: AppColors.goldDeep),
          const SizedBox(width: 6),
          Text('$tier $category',
              style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14.5,
                  color: Color(0xFF880E4F))),
          const SizedBox(width: 6),
          Icon(icon, size: 17, color: AppColors.goldDeep),
        ]),
      ),
      const Expanded(child: Divider(color: AppColors.goldBorder, thickness: 2)),
    ]);
  }

  Widget _itemCard(BuildContext context, AppState state,
      MallCategory category, MallItem item) {
    final owned = state.activeOwnedItems
        .any((o) => o.name == item.name && o.category == category.name);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: AppColors.goldCardBorder(),
        boxShadow: [
          BoxShadow(
              color: AppColors.goldBorder.withValues(alpha: 0.2),
              blurRadius: 7,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(children: [
        Expanded(
          child: Stack(children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                // Entry Effect / Message Card art is a wide banner:
                // contain on dark golden fill so the full banner
                // shows (cover zoomed it into fragments). Other
                // categories keep cover. Golden placeholder while
                // loading so cards never look blank white.
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF2A1A05), Color(0xFF171006)],
                    ),
                  ),
                  child: ArtButton(item.name,item.asset,kind:category.name,child:Image.asset(item.asset,
                    fit: (category.name == 'Entry Effect' ||
                            category.name == 'Message Card')
                        ? BoxFit.contain
                        : BoxFit.cover,
                    frameBuilder: goldenFrameBuilder,
                    errorBuilder: (_, __, ___) => Container(
                        decoration: const BoxDecoration(
                            gradient: AppColors.violetGradient),
                        child: Center(
                            child: GlossyIcon(
                                icon: item.icon,
                                size: 64,
                                gradient: AppColors.goldGradient,
                                color: AppColors.goldText)))))),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.goldDeep)),
                child: const Text('7 Days',
                    style: TextStyle(
                        color: AppColors.goldText,
                        fontSize: 10,
                        fontWeight: FontWeight.w900)),
              ),
            ),
            if (owned)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white)),
                  child: const Text('Owned',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900)),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(children: [
            Text(item.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const AssetIcon(
                  asset: 'assets/generated/icon_coins.webp',
                  size: 22,
                  fallback: Icons.monetization_on),
              const SizedBox(width: 4),
              Text('${fmtMoney(item.price)} Coins',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: AppColors.goldDark)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _smallButton('Send', const Color(0xFFFFC107),
                      Colors.black, Icons.send,
                      () => _send(context, state, category, item))),
              const SizedBox(width: 8),
              Expanded(
                  child: _smallButton('Purchase', const Color(0xFFD81B9A),
                      Colors.white, Icons.shopping_cart,
                      () => _purchase(context, state, category, item))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _smallButton(String label, Color bg, Color fg, IconData icon,
      VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.goldBorder, width: 1.2)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (MediaQuery.sizeOf(context).width >= 360) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label,
              style: TextStyle(
                  color: fg, fontWeight: FontWeight.w900, fontSize: 12)))) ,
        ]),
      ),
    );
  }

  void _purchase(BuildContext context, AppState state, MallCategory category,
      MallItem item) {
    final err = state.spendCoins(item.price, 'Mall purchase: ${item.name}',
        type: LedgerType.purchase);
    if (err != null) {
 if(err==AppState.pending){showToast(context,err);return;}
      _insufficient(context, state, item);
      return;
    }
    state.grantPocketItem(
        name: item.name, category: category.name, days: 7, asset: item.asset);
    showToast(context,
        '${item.name} purchased for ${fmtMoney(item.price)} coins (7 days) — added to My Pocket');
  }

  void _insufficient(BuildContext context, AppState state, MallItem item) {
    final short = item.price - state.coins;
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side:
                      const BorderSide(color: AppColors.goldBorder, width: 2)),
              title: const Text('Not enough coins',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              content: Text(
                  '${item.name} costs ${fmtMoney(item.price)} coins. '
                  'Your balance is ${fmtMoney(state.coins)} coins — '
                  'you need ${fmtMoney(short)} more coins. '
                  'Nothing was deducted.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                GoldPillButton(
                    label: 'Recharge',
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const WalletScreen()));
                    }),
              ],
            ));
  }

  void _send(BuildContext context, AppState state, MallCategory category,
      MallItem item) {
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: AppColors.goldCardBorder(width: 2.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Send ${item.name}',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(
              '${fmtMoney(item.price)} coins · 7 days · choose a friend or enter ID',
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldDark)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'User ID', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 8),
            GoldPillButton(
                label: 'Send',
                onPressed: () {
                  final id = ctrl.text.trim();
                  if (id.isEmpty) {
                    showToast(context, 'Please enter a User ID.');
                    return;
                  }
                  Navigator.pop(ctx);
                  _confirmSend(context, state, category, item, 'User $id', id);
                }),
          ]),
          const SizedBox(height: 12),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: state.users
                  .where((u) => u.id != state.currentUser?.id)
                  .map((u) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GoldCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          onTap: () {
                            Navigator.pop(ctx);
                            _confirmSend(
                                context, state, category, item, u.name, u.id);
                          },
                          child: Row(children: [
                            UserAvatar(user: u, size: 40),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(u.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800))),
                            Text('ID ${u.id}',
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 12)),
                          ]),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ]),
      ),
    );
  }

  void _confirmSend(BuildContext context, AppState state,
      MallCategory category, MallItem item, String toName, String toId) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side:
                      const BorderSide(color: AppColors.goldBorder, width: 2)),
              title: Text('Send ${category.name}'),
              content: Text(
                  'Send "${item.name}" to $toName (ID $toId) for '
                  '${fmtMoney(item.price)} coins (7 days)?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                GoldPillButton(
                    label: 'Send',
                    onPressed: () {
                      Navigator.pop(ctx);
                      final err = state.sendMallItemTo(
                          category: category.name,
                          name: item.name,
                          price: item.price,
                          toName: toName,
                          toId: toId);
                      if (err != null) {
 if(err==AppState.pending){showToast(context,err);return;}
                        _insufficient(context, state, item);
                        return;
                      }
                      showToast(context,
                          '${item.name} sent to $toName (7 days) — ${fmtMoney(item.price)} coins deducted');
                    }),
              ],
            ));
  }
}
