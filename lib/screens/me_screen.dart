import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/demo_data.dart';
import '../widgets/common.dart';
import 'recharge_center_screen.dart';
import 'agency_screen.dart';
import 'settings_screen.dart';
import 'vip_screen.dart';
import 'auth_screens.dart';
import 'mall_screen.dart';
import 'honor_screen.dart';
import 'levels_screen.dart';
import 'cp_screen.dart';
import 'profile_settings_screen.dart';
import 'manager_screen.dart';
import 'wallet_screen.dart';
import 'nobility_screen.dart';
import 'family_screen.dart';
import 'task_center_screen.dart';
import '../widgets/popups.dart';
import 'gift_records_screen.dart';
import 'coin_seller_screen.dart';
import '../services/photo_picker.dart';

/// Me / Profile section (Structure Module N) — v1.7.0 Hoby-style restyle.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    return Container(
      decoration: const BoxDecoration(color: Color(0xFFFFF9EC)),
      child: SafeArea(
        child: Column(children: [
          // Profile header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(children: [
              // v1.9.0 — tapping DP changes the DP; equipped frame shows.
              InkWell(
                onTap: () async {
                  final bytes = await pickPhotoBytes();
                  if (bytes != null) {
                    await state.setProfilePhoto(bytes);
                    if (context.mounted) showToast(context, 'Profile photo updated');
                  }
                },
                child: Stack(children: [
                  UserAvatar(user: me, size: 64, showFrame: true, frameAsset: state.equippedFrameAsset),
                  Positioned(
                    right: 0, bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                      child: const Icon(Icons.camera_alt, size: 12, color: AppColors.goldText),
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(me.name, style: const TextStyle(color: AppColors.textDark, fontSize: 19, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
                  if (me.verified) const Icon(Icons.verified, color: AppColors.goldDark, size: 17),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(10)),
                    child: Text(me.countryCode, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                  ),
                ]),
                const SizedBox(height: 3),
                // v1.9.0 — whole ID row copies (client: copy was not
                // working; bigger tap target + clear feedback).
                InkWell(
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: me.id));
                    if (context.mounted) showToast(context, 'ID copied: ${me.id}');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('ID: ${me.id} · ${me.countryName}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(7)),
                        child: const Icon(Icons.copy, size: 13, color: AppColors.goldText),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                // v1.8.0 — Level / Points are gone; Wealth and Charm show
                // here instead, as a pair (Wealth darker, Charm lighter).
                // v1.9.0 — Hoby-style level badges: icon + Lv. only,
                // no Wealth/Charm words. Wealth dark, Charm light.
                Row(children: [
                  _levelBadge(context, me.wealthLevel, true),
                  const SizedBox(width: 8),
                  _levelBadge(context, me.charmLevel, false),
                ]),
                // v1.8.0 — badge equipped from Honor "My Pocket".
                if (state.equippedBadge != null) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(11)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_badgeIcon(state.equippedBadge!), color: AppColors.goldText, size: 14),
                        const SizedBox(width: 4),
                        Text(state.equippedBadge!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.goldText)),
                      ]),
                    ),
                  ]),
                ],
              ])),
              IconButton(icon: const Icon(Icons.edit, color: AppColors.deepPurple), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()))),
            ]),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _stat('Followings', '${me.following}'),
            _stat('Follower', '${me.followers}'),
            // Visitor count is a demo value (3, badge 2) — to confirm.
            _statWithBadge('Visitor', '3', '2'),
            _stat('Gifts', '${state.ledger.where((e) => e.type.name == 'giftSent').length}'),
          ]),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                // VIP banner (generated art, own crest — no Hoby logo)
                InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VipScreen())),
                  child: Container(
                    height: 84,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: Stack(fit: StackFit.expand, children: [
                        const GeneratedImage(asset: 'assets/generated/vip_banner.webp', fallbackIcon: Icons.workspace_premium),
                        Container(color: Colors.black.withValues(alpha: 0.25)),
                        const Positioned(
                          left: 16, top: 14,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('VIP', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
                            Text('Unlock exclusive privileges', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ]),
                        ),
                        const Positioned(
                          right: 14, top: 30,
                          child: Text('Unlock Now >', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                        ),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Wallet card — two currencies (v1.8.0: Coins + Diamonds;
                // the Rubies button is removed from the UI).
                InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
                    child: Row(children: [
                      Expanded(child: _walletMini('assets/generated/icon_coins.webp', Icons.monetization_on, 'Coins', formatCount(state.coins))),
                      Expanded(child: _walletMini('assets/generated/icon_diamond.webp', Icons.diamond, 'Diamonds', formatCount(state.diamonds))),
                      const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                // Shortcuts
                Card(child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    _shortcutImage(context, 'assets/generated/icon_wallet.webp', Icons.monetization_on, 'Recharge', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen()))),
                    _shortcutImage(context, 'assets/generated/icon_mall2.webp', Icons.storefront, 'Mall', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MallScreen()))),
                    _shortcutImage(context, 'assets/generated/icon_task2.webp', Icons.task_alt, 'Task', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskCenterScreen()))),
                    _shortcutImage(context, 'assets/generated/icon_honor2.webp', Icons.emoji_events, 'Honor', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HonorScreen()))),
                  ]),
                )),
                const SizedBox(height: 12),
                // v1.9.0 menu order (client 2026-12-14): Manager →
                // Coin Seller → Agency → Level → Family →
                // Relationship → Invite Friends → rest. The top three
                // show ONLY with their role/official permission —
                // never to ordinary users. Standalone "Invite"
                // duplicate removed.
                Card(child: Column(children: [
                  if (state.isPkManager)
                    _menuAsset(context, 'assets/generated/icon_vip_crown.webp', Icons.admin_panel_settings, 'Manager', 'Manager dashboard — agencies, bans, complaints', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerScreen()))),
                  if (state.isCoinSeller)
                    _menuAsset(context, 'assets/generated/icon_coins.webp', Icons.monetization_on, 'Coin Seller', 'Coin Seller Dashboard — balance & transfers', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CoinSellerScreen()))),
                  if (state.canSeeAgency)
                    _menuAsset(context, 'assets/generated/icon_agency.webp', Icons.groups, 'Agency', me.isAgencyOwner ? 'My agency dashboard' : 'Joined: ${state.joinedAgencyName}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen()))),
                  _menuAsset(context, 'assets/generated/icon_level.webp', Icons.bar_chart, 'Level', 'Wealth Lv.${me.wealthLevel} · Charm Lv.${me.charmLevel}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelsScreen()))),
                  _menuAsset(context, 'assets/generated/icon_family.webp', Icons.family_restroom, 'Family', state.myFamily == null ? 'Create or join a family' : state.myFamily!.name, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FamilyScreen()))),
                  _menuAsset(context, 'assets/generated/icon_cp.webp', Icons.favorite, 'Relationship', state.cpPartner == null ? 'My CP & relationship' : 'CP: ${state.cpPartner!.name} · Level ${state.cpLevel}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CpScreen()))),
                  _menuAsset(context, 'assets/generated/icon_invite.webp', Icons.person_add, 'Invite Friends', 'Earn rewards for invites', () async {
                    await Clipboard.setData(ClipboardData(text: 'Join me on Apni Duniya! My ID: ${me.id}'));
                    if (context.mounted) showToast(context, 'Your invite link has been copied');
                  }),
                  _menu(context, Icons.workspace_premium, 'Nobility', state.hasActiveNobility ? 'Lv.${state.nobilityLevel} Noble — active' : 'Become a Noble (5 levels)', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NobilityScreen()))),
                  _menu(context, Icons.calendar_month, 'Daily Rewards', state.signedInToday ? 'Claimed today · Streak ${state.signInStreak} days' : 'Claim today\'s reward', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskCenterScreen()))),
                  if (!state.canSeeAgency)
                    _menu(context, Icons.group_add, 'Join Agency', 'Apply to join an agency', () => _joinAgencyDialog(context, state)),
                  if (me.isHost)
                    _menu(context, Icons.mic, 'Host Center', 'My host record & earnings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen(hostOnly: true)))),
                  _menu(context, Icons.receipt_long, 'Gift Records', 'Sent & received gifts', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftRecordsScreen()))),
                ])),
                const SizedBox(height: 12),
                Card(child: Column(children: [
                  _menu(context, Icons.settings, 'Settings', 'Account, privacy, language', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                  _menu(context, Icons.logout, 'Logout', '', () async {
                    await state.signOut();
                    if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SignInScreen()), (_) => false);
                  }),
                ])),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  /// v1.9.0 — Hoby-style Wealth/Charm level badge: premium icon +
  /// Lv. only (no words). Wealth dark/strong, Charm light. Tap opens
  /// the Level section on the matching tab.
  Widget _levelBadge(BuildContext context, int level, bool wealth) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelsScreen(initialWealth: wealth))),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: wealth
              ? const LinearGradient(colors: [Color(0xFF472AB5), Color(0xFF6750A4)])
              : const LinearGradient(colors: [Color(0xFFFFC7DD), Color(0xFFFFE3EE)]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold, width: 1.4),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AssetIcon(
            asset: wealth ? 'assets/generated/icon_wealth.webp' : 'assets/generated/icon_charm.webp',
            size: 26, fallback: wealth ? Icons.workspace_premium : Icons.favorite),
          const SizedBox(width: 5),
          Text('Lv.$level', style: TextStyle(
            fontWeight: FontWeight.w900, fontSize: 14,
            color: wealth ? Colors.white : const Color(0xFFC2185B))),
        ]),
      ),
    );
  }

  IconData _badgeIcon(String name) =>
      honorBadges.where((b) => b.name == name).firstOrNull?.icon ?? Icons.emoji_events;

  Widget _stat(String label, String value) => Column(children: [
        Text(value, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ]);

  Widget _statWithBadge(String label, String value, String badge) => Stack(
        clipBehavior: Clip.none,
        children: [
          _stat(label, value),
          Positioned(
            top: -6, right: -14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      );

  Widget _shortcutImage(BuildContext context, String asset, IconData fallback, String label, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Column(children: [
          ClipOval(child: GeneratedImage(asset: asset, width: 44, height: 44, fallbackIcon: fallback)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _walletMini(String asset, IconData icon, String label, String value) {
    return Column(children: [
      AssetIcon(asset: asset, size: 42, fallback: icon),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ]);
  }

  /// Agency join flow (Hoby-style, v1.6.0) — apply to join the demo
  /// agency; the request goes to the existing Agency screen's owner.
  void _joinAgencyDialog(BuildContext context, AppState state) {
    final agency = state.myAgency;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Join an Agency'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Agencies give you a host salary and weekly room rewards. Pick one to apply to:', style: TextStyle(fontSize: 13.5)),
        const SizedBox(height: 12),
        Card(child: ListTile(
          leading: const GlossyIcon(icon: Icons.groups, color: AppColors.purple, size: 40),
          title: Text(agency?.name ?? 'Mahwish Agency', style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${agency?.hosts.length ?? 3} hosts · Owner: ${agency?.owner.name ?? 'Mahwish'}'),
        )),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        GoldButton(label: 'Apply', onPressed: () async {
          Navigator.pop(ctx);
          // v1.9.0 — applying joins the agency (Your Agency Room
          // card + Agency menu follow). Backend approval later.
          await state.joinAgency(agency?.id ?? 'AG-501', agency?.name ?? 'Mahwish Agency');
          if (context.mounted) showToast(context, 'Welcome to ${agency?.name ?? 'Mahwish Agency'}!');
        }),
      ],
    ));
  }

  Widget _menuAsset(BuildContext context, String asset, IconData fallback, String title, String sub, VoidCallback onTap) => ListTile(
        leading: AssetIcon(asset: asset, size: 40, fallback: fallback),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: sub.isEmpty ? null : Text(sub, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: onTap,
      );

  Widget _menu(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.purple),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: sub.isEmpty ? null : Text(sub, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: onTap,
      );



}
