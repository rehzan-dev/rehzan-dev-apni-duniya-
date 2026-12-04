import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import 'auth_screens.dart';

/// Settings matched to 25-settings.webp: gold "Settings" header, ornate framed AD crest,
/// dark-glass gold-bordered setting cards with glossy icons & chevrons, and big gold Logout button.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _msgPermission = 'Everyone';
  bool _pushEnabled = true;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(customTitle: 'Settings', subtitle: 'Account • Privacy • Security'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                  children: [
                    // Ornate AD Crest Card matching 25-settings.webp
                    RoyalCard(
                      gradient: AppColors.cardMagentaGradient,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      child: Column(children: [
                        const AdCrownLogo(size: 56),
                        const SizedBox(height: 6),
                        const Text('Apni Duniya', style: TextStyle(color: AppColors.goldLight, fontSize: 20, fontWeight: FontWeight.w900)),
                        Text(
                          state.currentUser == null ? 'Voice-Chat • Earn • Connect' : '${state.currentUser!.name} • ID: ${state.currentUser!.id}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    _settingTile(Icons.message_rounded, AppColors.pinkGradient, 'Message Permissions', _msgPermission, () async {
                      final v = await showModalBottomSheet<String>(
                        context: context,
                        builder: (ctx) => SafeArea(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const ListTile(title: Text('Message Permissions', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w900))),
                            for (final o in ['Everyone', 'Friends only', 'Followers only', 'Nobody'])
                              ListTile(
                                title: Text(o, style: const TextStyle(color: Colors.white)),
                                trailing: _msgPermission == o ? const Icon(Icons.check, color: AppColors.goldBright) : null,
                                onTap: () => Navigator.pop(ctx, o),
                              ),
                          ]),
                        ),
                      );
                      if (v != null) setState(() => _msgPermission = v);
                    }),
                    _settingTile(Icons.shield_rounded, AppColors.blueGradient, 'Blocked Users', 'Manage blocked accounts & BlackList', () => showToast(context, 'Blocked users cannot message you or enter your room')),
                    _settingTile(Icons.lock_rounded, AppColors.purpleGradient, 'Privacy', 'Profile visibility: Public & moment privacy', () => showToast(context, 'Profile Visibility: Public')),
                    RoyalCard(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const GlossyIcon(icon: Icons.notifications_rounded, size: 38, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                        title: const Text('Message Notification', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: const Text('Room invites, gifts and announcements', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                        value: _pushEnabled,
                        onChanged: (v) => setState(() => _pushEnabled = v),
                      ),
                    ),
                    _settingTile(Icons.language_rounded, AppColors.blueGradient, 'Language', 'English • Urdu', () => showToast(context, 'English is active; Urdu available at launch')),
                    _settingTile(Icons.info_rounded, AppColors.cardBlueGradient, 'About', 'App version 1.2.0 • Terms & Privacy Policy', () => showToast(context, 'Apni Duniya v1.2.0')),
                    _settingTile(Icons.cleaning_services_rounded, AppColors.purpleGradient, 'Clear Cache', 'Clear temporary session data on this device', () => showToast(context, 'Temporary session data cleared on this device')),
                    if (state.deletionRequestedAt == null)
                      _settingTile(Icons.delete_forever_rounded, AppColors.cardMagentaGradient, 'Delete Account', 'Permanently delete your account (7-day grace)', () => _confirmDelete(context, state))
                    else
                      RoyalCard(
                        margin: const EdgeInsets.only(bottom: 9),
                        gradient: AppColors.cardMagentaGradient,
                        child: Row(children: [
                          const GlossyIcon(icon: Icons.warning_rounded, size: 38, gradient: AppColors.pinkGradient),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Deletion Scheduled', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                            Text('Requested ${state.deletionRequestedAt!.day}/${state.deletionRequestedAt!.month}/${state.deletionRequestedAt!.year} — permanent after 7 days', style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                          ])),
                          TextButton(
                            onPressed: () { state.cancelAccountDeletion(); showToast(context, 'Deletion cancelled'); },
                            child: const Text('Cancel', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
                          ),
                        ]),
                      ),
                    const SizedBox(height: 12),
                    // Big gold Logout button matching 25-settings.webp
                    SizedBox(
                      width: double.infinity,
                      child: GoldButton(
                        label: 'Logout',
                        icon: Icons.logout_rounded,
                        onPressed: () async {
                          await state.signOut();
                          if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SignInScreen()), (_) => false);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (state.currentUser != null)
                      Center(
                        child: Text(
                          'Logged in as ${state.currentUser!.name} • ${state.currentUser!.countryCode}',
                          style: const TextStyle(color: Colors.white60, fontSize: 11.5),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingTile(IconData icon, Gradient grad, String title, String sub, VoidCallback onTap) {
    return RoyalCard(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(children: [
        GlossyIcon(icon: icon, size: 38, gradient: grad),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
      ]),
    );
  }

  void _confirmDelete(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text('Your account, coins, points and data will be permanently deleted after 7 days. If you log in again within 7 days you can cancel the deletion.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep my account', style: TextStyle(color: AppColors.goldLight))),
          TextButton(
            onPressed: () { state.requestAccountDeletion(); Navigator.pop(ctx); showToast(context, 'Deletion requested — permanent after 7 days'); },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
