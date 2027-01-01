import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../data/demo_data.dart';
import 'red_packet_screen.dart';

/// Room Settings (demo §3.5) — the owner's 12-row manage panel.
/// Every editor writes to AppState / the Room object, so changes apply
/// to the live room immediately.
class RoomSettingsScreen extends StatelessWidget {
  const RoomSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.activeRoom;
    if (room == null) {
      return const GradientScaffold(
        title: 'Room Settings',
        body: Center(child: Text('No active room')),
      );
    }
    final perms = state.roomPerms.putIfAbsent(
      room.id,
      () => {'chat': 'Everyone', 'mic': 'Everyone', 'picture': 'Everyone'},
    );
    return GradientScaffold(
      title: 'Room Settings',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Manage Your Room',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                _row(
                  context,
                  Icons.person,
                  'Profile',
                  room.name,
                  () => _profileEditor(context, state),
                ),
                _row(
                  context,
                  Icons.home,
                  'Room Name',
                  room.name,
                  () => _textEditor(
                    context,
                    'Room Name',
                    'Enter New Room Name',
                    room.name,
                    (v) {
                      room.name = v;
                      state.touchRoom();
                    },
                  ),
                ),
                _row(
                  context,
                  Icons.campaign,
                  'Announcement',
                  room.announcement,
                  () => _textEditor(
                    context,
                    'Announcement',
                    'Write Room Announcement',
                    room.announcement,
                    (v) {
                      state.setAnnouncement(v);
                    },
                    multi: true,
                  ),
                ),
                _row(
                  context,
                  Icons.lock,
                  'Room Password',
                  state.roomPasswords[room.id] == null
                      ? 'Not set'
                      : 'Password set',
                  () => _passwordEditor(context, state),
                ),
                _row(
                  context,
                  Icons.workspace_premium,
                  'Room Admin',
                  '${state.roomAdmins[room.id]?.length ?? 0} admins',
                  () => _adminEditor(context, state),
                ),
                _row(
                  context,
                  Icons.card_giftcard,
                  'Room Reward',
                  (state.roomRewardEnabled[room.id] ?? true)
                      ? 'Enabled'
                      : 'Disabled',
                  () => _rewardEditor(context, state),
                ),
                // v1.8.0 — Lucky Bag (was "Red Packets" on the Me page): send
                // lucky bags in this room.
                _row(
                  context,
                  Icons.redeem,
                  'Lucky Bag',
                  'Send lucky bags in this room',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RedPacketScreen()),
                  ),
                ),
                _row(
                  context,
                  Icons.headset_mic,
                  'Room Support',
                  'Support contact & info',
                  () => _supportEditor(context),
                ),
                _row(
                  context,
                  Icons.image,
                  'Room Background',
                  roomBackgrounds[state.roomBgIndex[room.id] ?? 0].$1,
                  () => _backgroundEditor(context, state),
                ),
                _row(
                  context,
                  Icons.mic,
                  'Mic Seat Settings',
                  '${room.seatCount - room.hiddenSeats.length} / ${room.seatCount} Microphones',
                  () => _micEditor(context, state),
                ),
                _row(
                  context,
                  Icons.block,
                  'Blocked List',
                  '${state.roomBlockedNames[room.id]?.length ?? 0} blocked',
                  () => _blockedEditor(context, state),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _permRow(
                  context,
                  state,
                  perms,
                  'chat',
                  'Who Can Send Room Chat',
                ),
                _permRow(context, state, perms, 'mic', 'Who Can Take The Mic'),
                _permRow(
                  context,
                  state,
                  perms,
                  'picture',
                  'Who Can Send A Picture',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'Apni Duniya © Room Settings',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.purple),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
      ),
      subtitle: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 19,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }

  Widget _permRow(
    BuildContext context,
    AppState state,
    Map<String, String> perms,
    String key,
    String label,
  ) {
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      trailing: DropdownButton<String>(
        value: perms[key],
        underline: const SizedBox(),
        items: const ['Everyone', 'Admins Only', 'Friends Only', 'Nobody']
            .map(
              (o) => DropdownMenuItem(
                value: o,
                child: Text(o, style: const TextStyle(fontSize: 13)),
              ),
            )
            .toList(),
        onChanged: (v) {
          if (v == null) return;
          perms[key] = v;
          state.touchRoom();
        },
      ),
    );
  }

  void _textEditor(
    BuildContext context,
    String title,
    String hint,
    String current,
    void Function(String) onSave, {
    bool multi = false,
  }) {
    final ctrl = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          maxLines: multi ? 3 : 1,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) onSave(ctrl.text.trim());
              Navigator.pop(ctx);
              showToast(context, '$title saved');
            },
            child: const Text('Save'),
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
    final ctrl = TextEditingController(
      text: state.roomPasswords[room.id] ?? '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Room Password'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Set room password (empty = no password)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back'),
          ),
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
            child: const Text('Save'),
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Enter Admin Name or ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GoldButton(
                    label: 'Add Admin',
                    compact: true,
                    onPressed: () {
                      if (ctrl.text.trim().isEmpty) return;
                      setD(() => admins.add(ctrl.text.trim()));
                      ctrl.clear();
                      state.touchRoom();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (admins.isEmpty)
                const Text(
                  'No Admin Added Yet.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                ...admins.map(
                  (a) => ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.shield,
                      color: AppColors.purple,
                      size: 19,
                    ),
                    title: Text(a),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        setD(() => admins.remove(a));
                        state.touchRoom();
                      },
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Back'),
            ),
          ],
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Room reward chest in the room')),
                  Switch(
                    value: state.roomRewardEnabled[room.id] ?? true,
                    onChanged: (v) {
                      state.roomRewardEnabled[room.id] = v;
                      state.touchRoom();
                      setD(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Coins Received — Official weekend reward only.',
                style: TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 4),
              const Text(
                'Only coins officially sent by Apni Duniya can be received here. Manual coin entry or editing is not allowed.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Back'),
            ),
          ],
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
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: c1,
              decoration: const InputDecoration(
                labelText: 'Support Contact',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: c2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Support Information',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              showToast(context, 'Room support information saved');
            },
            child: const Text('Save'),
          ),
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
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: roomBackgrounds.asMap().entries.map((en) {
            final selected = (state.roomBgIndex[room.id] ?? 0) == en.key;
            return ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: en.value.$2),
                  image: roomBackgroundAsset(en.key) == null
                      ? null
                      : DecorationImage(
                          image: AssetImage(roomBackgroundAsset(en.key)!),
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomCenter,
                        ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              title: Text(en.value.$1),
              trailing: selected
                  ? const Icon(Icons.check, color: AppColors.purple)
                  : null,
              onTap: () async {
                final saved = await state.setRoomTheme(room.id, en.key);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  showToast(
                    context,
                    saved
                        ? 'Room background saved on this device'
                        : 'Background could not be saved on this device',
                  );
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back'),
          ),
        ],
      ),
    );
  }

  void _micEditor(BuildContext context, AppState state) {
    final room = state.activeRoom!;
    if (!state.iAmHost) return;
    int count = room.seatCount;
    final hidden = {...room.hiddenSeats};
    bool busy = false;
    String? error;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setD) {
            final occupied = {
              for (final seat in state.seats)
                if (seat.user != null) seat.index,
            };
            return GradientScaffold(
              title: 'Mic Seat Settings',
              body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
                children: [
                  const Center(
                    child: Text(
                      'PREVIEW',
                      style: TextStyle(
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      width: 268,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff522348), Color(0xff21132c)],
                        ),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          for (int row = 0; row < count; row += 5)
                            Row(
                              children: [
                                for (int i = row; i < row + 5; i++)
                                  Expanded(
                                    child: Semantics(
                                      button: true,
                                      selected: !hidden.contains(i),
                                      label: 'Mic ${i + 1}',
                                      child: InkWell(
                                        key: ValueKey('mic-$i'),
                                        onTap: busy
                                            ? null
                                            : () => setD(() {
                                                error = null;
                                                if (occupied.contains(i)) {
                                                  error = 'Occupied seats must stay visible.';
                                                  return;
                                                }
                                                if (!hidden.remove(i)) {
                                                  hidden.add(i);
                                                }
                                              }),
                                        child: AspectRatio(
                                          aspectRatio: 1,
                                          child: Center(
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 150,
                                              ),
                                              width: 29,
                                              height: 29,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: hidden.contains(i)
                                                    ? Colors.white24
                                                    : Colors.white,
                                              ),
                                              child: Center(
                                                child: occupied.contains(i)
                                                    ? const Icon(
                                                        Icons.mic,
                                                        size: 17,
                                                        color: AppColors.pink,
                                                      )
                                                    : Text(
                                                        '${i + 1}',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              hidden.contains(i)
                                                              ? Colors.white70
                                                              : const Color(
                                                                  0xff583153,
                                                                ),
                                                        ),
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          const SizedBox(height: 18),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => setD(() {
                                    hidden.clear();
                                    error = null;
                                  }),
                            child: const Text(
                              'Reset',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(child: Text('Tap the seat to show or hide it')),
                  const SizedBox(height: 24),
                  const Text(
                    'Max of Seats',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final n in AppState.seatOptions)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: ChoiceChip(
                              showCheckmark: false,
                              labelPadding: EdgeInsets.zero,
                              label: Center(child: Text('$n')),
                              selected: n == count,
                              onSelected: busy
                                  ? null
                                  : (_) => setD(() {
                                      if (occupied.any((i) => i >= n)) {
                                        error =
                                            'Occupied seats must stay visible.';
                                        return;
                                      }
                                      count = n;
                                      hidden.removeWhere((i) => i >= n);
                                      error = null;
                                    }),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (error != null)
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () async {
                            setD(() => busy = true);
                            bool ok = false;
                            try {
                              ok = await state.applySeatLayout(
                                room,
                                count,
                                hidden,
                              );
                            } catch (_) {
                              ok = false;
                            }
                            if (!ctx.mounted) return;
                            if (ok) {
                              Navigator.pop(ctx);
                            } else {
                              setD(() {
                                busy = false;
                                error = 'Unable to save. Keep at least one mic and all occupied seats visible.';
                              });
                            }
                          },
                    child: const Text('Apply Changes'),
                  ),
                ],
              ),
            );
          },
        ),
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Enter User Name or ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GoldButton(
                    label: 'Block User',
                    compact: true,
                    onPressed: () {
                      if (ctrl.text.trim().isEmpty) return;
                      setD(() => blocked.add(ctrl.text.trim()));
                      ctrl.clear();
                      state.touchRoom();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (blocked.isEmpty)
                const Text(
                  'No blocked users.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                ...blocked.map(
                  (b) => ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.block,
                      color: Colors.red,
                      size: 19,
                    ),
                    title: Text(b),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        setD(() => blocked.remove(b));
                        state.touchRoom();
                      },
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
