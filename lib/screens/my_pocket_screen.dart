import '../widgets/regal_motion.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/hoby_data.dart';
import '../widgets/common.dart';

/// My Pocket (v2.1.0, client point 25): golden borders on every
/// section table and button. Shows the user's REAL owned items
/// (state.ownedItems) with category, expiry date and days left;
/// frames can be equipped on the DP. Expired items are shown as
/// expired, never as active. Empty sections say so honestly.
class MyPocketScreen extends StatelessWidget {
  const MyPocketScreen({super.key});

  // Legacy frame artwork (Daily Reward frames granted before mall
  // artwork existed) — used when an owned item has no asset of its own.
  static const _frameAssets = {
    'Hearts Frame': 'assets/generated/frame_hearts.webp',
    'Blue Royal Frame': 'assets/generated/frame_blue.webp',
    'Royal Crown Frame': 'assets/generated/frame_royal.webp',
    'Rose Garden Frame': 'assets/generated/frame_roses.webp',
    'Galaxy Frame': 'assets/generated/frame_galaxy.webp',
    'Golden Wings Frame': 'assets/generated/frame_wings.webp',
    'Golden Crown Frame': 'assets/generated/mall_frame_1.webp',
    'Love Heart Frame': 'assets/generated/mall_frame_2.webp',
    'Starry Frame': 'assets/generated/mall_frame_5.webp',
    'VIP Frame': 'assets/generated/frame_royal.webp',
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final micSkin =
        HobyData.micSkins[state.micSkinIndex.clamp(0, HobyData.micSkins.length - 1)];
    final active = state.activeOwnedItems;
    final expired = state.expiredOwnedItems;
    // Legacy owned labels (pre-expiry tracking) not covered above.
    final legacy = state.ownedMallItems.where((label) {
      final name = label.contains(': ') ? label.split(': ').last : label;
      return !state.ownedItems.any((o) => o.name == name);
    }).toList();

    return GradientScaffold(
      title: 'My Pocket',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text(
            'Verified rewards and purchases appear here — frames, entry '
            'effects and room cards you own, with their expiry.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 14),
        _sectionTitle('Frames, Entries & Room Cards', Icons.workspace_premium),
        const SizedBox(height: 8),
        if (active.isEmpty && legacy.isEmpty)
          _emptyCard(
              'No verified items yet.')
        else ...[
          ...active.map((item) => _ownedItemCard(context, state, item)),
          ...legacy.map((label) => _legacyCard(context, state, label)),
        ],
        if (expired.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionTitle('Expired', Icons.hourglass_disabled),
          const SizedBox(height: 8),
          ...expired.map((item) => _ownedItemCard(context, state, item)),
        ],
        const SizedBox(height: 14),
        _sectionTitle('VIP Items', Icons.workspace_premium),
        const SizedBox(height: 8),
        if (state.myPocket.isEmpty)
          _emptyCard('Nothing here yet — VIP items you buy appear here.')
        else
          ...state.myPocket.map((label) => _labelCard(label, Icons.workspace_premium)),
        const SizedBox(height: 14),
        _sectionTitle('Noble Cards', Icons.card_membership),
        const SizedBox(height: 8),
        if (state.nobilityBackpack.isEmpty)
          _emptyCard('No noble cards yet — gifted noble cards land here.')
        else
          ...state.nobilityBackpack
              .map((label) => _labelCard(label, Icons.card_membership)),
        const SizedBox(height: 14),
        _sectionTitle('Mic Skin', Icons.mic),
        const SizedBox(height: 8),
        _labelCard('${micSkin.$1} (equipped)', Icons.mic),
      ]),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(children: [
      GlossyIcon(
          icon: icon,
          size: 36,
          gradient: AppColors.goldGradient,
          color: AppColors.goldText),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
    ]);
  }

  Widget _emptyCard(String text) {
    return GoldCard(
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }

  Widget _labelCard(String label, IconData icon) {
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(children: [
        GlossyIcon(
            icon: icon,
            size: 42,
            gradient: AppColors.goldGradient,
            color: AppColors.goldText),
        const SizedBox(width: 10),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13.5))),
      ]),
    );
  }

  String _dateText(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Widget _ownedItemCard(BuildContext context, AppState state, OwnedItem item) {
    final asset = item.asset ?? _frameAssets[item.name];
    final isFrame = item.category == 'Frame';
    final equipped = isFrame && state.equippedFrameName == item.name;
    final expired = item.isExpired;
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(children: [
        if (asset != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.goldBorder, width: 1.6)),
              child: ArtButton(item.name,asset,kind:item.category,child:Image.asset(asset,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const GlossyIcon(
                      icon: Icons.image,
                      size: 54,
                      gradient: AppColors.goldGradient,
                      color: AppColors.goldText))),
            ),
          )
        else
          const GlossyIcon(
              icon: Icons.card_giftcard,
              size: 54,
              gradient: AppColors.goldGradient,
              color: AppColors.goldText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 2),
            Text(item.category,
                style: const TextStyle(
                    color: AppColors.goldDark,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800)),
            Text(
              expired
                  ? 'Expired on ${_dateText(item.expiresAt)}'
                  : 'Expires ${_dateText(item.expiresAt)} · '
                      '${item.daysLeft} ${item.daysLeft == 1 ? 'day' : 'days'} left',
              style: TextStyle(
                  color: expired ? AppColors.danger : AppColors.textMuted,
                  fontSize: 11.5,
                  fontWeight: expired ? FontWeight.w800 : FontWeight.w600),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        if (expired)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
                color: AppColors.creamBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.goldBorder, width: 1.5)),
            child: const Text('EXPIRED',
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    color: AppColors.danger)),
          )
        else if (isFrame && asset != null)
          equipped
              ? GoldPillButton(
                  label: 'Equipped',
                  fontSize: 12,
                  onPressed: () async {
                    await state.equipFrame(null, null);
                    if (context.mounted) showToast(context, 'Frame removed');
                  })
              : GoldPillButton(
                  label: 'Equip',
                  fontSize: 12,
                  onPressed: () async {
                    await state.equipFrame(item.name, asset);
                    if (context.mounted) {
                      showToast(context, '${item.name} equipped on your DP');
                    }
                  }),
      ]),
    );
  }

  Widget _legacyCard(BuildContext context, AppState state, String label) {
    final name = label.contains(': ') ? label.split(': ').last : label;
    final category =
        label.contains(': ') ? label.split(': ').first : 'Item';
    final asset = _frameAssets[name];
    final isFrame = category == 'Frame';
    final equipped = isFrame && state.equippedFrameName == name;
    return GoldCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(children: [
        if (asset != null)
          AssetIcon(asset: asset, size: 54, fallback: Icons.image)
        else
          const GlossyIcon(
              icon: Icons.card_giftcard,
              size: 54,
              gradient: AppColors.goldGradient,
              color: AppColors.goldText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            Text(category,
                style: const TextStyle(
                    color: AppColors.goldDark,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800)),
          ]),
        ),
        if (isFrame && asset != null)
          equipped
              ? GoldPillButton(
                  label: 'Equipped',
                  fontSize: 12,
                  onPressed: () async {
                    await state.equipFrame(null, null);
                    if (context.mounted) showToast(context, 'Frame removed');
                  })
              : GoldPillButton(
                  label: 'Equip',
                  fontSize: 12,
                  onPressed: () async {
                    await state.equipFrame(name, asset);
                    if (context.mounted) {
                      showToast(context, '$name equipped on your DP');
                    }
                  }),
      ]),
    );
  }
}
