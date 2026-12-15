import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../data/seed.dart';
import '../services/photo_picker.dart';

/// Profile Settings (demo §6.1): photo, nickname (max 30), gender,
/// birthday, country, bio — Save writes to AppState.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});
  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _bioCtrl;
  late String _gender;
  late String _birthday;
  late Country _country;
  bool _inited = false;

  // v1.9.0 — same full country list as sign-in.
  static const _countries = Seed.countries;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    _inited = true;
    final state = context.read<AppState>();
    final me = state.currentUser!;
    _nameCtrl = TextEditingController(text: me.name);
    _bioCtrl = TextEditingController(text: state.profileBio);
    _gender = state.profileGender;
    _birthday = state.profileBirthday;
    _country = _countries.where((c) => c.code == me.countryCode).firstOrNull ?? _countries.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    return GradientScaffold(
      title: 'Profile setting',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // v1.9.0 — DP camera actually picks and saves the photo.
        Center(child: InkWell(
          onTap: () async {
            final bytes = await pickPhotoBytes();
            if (bytes != null) {
              await state.setProfilePhoto(bytes);
              if (context.mounted) showToast(context, 'Profile photo updated');
            }
          },
          child: Stack(children: [
            UserAvatar(user: me, size: 96, showFrame: true, frameAsset: state.equippedFrameAsset),
            Positioned(
              right: 0, bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                child: const Icon(Icons.photo_camera, color: AppColors.goldText, size: 16),
              ),
            ),
          ]),
        )),
        const SizedBox(height: 18),
        _label('Nickname'),
        TextField(
          controller: _nameCtrl,
          maxLength: 30,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        _label('Gender'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.5))),
          child: DropdownButton<String>(
            value: _gender,
            isExpanded: true,
            underline: const SizedBox(),
            items: const ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => _gender = v ?? _gender),
          ),
        ),
        const SizedBox(height: 12),
        _label('Birthday'),
        InkWell(
          onTap: () async {
            final parts = _birthday.split('/');
            final initial = parts.length == 3 ? DateTime(int.tryParse(parts[2]) ?? 2000, int.tryParse(parts[1]) ?? 1, int.tryParse(parts[0]) ?? 1) : DateTime(2000);
            final picked = await showDatePicker(context: context, initialDate: initial, firstDate: DateTime(1950), lastDate: DateTime.now());
            if (picked != null) {
              setState(() => _birthday = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}');
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.5))),
            child: Row(children: [
              Text(_birthday, style: const TextStyle(fontSize: 15)),
              const Spacer(),
              const Icon(Icons.calendar_month, size: 19, color: AppColors.textMuted),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        _label('Country'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.5))),
          child: DropdownButton<Country>(
            value: _country,
            isExpanded: true,
            underline: const SizedBox(),
            items: _countries.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
            onChanged: (v) => setState(() => _country = v ?? _country),
          ),
        ),
        const SizedBox(height: 12),
        _label('Bio'),
        TextField(
          controller: _bioCtrl,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'Write something about yourself', filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: GoldButton(label: 'Save', onPressed: () {
            state.updateProfile(
              name: _nameCtrl.text,
              countryName: _country.name,
              countryCode: _country.code,
              gender: _gender,
              bio: _bioCtrl.text.trim(),
              birthday: _birthday,
            );
            showToast(context, 'Profile saved');
            Navigator.pop(context);
          }),
        ),
      ]),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
      );
}
