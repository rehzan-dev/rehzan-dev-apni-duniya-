import '../widgets/regal_motion.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'wallet_screen.dart';
import 'my_pocket_screen.dart';

/// VIP — CLIENT design (2026-12-21 image + HTML + voice note).
/// 7 tiers, each with its OWN hero entry art and its OWN 6 privilege
/// tiles (Frame / Entry / Entry Effect / Message Card / Profile Card /
/// Mic Sound Wave) — the HTML wrongly showed the same tiles for every
/// tier; Ali said each tier must be separate.
/// VIP 1 = 8,64,000 coins / 7 Days (client image). VIP 2-5 prices from
/// the client HTML. VIP 6/7 = Official Gift Only, no coin price,
/// cannot be purchased (client HTML).
/// Purchase = pay coins, 7-day membership + 6 privileges in My Pocket.
/// Send = pay coins, send to another ID. Real deduction + ledger +
/// System Notification; insufficient balance deducts nothing.
class VipScreen extends StatefulWidget {
  const VipScreen({super.key});
  @override
  State<VipScreen> createState() => _VipScreenState();
}

class _Tier {
  final int level;
  final String name;
  final String entryDesc;
  final int? price; // null = Official Gift Only
  final Color color;
  const _Tier(this.level, this.name, this.entryDesc, this.price, this.color);
  String get hero => 'assets/generated/vip_hero_$level.webp';
}

const _tiers = <_Tier>[
  _Tier(1, 'ROYAL RIDER', 'Motorcycle Entry Effect', 864000, Color(0xFFFFC04B)),
  _Tier(
    2,
    'ELITE DRIVER',
    'Luxury Sports Car Entry',
    200000,
    Color(0xFF58BFFF),
  ),
  _Tier(3, 'SKY LEGEND', 'Royal Eagle Entry Effect', 300000, Color(0xFF35D69A)),
  _Tier(4, 'LION KING', 'Royal Lion Entry Effect', 400000, Color(0xFFFF5C70)),
  _Tier(5, 'EMPEROR', 'Imperial Lion Entry Effect', 500000, Color(0xFFC28AFF)),
  _Tier(
    6,
    'CELESTIAL DRAGON',
    'Celestial Dragon Entry Effect',
    null,
    Color(0xFF4FCAFF),
  ),
  _Tier(
    7,
    'SUPREME PHOENIX',
    'Supreme Phoenix Entry Effect',
    null,
    Color(0xFFFF6546),
  ),
];

const _privCats = <(String, String)>[
  ('Frame', 'frame'),
  ('Entry', 'entry'),
  ('Entry Effect', 'effect'),
  ('Message Card', 'message'),
  ('Profile Card', 'profile'),
  ('Mic Sound Wave', 'mic'),
];

