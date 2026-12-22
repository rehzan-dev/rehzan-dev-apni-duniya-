import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'auth_screens.dart';

/// Settings & safety (Structure Module Q), including message permissions,
/// blocked list, and account deletion with the 7-day permanent rule.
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
    return GradientScaffold(
      title: 'Settings',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Account', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: ListTile(
          leading: const Icon(Icons.person, color: AppColors.purple),
          title: const Text('Account'),
          subtitle: Text(state.currentUser == null ? '' : '${state.currentUser!.name} · ID: ${state.currentUser!.id}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showToast(context, 'Signed in with mobile number — Google sign-in connects with the client account'),
        )),
        const SizedBox(height: 14),
        const Text('Privacy', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          ListTile(
            leading: const Icon(Icons.message, color: AppColors.purple),
            title: const Text('Who can message me'),
            subtitle: Text(_msgPermission),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final v = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const ListTile(title: Text('Message Permissions', style: TextStyle(fontWeight: FontWeight.w800))),
                for (final o in ['Everyone', 'Friends only', 'Followers only', 'Nobody'])
                  ListTile(title: Text(o), trailing: _msgPermission == o ? const Icon(Icons.check, color: AppColors.purple) : null, onTap: () => Navigator.pop(ctx, o)),
              ])));
              if (v != null) setState(() => _msgPermission = v);
            },
          ),
          const Divider(height: 1),
          const ListTile(leading: Icon(Icons.block, color: AppColors.purple), title: Text('BlackList'), subtitle: Text('Users you have blocked cannot message you or enter your room'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          const ListTile(leading: Icon(Icons.visibility_off, color: AppColors.purple), title: Text('Block moment list'), subtitle: Text('People whose moments you have blocked'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          const ListTile(leading: Icon(Icons.visibility, color: AppColors.purple), title: Text('Profile Visibility'), subtitle: Text('Public'), trailing: Icon(Icons.chevron_right)),
        ])),
        const SizedBox(height: 14),
        const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: SwitchListTile(
          secondary: const Icon(Icons.notifications, color: AppColors.purple),
          title: const Text('Message notification'),
          subtitle: const Text('Room invites, gifts and official announcements'),
          value: _pushEnabled,
          onChanged: (v) => setState(() => _pushEnabled = v),
        )),
        const SizedBox(height: 14),
        const Text('General', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          const ListTile(leading: Icon(Icons.language, color: AppColors.purple), title: Text('Language'), subtitle: Text('English'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          const ListTile(leading: Icon(Icons.description, color: AppColors.purple), title: Text('Terms of Use'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          const ListTile(leading: Icon(Icons.privacy_tip, color: AppColors.purple), title: Text('Privacy Policy'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          const ListTile(leading: Icon(Icons.info, color: AppColors.purple), title: Text('Version'), subtitle: Text('Apni Duniya 2.3.0'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.cleaning_services, color: AppColors.purple),
            title: const Text('Clear cache'),
            subtitle: const Text('Temporary session data on this device'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showToast(context, 'Temporary session data cleared on this device'),
          ),
        ])),
        const SizedBox(height: 14),
        const Text('Demo', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          SwitchListTile(
            secondary: const Icon(Icons.admin_panel_settings, color: AppColors.purple),
            title: const Text('Demo: Manager access'),
            subtitle: const Text('Official permission simulation — Manager option shows only with this role'),
            value: state.isPkManager,
            onChanged: (v) => state.setPkManager(v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const AssetIcon(asset: 'assets/generated/icon_coins.webp', size: 34, fallback: Icons.monetization_on),
            title: const Text('Demo: Coin Seller access'),
            subtitle: const Text('Official permission simulation — Coin Seller Dashboard shows only with this role'),
            value: state.isCoinSeller,
            onChanged: (v) => state.setCoinSeller(v),
          ),
        ])),
        const SizedBox(height: 14),
        const Text('Danger Zone', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.danger)),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          if (state.deletionRequestedAt == null)
            ListTile(
              leading: const Icon(Icons.delete_forever, color: AppColors.danger),
              title: const Text('Delete My Account', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
              subtitle: const Text('Your account will be permanently deleted after 7 days. You can cancel within 7 days.'),
              onTap: () => _confirmDelete(context, state),
            )
          else
            ListTile(
              leading: const Icon(Icons.warning, color: AppColors.danger),
              title: const Text('Deletion scheduled', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Requested on ${state.deletionRequestedAt!.day}/${state.deletionRequestedAt!.month}/${state.deletionRequestedAt!.year} — permanent after 7 days'),
              trailing: TextButton(child: const Text('Cancel'), onPressed: () { state.cancelAccountDeletion(); showToast(context, 'Deletion cancelled'); }),
            ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Logout'),
            onTap: () async {
              await state.signOut();
              if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SignInScreen()), (_) => false);
            },
          ),
        ])),
      ]),
    );
  }

  void _confirmDelete(BuildContext context, AppState state) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Delete account?'),
      content: const Text('Your account, coins, points and data will be permanently deleted after 7 days. If you log in again within 7 days you can cancel the deletion.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep my account')),
        TextButton(onPressed: () { state.requestAccountDeletion(); Navigator.pop(ctx); showToast(context, 'Deletion requested — permanent after 7 days'); }, child: const Text('Delete', style: TextStyle(color: AppColors.danger))),
      ],
    ));
  }
}
