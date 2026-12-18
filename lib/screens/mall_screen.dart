import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'wallet_screen.dart';
import 'my_pocket_screen.dart';

/// Mall (v2.1.0, client point 24): golden borders everywhere and
/// premium original glossy artwork for Frame / Entry / Entry Effect /
/// Room Card (tiered: each next item is more premium than the last).
///
/// PRICES: the existing price values are kept exactly as they are.
/// pending client confirmation — do not change without client.
/// (Client said prettier items should cost more coins, but gave no
/// new prices, so no price has been invented or raised here.)
///
/// Purchase is real: balance check, coins deducted with a ledger
/// entry, item granted into My Pocket with a 7-day expiry and a
/// System Notification. Insufficient balance is shown honestly and
/// nothing is deducted or granted.
class MallScreen extends StatefulWidget {
  const MallScreen({super.key});
  @override
  State<MallScreen> createState() => _MallScreenState();
}

class _MallScreenState extends State<MallScreen> {
  int _cat = 0;

  /// Premium artwork per category, in catalog order (index 0..5,
  /// least to most premium — matching the existing price ladder).
  static const _artwork = <String, List<String>>{
    'Frame': [
      'assets/generated/mall_frame_1.webp',
      'assets/generated/mall_frame_2.webp',
      'assets/generated/mall_frame_3.webp',
      'assets/generated/mall_frame_4.webp',
      'assets/generated/mall_frame_5.webp',
      'assets/generated/mall_frame_6.webp',
    ],
    'Entry': [
      'assets/generated/mall_entry_1.webp',
      'assets/generated/mall_entry_2.webp',
      'assets/generated/mall_entry_3.webp',
      'assets/generated/mall_entry_4.webp',
      'assets/generated/mall_entry_5.webp',
      'assets/generated/mall_entry_6.webp',
    ],
    'Entry Effect': [
      'assets/generated/mall_entry_effect_1.webp',
      'assets/generated/mall_entry_effect_2.webp',
      'assets/generated/mall_entry_effect_3.webp',
      'assets/generated/mall_entry_effect_4.webp',
      'assets/generated/mall_entry_effect_5.webp',
      'assets/generated/mall_entry_effect_6.webp',
    ],
    'Room Card': [
      'assets/generated/mall_room_card_1.webp',
      'assets/generated/mall_room_card_2.webp',
      'assets/generated/mall_room_card_3.webp',
      'assets/generated/mall_room_card_4.webp',
      'assets/generated/mall_room_card_5.webp',
      'assets/generated/mall_room_card_6.webp',
    ],
  };

  static String? artworkFor(String category, int index) {
    final list = _artwork[category];
    if (list == null || index < 0 || index >= list.length) return null;
    return list[index];
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final category = mallCatalog[_cat];
    return GradientScaffold(
      title: 'Mall',
      actions: [
        InkWell(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const WalletScreen())),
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
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text('Buy • Send • Use',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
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
        // Category tabs — golden borders.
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
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _cat = i),
                child: Container(
                  width: 86,
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.goldGradient : null,
                    color: selected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: selected
                            ? AppColors.goldDeep
                            : AppColors.goldBorder,
                        width: selected ? 2.2 : 1.6),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.goldBorder.withValues(alpha: 0.18),
                          blurRadius: 5,
                          offset: const Offset(0, 2))
                    ],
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
                          width: 78,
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            GlossyIcon(
                icon: category.icon,
                size: 36,
                gradient: AppColors.goldGradient,
                color: AppColors.goldText),
            const SizedBox(width: 8),
            Text(category.name,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.purple)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppColors.goldBorder, width: 1.6)),
              child: Text(
                  'Total ${mallCatalog.fold(0, (s, c) => s + c.items.length)} Items',
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.78),
            itemCount: category.items.length,
            itemBuilder: (_, i) =>
                _itemCard(context, state, category, category.items[i], i),
          ),
        ),
      ]),
    );
  }

  Widget _itemCard(BuildContext context, AppState state,
      MallCategory category, MallItem item, int index) {
    final art = artworkFor(category.name, index);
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
                child: art != null
                    ? Image.asset(art,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _iconPreview(item))
                    : _iconPreview(item),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
              // Price value unchanged — pending client confirmation,
              // do not change without client.
              Text(fmtMoney(item.price),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.goldDark)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _smallButton('Send', AppColors.skyBlue,
                      () => _send(context, state, category, item, index))),
              const SizedBox(width: 8),
              Expanded(
                  child: _smallButton('Purchase', AppColors.goldDark,
                      () => _purchase(context, state, category, item, index))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _iconPreview(MallItem item) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.violetGradient),
      child: Center(
        child: GlossyIcon(
            icon: item.icon,
            size: 72,
            gradient: AppColors.goldGradient,
            color: AppColors.goldText),
      ),
    );
  }

  Widget _smallButton(String label, Color color, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.goldBorder, width: 1.2)),
        child: Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12)),
      ),
    );
  }

  void _purchase(BuildContext context, AppState state, MallCategory category,
      MallItem item, int index) {
    // Real purchase: deduct first (balance-checked, ledgered); only
    // then grant into My Pocket with expiry + System Notification.
    final err = state.spendCoins(item.price, 'Mall purchase: ${item.name}',
        type: LedgerType.purchase);
    if (err != null) {
      _insufficient(context, state, item);
      return;
    }
    state.grantPocketItem(
        name: item.name,
        category: category.name,
        days: 7,
        asset: artworkFor(category.name, index));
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
      MallItem item, int index) {
    // Send-to-friend: pick a real user, confirm, deduct the real
    // price with a ledger entry. Insufficient balance deducts nothing.
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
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
          Text('${fmtMoney(item.price)} coins · 7 days · choose a friend',
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldDark)),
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
                                context, state, category, item, u.name);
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
      MallCategory category, MallItem item, String friendName) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side:
                      const BorderSide(color: AppColors.goldBorder, width: 2)),
              title: Text('Send ${category.name}'),
              content: Text(
                  'Send "${item.name}" to $friendName for '
                  '${fmtMoney(item.price)} coins (7 days)?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                GoldPillButton(
                    label: 'Send',
                    onPressed: () {
                      Navigator.pop(ctx);
                      final err = state.spendCoins(item.price,
                          'Mall send: ${item.name} to $friendName',
                          type: LedgerType.purchase);
                      if (err != null) {
                        _insufficient(context, state, item);
                        return;
                      }
                      showToast(context,
                          '${item.name} sent to $friendName (7 days) — ${fmtMoney(item.price)} coins deducted');
                    }),
              ],
            ));
  }
}
