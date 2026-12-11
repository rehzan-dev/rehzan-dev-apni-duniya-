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
              UserAvatar(user: me, size: 64, showFrame: true),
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
                Row(children: [
                  Text('ID: ${me.id} · ${me.countryName}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  // v1.8.0 — the copy icon actually copies the ID.
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: me.id));
                      showToast(context, 'ID copied');
                    },
                    child: const Icon(Icons.copy, size: 13, color: AppColors.textMuted),
                  ),
                ]),
                const SizedBox(height: 8),
                // v1.8.0 — Level / Points are gone; Wealth and Charm show
                // here instead, as a pair (Wealth darker, Charm lighter).
                Row(children: [
                  Expanded(child: _levelValue(context, 'Wealth', me.wealthLevel, true)),
                  const SizedBox(width: 8),
                  Expanded(child: _levelValue(context, 'Charm', me.charmLevel, false)),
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
                      Expanded(child: _walletMini(Icons.monetization_on, AppColors.gold, 'Coins', formatCount(state.coins))),
                      Expanded(child: _walletMini(Icons.diamond, AppColors.royalBlue, 'Diamonds', formatCount(state.diamonds))),
                      const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                // Shortcuts
                Card(child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    _shortcutImage(context, 'assets/generated/icon_recharge.webp', Icons.monetization_on, 'Recharge', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen()))),
                    _shortcutImage(context, 'assets/generated/icon_mall.webp', Icons.storefront, 'Mall', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MallScreen()))),
                    _shortcutImage(context, 'assets/generated/icon_task.webp', Icons.task_alt, 'Task', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskCenterScreen()))),
                    _shortcutImage(context, 'assets/generated/icon_honor.webp', Icons.emoji_events, 'Honor', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HonorScreen()))),
                  ]),
                )),
                const SizedBox(height: 12),
                Card(child: Column(children: [
                  _menu(context, Icons.bar_chart, 'Level', 'Wealth Lv.${me.wealthLevel} · Charm Lv.${me.charmLevel}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelsScreen()))),
                  _menu(context, Icons.groups, 'Agency', me.isAgencyOwner ? 'My agency dashboard' : 'Join an agency', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen()))),
                  _menu(context, Icons.family_restroom, 'Family', state.myFamily == null ? 'Create or join a family' : state.myFamily!.name, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FamilyScreen()))),
                  _menu(context, Icons.favorite, 'Relationship', state.cpPartner == null ? 'My CP & relationship' : 'CP: ${state.cpPartner!.name} · Level ${state.cpLevel}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CpScreen()))),
                  _menu(context, Icons.person_add, 'Invite', 'Invite friends', () => showToast(context, 'Your invite link has been copied')),
                  _menu(context, Icons.workspace_premium, 'Nobility', state.hasActiveNobility ? 'Lv.${state.nobilityLevel} Noble — active' : 'Become a Noble (5 levels)', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NobilityScreen()))),
                  _menu(context, Icons.calendar_month, 'Daily Rewards', state.signedInToday ? 'Claimed today · Streak ${state.signInStreak} days' : 'Claim today\'s reward', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskCenterScreen()))),
                  _menu(context, Icons.group_add, 'Join Agency', 'Apply to join an agency', () => _joinAgencyDialog(context, state)),
                  _menu(context, Icons.mic, 'Host Center', 'My host record & earnings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen(hostOnly: true)))),
                  // PK Manager entry — only visible to users with PK Manager access.
                  if (state.isPkManager)
                    _menu(context, Icons.admin_panel_settings, 'PK Manager', 'Manager dashboard — agencies, bans, complaints', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerScreen()))),
                  // v1.8.0 — Guardians and Blind Box entries removed (client).
                  _menu(context, Icons.receipt_long, 'Gift Records', 'Sent & received gifts', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftRecordsScreen()))),
                  // v1.8.0 — Red Packets removed from Me (now "Lucky Bag" in
                  // Room Settings).
                  _menu(context, Icons.person_add, 'Invite Friends', 'Earn rewards for invites', () => showToast(context, 'Your invite link has been copied')),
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

  /// v1.8.0 — one half of the Wealth / Charm pair under the ID.
  /// Wealth is DARKER (deep purple), Charm is LIGHTER (pink). Tap
  /// opens the Level section on the matching tab.
  Widget _levelValue(BuildContext context, String label, int level, bool wealth) {
    final color = wealth ? AppColors.deepPurple : AppColors.pink;
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelsScreen(initialWealth: wealth))),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text('Lv.$level', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: color)),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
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

  Widget _walletMini(IconData icon, Color color, String label, String value) {
    return Column(children: [
      GlossyIcon(icon: icon, color: color, size: 34),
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
        GoldButton(label: 'Apply', onPressed: () {
          Navigator.pop(ctx);
          showToast(context, 'Application sent to ${agency?.name ?? 'Mahwish Agency'}');
        }),
      ],
    ));
  }

  Widget _menu(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.purple),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: sub.isEmpty ? null : Text(sub, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: onTap,
      );



}