class _VipScreenState extends State<VipScreen> {
  int _sel = 0; // index into _tiers

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tier = _tiers[_sel];
    final myVip = state.currentUser?.vipLevel ?? 0;
    return GradientScaffold(
      title: 'Royal VIP Club',
      actions: [
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WalletScreen()),
          ),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.goldDeep),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AssetIcon(
                  asset: 'assets/generated/icon_coins.webp',
                  size: 22,
                  fallback: Icons.monetization_on,
                ),
                const SizedBox(width: 4),
                Text(
                  fmtMoney(state.coins),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.deepPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      body: Container(
        color: const Color(0xFF0B0705),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          children: [
            // Tier tabs VIP 1..7
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _tiers.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => setState(() => _sel = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        gradient: i == _sel
                            ? LinearGradient(
                                colors: [_tiers[i].color, AppColors.goldDeep],
                              )
                            : null,
                        color: i == _sel ? null : const Color(0xFF1D1408),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _tiers[i].color,
                          width: i == _sel ? 2 : 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.workspace_premium,
                            size: 15,
                            color: i == _sel ? Colors.black : _tiers[i].color,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'VIP ${_tiers[i].level}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              color: i == _sel
                                  ? Colors.black
                                  : const Color(0xFFFFE2A0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // Hero — this tier's own entry art
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tier.color, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: tier.color.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [
                    // Hero art carries baked-in text/price at both edges:
                    // contain on dark golden fill so NOTHING is cropped.
                    Container(
                      width: double.infinity,
                      height: 230,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF2A1A05), Color(0xFF120B02)],
                        ),
                      ),
                      child: Image.asset(
                        tier.hero,
                        width: double.infinity,
                        height: 230,
                        fit: BoxFit.contain,
                        frameBuilder: goldenFrameBuilder,
                        errorBuilder: (_, __, ___) => Container(
                          height: 230,
                          color: const Color(0xFF1D1408),
                          child: Center(
                            child: Icon(
                              Icons.workspace_premium,
                              size: 80,
                              color: tier.color,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VIP ${tier.level}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 26,
                              color: tier.color,
                              shadows: const [
                                Shadow(color: Colors.black, blurRadius: 8),
                              ],
                            ),
                          ),
                          Text(
                            tier.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              color: Colors.white,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 8),
                              ],
                            ),
                          ),
                          Text(
                            tier.entryDesc,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: Color(0xFFFFE2A0),
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (myVip == tier.level)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white),
                          ),
                          child: const Text(
                            'ACTIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Divider(color: tier.color, thickness: 1.6)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'VIP ${tier.level} Exclusive Privileges',
                    style: TextStyle(
                      color: tier.color,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: tier.color, thickness: 1.6)),
              ],
            ),
            const SizedBox(height: 12),
            // This tier's own 6 privilege tiles
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.92,
              ),
              itemCount: _privCats.length,
              itemBuilder: (_, i) {
                final (label, key) = _privCats[i];
                final asset =
                    'assets/generated/vip_priv_${tier.level}_$key.webp';
                return ArtButton(
                  label,
                  asset,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF171006),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tier.color, width: 1.8),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                            child: Container(
                              color: const Color(0xFF171006),
                              child: Image.asset(
                                asset,
                                width: double.infinity,
                                fit: BoxFit.contain,
                                frameBuilder: goldenFrameBuilder,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            children: [
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11.5,
                                ),
                              ),
                              Text(
                                'VIP ${tier.level}',
                                style: TextStyle(
                                  color: tier.color,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            if (tier.price != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1408),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.goldBorder, width: 1.8),
                ),
                child: Row(
                  children: [
                    const AssetIcon(
                      asset: 'assets/generated/icon_coins.webp',
                      size: 34,
                      fallback: Icons.monetization_on,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PRICE • 7 DAYS',
                            style: TextStyle(
                              color: Color(0xFFC9A86A),
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${fmtMoney(tier.price!)} Coins',
                            style: const TextStyle(
                              color: Color(0xFFFFE09A),
                              fontWeight: FontWeight.w900,
                              fontSize: 19,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _send(context, state, tier),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF241806),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: tier.color, width: 1.8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send, size: 17, color: tier.color),
                            const SizedBox(width: 7),
                            Text(
                              'Send',
                              style: TextStyle(
                                color: tier.color,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _purchase(context, state, tier),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.goldDeep,
                            width: 1.8,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart,
                              size: 17,
                              color: Colors.black,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Purchase',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1408),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: tier.color, width: 1.8),
                ),
                child: Column(
                  children: [
                    Icon(Icons.workspace_premium, color: tier.color, size: 34),
                    const SizedBox(height: 8),
                    Text(
                      'OFFICIAL SPECIAL VIP',
                      style: TextStyle(
                        color: tier.color,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'This VIP has no coin price and cannot be purchased. '
                      'It can only be granted by an authorized Official to '
                      'selected special members.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFE8D9B8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.goldDeep),
                      ),
                      child: const Text(
                        'Official Gift Only',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: GoldButton(
                label: 'My Pocket',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyPocketScreen()),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'VIP 1–5: 7-day coin membership. VIP 6–7: Official Gift Only.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9A8256), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  List<(String, String, String)> _privileges(_Tier tier) => [
    for (final (label, key) in _privCats)
      (
        label,
        'VIP ${tier.level} $label',
        'assets/generated/vip_priv_${tier.level}_$key.webp',
      ),
  ];

  void _purchase(BuildContext context, AppState state, _Tier tier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.goldBorder, width: 2),
        ),
        title: Text('Purchase VIP ${tier.level}'),
        content: Text(
          '${tier.name} — ${fmtMoney(tier.price!)} coins for 7 days. '
          'Frame, Entry, Entry Effect, Message Card, Profile Card '
          'and Mic Sound Wave will be added to My Pocket.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          GoldPillButton(
            label: 'Purchase',
            onPressed: () {
              Navigator.pop(ctx);
              final err = state.purchaseVipTier(
                tier: tier.level,
                tierName: tier.name,
                priceCoins: tier.price!,
                privileges: _privileges(tier),
              );
              if (err != null) {
                if (err == AppState.pending) {
                  showToast(context, err);
                  return;
                }
                _insufficient(context, state, tier);
                return;
              }
              showToast(
                context,
                'VIP ${tier.level} ${tier.name} active for 7 days — privileges added to My Pocket',
              );
            },
          ),
        ],
      ),
    );
  }

  void _insufficient(BuildContext context, AppState state, _Tier tier) {
    final short = tier.price! - state.coins;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.goldBorder, width: 2),
        ),
        title: const Text(
          'Not enough coins',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'VIP ${tier.level} costs ${fmtMoney(tier.price!)} coins. '
          'Your balance is ${fmtMoney(state.coins)} coins — '
          'you need ${fmtMoney(short)} more coins. '
          'Nothing was deducted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          GoldPillButton(
            label: 'Recharge',
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  void _send(BuildContext context, AppState state, _Tier tier) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Send VIP ${tier.level} ${tier.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 3),
            Text(
              '${fmtMoney(tier.price!)} coins · 7 days · choose a friend or enter ID',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.goldDark,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'User ID',
                      border: OutlineInputBorder(),
                    ),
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
                    _confirmSend(context, state, tier, 'User $id', id);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: state.users
                    .where((u) => u.id != state.currentUser?.id)
                    .map(
                      (u) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GoldCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            _confirmSend(context, state, tier, u.name, u.id);
                          },
                          child: Row(
                            children: [
                              UserAvatar(user: u, size: 40),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  u.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                'ID ${u.id}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSend(
    BuildContext context,
    AppState state,
    _Tier tier,
    String toName,
    String toId,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.goldBorder, width: 2),
        ),
        title: Text('Send VIP ${tier.level}'),
        content: Text(
          'Send VIP ${tier.level} ${tier.name} (7 days) to $toName '
          '(ID $toId) for ${fmtMoney(tier.price!)} coins?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          GoldPillButton(
            label: 'Send',
            onPressed: () {
              Navigator.pop(ctx);
              final err = state.sendVipTier(
                tier: tier.level,
                tierName: tier.name,
                priceCoins: tier.price!,
                toName: toName,
                toId: toId,
              );
              if (err != null) {
                if (err == AppState.pending) {
                  showToast(context, err);
                  return;
                }
                _insufficient(context, state, tier);
                return;
              }
              showToast(
                context,
                'VIP ${tier.level} sent to $toName (7 days) — ${fmtMoney(tier.price!)} coins deducted',
              );
            },
          ),
        ],
      ),
    );
  }
}
