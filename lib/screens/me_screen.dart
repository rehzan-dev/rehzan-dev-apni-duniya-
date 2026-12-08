import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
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

/// Me / Profile section (Structure Module N).
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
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
                ]),
                const SizedBox(height: 3),
                Text('ID: ${me.id} · ${me.countryName}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 5),
                Row(children: [LevelChip(level: me.level), const SizedBox(width: 6), const Icon(Icons.star, color: AppColors.goldDark, size: 13), Text(' ${me.points} points', style: const TextStyle(color: AppColors.textMuted, fontSize: 12))]),
              ])),
              IconButton(icon: const Icon(Icons.edit, color: AppColors.deepPurple), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()))),
            ]),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _stat('Following', '${me.following}'),
            _stat('Followers', '${me.followers}'),
            _stat('Visitors', '0'),
            _stat('Gifts', '${state.ledger.where((e) => e.type.name == 'giftSent').length}'),
          ]),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: AppColors.bgSoft, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                // VIP card
                InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VipScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withOpacity(0.7))),
                    child: Row(children: [
                      const Icon(Icons.workspace_premium, color: AppColors.goldDark, size: 30),
                      const SizedBox(width: 12),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('VIP Privileges', style: TextStyle(color: AppColors.deepPurple, fontWeight: FontWeight.w800, fontSize: 15)),
                        Text('Recharge and purchase to unlock', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
                          child: const Text('View VIP', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.deepPurple))),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                // Shortcuts
                Card(child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    _shortcut(context, Icons.monetization_on, 'Recharge', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen()))),
                    _shortcut(context, Icons.storefront, 'Mall', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MallScreen()))),
                    _shortcut(context, Icons.task_alt, 'Task', () => showToast(context, 'Task Center — daily tasks & rewards')),
                    _shortcut(context, Icons.emoji_events, 'Honor', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HonorScreen()))),
                  ]),
                )),
                const SizedBox(height: 12),
                Card(child: Column(children: [
                  _menu(context, Icons.bar_chart, 'Level', 'Wealth Lv.${me.wealthLevel} · Charm Lv.${me.charmLevel}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelsScreen()))),
                  _menu(context, Icons.groups, 'Agency', me.isAgencyOwner ? 'My agency dashboard' : 'Join an agency', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen()))),
                  _menu(context, Icons.mic, 'Host Center', 'My host record & earnings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen(hostOnly: true)))),
                  // PK Manager entry — only visible to users with PK Manager access.
                  if (state.isPkManager)
                    _menu(context, Icons.admin_panel_settings, 'PK Manager', 'Manager dashboard — agencies, bans, complaints', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerScreen()))),
                  _menu(context, Icons.family_restroom, 'Family', 'My family', () => showToast(context, 'Family — create or join a family')),
                  _menu(context, Icons.favorite, 'Relationship (CP)', 'My CP & relationship', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CpScreen()))),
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

  Widget _stat(String label, String value) => Column(children: [
        Text(value, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800, fontSize: 15)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ]);

  Widget _shortcut(BuildContext context, IconData icon, String label, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Column(children: [
          Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: AppColors.purple.withOpacity(0.09), shape: BoxShape.circle), child: Icon(icon, color: AppColors.purple, size: 22)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _menu(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.purple),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: sub.isEmpty ? null : Text(sub, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, size: 19, color: AppColors.textMuted),
        onTap: onTap,
      );



}
