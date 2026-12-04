import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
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

/// Me / Profile matched to 21-profile-me.webp: AD header, large centered gold-framed
/// avatar, Name & ID, Wealth Lv. & Charm Lv. dual pills, Recharge (pink) & Mall (blue)
/// glossy cards, VIP/Task/Honor quick strip, and dark gold-bordered menu list.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();

    return RoyalBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 22),
          children: [
            RoyalBrandHeader(
              showBack: false,
              subtitle: 'Voice-Chat • Earn • Connect',
              trailing: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsScreen())),
                child: const GlossyIcon(icon: Icons.edit_rounded, size: 36, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
              ),
            ),
            const SizedBox(height: 6),
            // Centered ornate avatar matching 21-profile-me.webp
            Center(
              child: Column(children: [
                UserAvatar(user: me, size: 96, showFrame: true),
                const SizedBox(height: 10),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(me.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  if (me.verified) ...[const SizedBox(width: 5), const Icon(Icons.verified, color: AppColors.goldBright, size: 19)],
                ]),
                const SizedBox(height: 2),
                Text('ID: ${me.id}  •  ${me.countryName}', style: const TextStyle(color: AppColors.goldLight, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 12),
            // Stats bar
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _stat('Following', '${me.following}'),
              _stat('Followers', '${me.followers}'),
              _stat('Points', formatCount(me.points)),
              _stat('Gifts', '${state.ledger.where((e) => e.type.name == 'giftSent').length}'),
            ]),
            const SizedBox(height: 12),
            // Wealth Lv. & Charm Lv. side-by-side pills matching 21-profile-me.webp
            Row(children: [
              Expanded(
                child: RoyalCard(
                  gradient: AppColors.cardBlueGradient,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelsScreen())),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.workspace_premium_rounded, color: AppColors.goldBright, size: 22),
                    const SizedBox(width: 8),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Wealth', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w700)),
                      Text('Lv.${me.wealthLevel}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                    ]),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RoyalCard(
                  gradient: AppColors.cardMagentaGradient,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelsScreen())),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.favorite_rounded, color: AppColors.goldLight, size: 22),
                    const SizedBox(width: 8),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Charm', style: TextStyle(color: AppColors.goldLight, fontSize: 11, fontWeight: FontWeight.w700)),
                      Text('Lv.${me.charmLevel}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                    ]),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            // Recharge (Pink) & Mall (Royal Blue) big glossy tiles matching 21-profile-me.webp
            Row(children: [
              Expanded(
                child: RoyalCard(
                  gradient: AppColors.pinkGradient,
                  padding: const EdgeInsets.all(14),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeCenterScreen())),
                  child: const Column(children: [
                    GlossyIcon(icon: Icons.monetization_on_rounded, size: 44, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                    SizedBox(height: 6),
                    Text('Recharge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                    Text('Add Balance', style: TextStyle(color: AppColors.goldLight, fontSize: 11)),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RoyalCard(
                  gradient: AppColors.blueGradient,
                  padding: const EdgeInsets.all(14),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MallScreen())),
                  child: const Column(children: [
                    GlossyIcon(icon: Icons.storefront_rounded, size: 44, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                    SizedBox(height: 6),
                    Text('Mall', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                    Text('Rewards & Shop', style: TextStyle(color: AppColors.goldLight, fontSize: 11)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            // VIP / Task / Honor quick bar
            Row(children: [
              Expanded(child: _miniShortcut(context, Icons.workspace_premium_rounded, 'VIP', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VipScreen())))),
              const SizedBox(width: 8),
              Expanded(child: _miniShortcut(context, Icons.task_alt_rounded, 'Task', () => showToast(context, 'Task Center — daily tasks & rewards'))),
              const SizedBox(width: 8),
              Expanded(child: _miniShortcut(context, Icons.emoji_events_rounded, 'Honor', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HonorScreen())))),
            ]),
            const SizedBox(height: 12),
            // Dark glass gold-bordered menu card matching 21-profile-me.webp
            RoyalCard(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              child: Column(children: [
                _menu(context, Icons.workspace_premium_rounded, AppColors.goldGradient, 'Level', 'Wealth Lv.${me.wealthLevel} · Charm Lv.${me.charmLevel}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelsScreen()))),
                const Divider(height: 1),
                _menu(context, Icons.groups_rounded, AppColors.blueGradient, 'Agency', me.isAgencyOwner ? 'My agency dashboard' : 'Join an agency', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen()))),
                const Divider(height: 1),
                _menu(context, Icons.mic_rounded, AppColors.pinkGradient, 'Host Center', 'My host record & earnings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgencyScreen(hostOnly: true)))),
                const Divider(height: 1),
                _menu(context, Icons.family_restroom_rounded, AppColors.purpleGradient, 'Family', 'My family', () => showToast(context, 'Family — create or join a family')),
                const Divider(height: 1),
                _menu(context, Icons.favorite_rounded, AppColors.pinkGradient, 'Relationship CP', 'My CP & relationship', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CpScreen()))),
                const Divider(height: 1),
                _menu(context, Icons.person_add_rounded, AppColors.blueGradient, 'Invite Friends', 'Earn rewards for invites', () => showToast(context, 'Your invite link has been copied')),
                const Divider(height: 1),
                _menu(context, Icons.settings_rounded, AppColors.cardBlueGradient, 'Settings', 'Account, privacy, language', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                const Divider(height: 1),
                _menu(context, Icons.logout_rounded, AppColors.cardMagentaGradient, 'Logout', '', () async {
                  await state.signOut();
                  if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SignInScreen()), (_) => false);
                }),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ]);

  Widget _miniShortcut(BuildContext context, IconData icon, String label, VoidCallback onTap) => RoyalCard(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        onTap: onTap,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: AppColors.goldBright, size: 18),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
        ]),
      );

  Widget _menu(BuildContext context, IconData icon, Gradient grad, String title, String sub, VoidCallback onTap) => ListTile(
        dense: true,
        leading: GlossyIcon(icon: icon, size: 34, gradient: grad),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: sub.isEmpty ? null : Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.goldLight),
        onTap: onTap,
      );
}
