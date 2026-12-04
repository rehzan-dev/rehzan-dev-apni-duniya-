import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import '../data/demo_data.dart';

/// Room Settings matched to 22-my-room.webp: AD header, gold-framed Room Title card
/// with edit badge, "Room Settings" crown heading, dark gold-bordered setting tiles,
/// permission controls, and big gold "Open My Room" button at bottom.
class RoomSettingsScreen extends StatelessWidget {
  const RoomSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) return const GradientScaffold(title: 'Room Settings', body: Center(child: Text('No active room', style: TextStyle(color: Colors.white))));
    final perms = state.roomPerms.putIfAbsent(room.id, () => {'chat': 'Everyone', 'mic': 'Everyone', 'picture': 'Everyone'});

    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Column(
            children: [
              const RoyalBrandHeader(subtitle: 'Voice-Chat • Earn • Connect'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    // Hero Room Name card matching 22-my-room.webp ("My Sweet Room")
                    RoyalCard(
                      gradient: AppColors.cardMagentaGradient,
                      padding: const EdgeInsets.all(14),
                      onTap: () => _textEditor(context, 'Room Name', 'Enter New Room Name', room.name, (v) {
                        room.name = v;
                        state.touchRoom();
                      }),
                      child: Row(children: [
                        const GlossyIcon(icon: Icons.home_rounded, size: 46, gradient: AppColors.blueGradient),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(room.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                            Text('ID: ${room.id} • ${room.online} online', style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                        const GlossyIcon(icon: Icons.edit_rounded, size: 34, gradient: AppColors.goldGradient, color: AppColors.textOnGold),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    const RoyalSectionHeader(title: 'Room Settings', icon: Icons.workspace_premium_rounded),
                    const SizedBox(height: 10),
                    _settingCard(context, Icons.mic_rounded, AppColors.pinkGradient, 'Mic Seats ${room.seatCount}', 'Tap to change microphone count', () => _micEditor(context, state)),
                    _settingCard(context, Icons.lock_rounded, AppColors.blueGradient, 'Room Password', state.roomPasswords[room.id] == null ? 'Not set (Unlocked)' : 'Password protected', () => _passwordEditor(context, state)),
                    _settingCard(context, Icons.campaign_rounded, AppColors.cardMagentaGradient, 'Welcome Message', room.announcement, () => _textEditor(context, 'Announcement', 'Write Room Announcement', room.announcement, (v) {
                          room.announcement = v;
                          state.touchRoom();
                        }, multi: true)),
                    _settingCard(context, Icons.person_rounded, AppColors.purpleGradient, 'Profile', room.name, () => _profileEditor(context, state)),
                    _settingCard(context, Icons.workspace_premium_rounded, AppColors.goldGradient, 'Room Admin', '${state.roomAdmins[room.id]?.length ?? 0} admins', () => _adminEditor(context, state)),
                    _settingCard(context, Icons.card_giftcard_rounded, AppColors.pinkGradient, 'Room Reward', (state.roomRewardEnabled[room.id] ?? true) ? 'Enabled' : 'Disabled', () => _rewardEditor(context, state)),
                    _settingCard(context, Icons.image_rounded, AppColors.blueGradient, 'Room Background', roomBackgrounds[state.roomBgIndex[room.id] ?? 0].$1, () => _backgroundEditor(context, state)),
                    _settingCard(context, Icons.headset_mic_rounded, AppColors.purpleGradient, 'Room Support', 'Support contact & info', () => _supportEditor(context)),
                    _settingCard(context, Icons.block_rounded, AppColors.cardMagentaGradient, 'Blocked List', '${state.roomBlockedNames[room.id]?.length ?? 0} blocked', () => _blockedEditor(context, state)),
                    const SizedBox(height: 10),
                    const RoyalSectionHeader(title: 'Permissions', icon: Icons.shield_rounded),
                    const SizedBox(height: 8),
                    RoyalCard(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Column(children: [
                        _permRow(context, state, perms, 'chat', 'Who Can Send Room Chat'),
                        const Divider(height: 1),
                        _permRow(context, state, perms, 'mic', 'Who Can Take The Mic'),
                        const Divider(height: 1),
                        _permRow(context, state, perms, 'picture', 'Who Can Send A Picture'),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: GoldButton(
                        label: 'Open My Room',
                        icon: Icons.mic_rounded,
                        onPressed: () => Navigator.pop(context),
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

  Widget _settingCard(BuildContext context, IconData icon, Gradient grad, String title, String value, VoidCallback onTap) {
    return RoyalCard(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(children: [
        GlossyIcon(icon: icon, size: 38, gradient: grad),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.goldLight),
      ]),
    );
  }

  Widget _permRow(BuildContext context, AppState state, Map<String, String> perms, String key, String label) {
    return ListTile(
      dense: true,
      title: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5)),
      trailing: DropdownButton<String>(
        value: perms[key],
        dropdownColor: AppColors.royalIndigo,
        style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 12.5),
        underline: const SizedBox(),
        items: const ['Everyone', 'Admins Only', 'Friends Only', 'Nobody'].map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: (v) {
          if (v == null) return;
          perms[key] = v;
          state.touchRoom();
        },
      ),
    );
  }

  void _textEditor(BuildContext context, String title, String hint, String current, void Function(String) onSave, {bool multi = false}) {
    final ctrl = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, maxLines: multi ? 3 : 1, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) onSave(ctrl.text.trim());
              Navigator.pop(ctx);
              showToast(context, '$title saved');
            },
            child: const Text('Save', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _profileEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    _textEditor(context, 'Profile', 'Profile Name', room.name, (v) {
      room.name = v;
      state.touchRoom();
    });
  }

  void _passwordEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    final ctrl = TextEditingController(text: state.roomPasswords[room.id] ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Room Password'),
        content: TextField(controller: ctrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Set room password (empty = unlocked)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) {
                state.roomPasswords.remove(room.id);
              } else {
                state.roomPasswords[room.id] = ctrl.text.trim();
              }
              state.touchRoom();
              Navigator.pop(ctx);
              showToast(context, 'Room password updated');
            },
            child: const Text('Save', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _adminEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    final admins = state.roomAdmins.putIfAbsent(room.id, () => []);
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Room Admin'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Admin Name or ID'))),
              const SizedBox(width: 8),
              GoldButton(
                label: 'Add',
                compact: true,
                onPressed: () {
                  if (ctrl.text.trim().isEmpty) return;
                  setD(() => admins.add(ctrl.text.trim()));
                  ctrl.clear();
                  state.touchRoom();
                },
              ),
            ]),
            const SizedBox(height: 10),
            if (admins.isEmpty)
              const Text('No Admin Added Yet.', style: TextStyle(color: AppColors.textMuted))
            else
              ...admins.map((a) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.shield, color: AppColors.goldBright, size: 19),
                    title: Text(a, style: const TextStyle(color: Colors.white)),
                    trailing: IconButton(icon: const Icon(Icons.close, size: 18, color: Colors.white70), onPressed: () { setD(() => admins.remove(a)); state.touchRoom(); }),
                  )),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: AppColors.goldLight)))],
        ),
      ),
    );
  }

  void _rewardEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Room Reward'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Room reward chest in the room', style: TextStyle(color: Colors.white))),
              Switch(
                value: state.roomRewardEnabled[room.id] ?? true,
                onChanged: (v) {
                  state.roomRewardEnabled[room.id] = v;
                  state.touchRoom();
                  setD(() {});
                },
              ),
            ]),
            const SizedBox(height: 8),
            const Text('Coins Received — Official weekend reward only.', style: TextStyle(color: AppColors.goldLight, fontSize: 12.5)),
            const SizedBox(height: 4),
            const Text('Only coins officially sent by Apni Duniya can be received here.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: AppColors.goldLight)))],
        ),
      ),
    );
  }

  void _supportEditor(BuildContext context) {
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Room Support'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: c1, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Support Contact')),
          const SizedBox(height: 10),
          TextField(controller: c2, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Support Information')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: Colors.white70))),
          TextButton(onPressed: () { Navigator.pop(ctx); showToast(context, 'Room support information saved'); }, child: const Text('Save', style: TextStyle(color: AppColors.goldLight))),
        ],
      ),
    );
  }

  void _backgroundEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Room Background'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: roomBackgrounds.asMap().entries.map((en) {
            final selected = (state.roomBgIndex[room.id] ?? 0) == en.key;
            return ListTile(
              leading: Container(width: 40, height: 40, decoration: BoxDecoration(gradient: LinearGradient(colors: en.value.$2), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.gold))),
              title: Text(en.value.$1, style: const TextStyle(color: Colors.white)),
              trailing: selected ? const Icon(Icons.check, color: AppColors.goldBright) : null,
              onTap: () {
                state.roomBgIndex[room.id] = en.key;
                state.touchRoom();
                Navigator.pop(ctx);
                showToast(context, 'Room background applied');
              },
            );
          }).toList(),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: AppColors.goldLight)))],
      ),
    );
  }

  void _micEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Number of Mic'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [5, 10, 15, 20, 25, 30].map((n) => ListTile(
                title: Text('$n Microphones', style: const TextStyle(color: Colors.white)),
                trailing: room.seatCount == n ? const Icon(Icons.check, color: AppColors.goldBright) : null,
                onTap: () {
                  state.setSeatCount(n);
                  Navigator.pop(ctx);
                  showToast(context, 'Room now has $n microphones');
                },
              )).toList(),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: AppColors.goldLight)))],
      ),
    );
  }

  void _blockedEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    final blocked = state.roomBlockedNames.putIfAbsent(room.id, () => []);
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Blocked List'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'User Name or ID'))),
              const SizedBox(width: 8),
              GoldButton(
                label: 'Block',
                compact: true,
                onPressed: () {
                  if (ctrl.text.trim().isEmpty) return;
                  setD(() => blocked.add(ctrl.text.trim()));
                  ctrl.clear();
                  state.touchRoom();
                },
              ),
            ]),
            const SizedBox(height: 10),
            if (blocked.isEmpty)
              const Text('No blocked users.', style: TextStyle(color: AppColors.textMuted))
            else
              ...blocked.map((b) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.block, color: AppColors.danger, size: 19),
                    title: Text(b, style: const TextStyle(color: Colors.white)),
                    trailing: IconButton(icon: const Icon(Icons.close, size: 18, color: Colors.white70), onPressed: () { setD(() => blocked.remove(b)); state.touchRoom(); }),
                  )),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back', style: TextStyle(color: AppColors.goldLight)))],
        ),
      ),
    );
  }
}
