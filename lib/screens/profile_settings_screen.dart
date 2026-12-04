import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';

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

  static const _countries = <Country>[
    Country('Pakistan', 'PK', '+92'), Country('India', 'IN', '+91'),
    Country('United States', 'US', '+1'), Country('United Kingdom', 'GB', '+44'),
    Country('United Arab Emirates', 'AE', '+971'), Country('Saudi Arabia', 'SA', '+966'),
    Country('Bangladesh', 'BD', '+880'), Country('Turkey', 'TR', '+90'),
    Country('Canada', 'CA', '+1'), Country('Australia', 'AU', '+61'),
    Country('Other', 'OT', '+'),
  ];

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
        Center(child: Stack(children: [
          UserAvatar(user: me, size: 96, showFrame: true),
          Positioned(
            right: 0, bottom: 0,
            child: InkWell(
              onTap: () => showToast(context, 'Photo upload connects to storage in the production build'),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(color: AppColors.goldBright, shape: BoxShape.circle),
                child: const Icon(Icons.photo_camera, color: Colors.white, size: 16),
              ),
            ),
          ),
        ])),
        const SizedBox(height: 18),
        _label('Nickname'),
        TextField(
          controller: _nameCtrl,
          maxLength: 30,
          decoration: const InputDecoration(filled: true, fillColor: AppColors.cardDeep, border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        _label('Gender'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(gradient: AppColors.cardGlassGradient, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.4)),
          child: DropdownButton<String>(dropdownColor: AppColors.royalIndigo, style: const TextStyle(color: Colors.white), 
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
            decoration: BoxDecoration(gradient: AppColors.cardGlassGradient, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.4)),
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
          decoration: BoxDecoration(gradient: AppColors.cardGlassGradient, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withOpacity(0.75), width: 1.4)),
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
          decoration: const InputDecoration(hintText: 'Write something about yourself', filled: true, fillColor: AppColors.cardDeep, border: OutlineInputBorder()),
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
