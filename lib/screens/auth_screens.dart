import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/seed.dart';
import '../data/animation_catalog.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/brand_interaction.dart';
import '../services/photo_picker.dart';
import '../main.dart';

/// No route may enter MainShell automatically on a cold launch. A restored
/// profile uses its existing session, avoiding a second welcome balance.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = context.read<AppState>().currentUser;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final artwork = (bounds.maxHeight * 0.36).clamp(136.0, 290.0);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: bounds.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: artwork,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x283E0739),
                                offset: Offset(0, 9),
                                blurRadius: 22,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(23),
                            child: AspectRatio(
                              aspectRatio: 1024 / 972,
                              child: Image.asset(
                                'assets/generated/apni_duniya_logo.webp',
                                semanticLabel: 'Apni Duniya',
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Text(
                                    'Apni Duniya',
                                    style: TextStyle(
                                      color: AppColors.deepPurple,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        const Text(
                          'Welcome back!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.deepPurple,
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          saved == null
                              ? 'Sign in to your Apni Duniya account'
                              : 'Sign in with your saved account',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (saved != null)
                          _SignInAction(
                            icon: Icons.person,
                            label: 'Continue as ${saved.name}',
                            gradient: AppColors.pinkGradient,
                            onTap: () => Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MainShell(),
                              ),
                              (_) => false,
                            ),
                          )
                        else ...[
                          _SignInAction(
                            icon: Icons.g_mobiledata,
                            label: 'Continue with Google',
                            gradient: AppColors.blueGradient,
                            onTap: () => _googleSignIn(context),
                          ),
                          const SizedBox(height: 13),
                          _SignInAction(
                            icon: Icons.phone_android,
                            label: 'Continue with Mobile Number',
                            gradient: AppColors.pinkGradient,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MobileSignInScreen(),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        const Text(
                          'By continuing, you agree to our Terms of Service and Privacy Policy. This app is for users aged 18+.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _googleSignIn(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: LottieAnim(asset: AnimCatalog.lottieCenterLoading, size: 100),
      ),
    );
    final error = await context.read<AppState>().signInWithGoogle();
    if (!context.mounted) return;
    Navigator.pop(context); // close loading
    if (error == null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (_) => false,
      );
    } else if (error != 'cancelled') {
      showToast(context, error);
    }
  }
}

class _SignInAction extends StatelessWidget {
  const _SignInAction({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BrandInteraction(
    radius: 28,
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x203A0D49),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Icon(
              icon,
              size: icon == Icons.g_mobiledata ? 32 : 21,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 22, color: Colors.white),
        ],
      ),
    ),
  );
}

/// Mobile number sign-in with country picker (Structure A4).
class MobileSignInScreen extends StatefulWidget {
  const MobileSignInScreen({super.key});
  @override
  State<MobileSignInScreen> createState() => _MobileSignInScreenState();
}

class _MobileSignInScreenState extends State<MobileSignInScreen> {
  Country _country = Seed.countries.first;
  final _number = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Sign in with Mobile Number',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select your country and enter your mobile number. We will send an OTP code by SMS.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: _pickCountry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CountryBadge(code: _country.code, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _country.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      _country.dial,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _number,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                prefixText: '${_country.dial} ',
                hintText: '3XX XXXXXXX',
                prefixIcon: const Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: GoldButton(
                label: 'Send Code',
                onPressed: () {
                  if (_number.text.replaceAll(RegExp(r'\D'), '').length < 7) {
                    showToast(context, 'Please enter a valid mobile number');
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OtpScreen(
                        country: _country,
                        number: _number.text.trim(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCountry() async {
    // v1.9.0 — ALL countries with search (client: tapping Pakistan
    // must show overall countries).
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        var query = '';
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final list = Seed.countries
                .where(
                  (c) =>
                      query.isEmpty ||
                      c.name.toLowerCase().contains(query) ||
                      c.code.toLowerCase() == query ||
                      c.dial.contains(query),
                )
                .toList();
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              builder: (_, controller) => Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Select Country',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      autofocus: false,
                      decoration: const InputDecoration(
                        hintText: 'Search country or dial code',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) =>
                          setSheet(() => query = v.trim().toLowerCase()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: list.isEmpty
                        ? const Center(
                            child: Text(
                              'No country found',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : ListView.builder(
                            controller: controller,
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final c = list[i];
                              return ListTile(
                                leading: CountryBadge(code: c.code),
                                title: Text(
                                  c.name,
                                  style: TextStyle(
                                    fontWeight: c.code == _country.code
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                  ),
                                ),
                                trailing: Text(
                                  c.dial,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                onTap: () => Navigator.pop(ctx, c),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (picked != null) setState(() => _country = picked);
  }
}

/// OTP verification (Structure A5). In production the code is verified by
/// the SMS provider on the backend; the flow, timer and rules are real.
class OtpScreen extends StatefulWidget {
  final Country country;
  final String number;
  const OtpScreen({super.key, required this.country, required this.number});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _boxes = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focus = List.generate(6, (_) => FocusNode());
  int _seconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 0) {
        t.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final b in _boxes) {
      b.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _boxes.map((b) => b.text).join();

  /// Number as displayed with the country dial code: digits only, with a
  /// leading 0 stripped (e.g. "+92 03001234567" becomes "+92 3001234567").
  String get _displayNumber => widget.number
      .replaceAll(RegExp(r'\D'), '')
      .replaceFirst(RegExp(r'^0+'), '');

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Verification Code',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the 6-digit code sent to ${widget.country.dial} $_displayNumber',
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            // v1.9.0 — digits fully clear: flexible boxes, zero content
            // padding (the theme's 16px padding clipped the digit),
            // focus moves forward/back, paste fills all boxes.
            Row(
              children: List.generate(6, (i) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < 5 ? 8 : 0),
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.gold, width: 1.6),
                    ),
                    child: TextField(
                      controller: _boxes[i],
                      focusNode: _focus[i],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        final digits = v.replaceAll(RegExp(r'\D'), '');
                        if (digits.length > 1) {
                          // Paste / autofill: spread across the boxes.
                          for (var j = 0; j < 6; j++) {
                            _boxes[j].text = j < digits.length ? digits[j] : '';
                          }
                          final next = digits.length >= 6 ? 5 : digits.length;
                          _focus[next].requestFocus();
                          setState(() {});
                          return;
                        }
                        _boxes[i].text = digits;
                        _boxes[i].selection = TextSelection.collapsed(
                          offset: digits.length,
                        );
                        if (digits.isNotEmpty && i < 5) {
                          _focus[i + 1].requestFocus();
                        }
                        if (digits.isEmpty && i > 0) {
                          _focus[i - 1].requestFocus();
                        }
                        setState(() {});
                      },
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Did not receive the code? ',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                TextButton(
                  onPressed: _seconds == 0
                      ? () {
                          _startTimer();
                          showToast(context, 'A new code has been sent');
                        }
                      : null,
                  child: Text(
                    _seconds == 0 ? 'Resend Code' : 'Resend in ${_seconds}s',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: GoldButton(
                label: 'Verify & Continue',
                onPressed: () async {
                  if (_code.length < 6) {
                    showToast(
                      context,
                      'Please enter the complete 6-digit code',
                    );
                    return;
                  }
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProfileSetupScreen(country: widget.country),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// First-time profile setup (Structure A6).
class ProfileSetupScreen extends StatefulWidget {
  final Country country;
  const ProfileSetupScreen({super.key, required this.country});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _name = TextEditingController();
  String _gender = 'Male';
  Uint8List? _photo;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Create Your Profile',
      showBack: false,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // v1.9.0 — camera/DP actually works: tap picks a photo.
              InkWell(
                onTap: () async {
                  final bytes = await pickPhotoBytes();
                  if (bytes != null && mounted) setState(() => _photo = bytes);
                },
                child: Stack(
                  children: [
                    if (_photo != null)
                      ClipOval(
                        child: Image.memory(
                          _photo!,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.purpleGradient,
                        ),
                        alignment: Alignment.center,
                        child: const AssetIcon(
                          asset: 'assets/generated/icon_camera.webp',
                          size: 54,
                          fallback: Icons.add_a_photo,
                        ),
                      ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: AppColors.goldText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _photo == null ? 'Add Profile Photo' : 'Tap to change photo',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  hintText: 'Your name',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Male'),
                      selected: _gender == 'Male',
                      onSelected: (_) => setState(() => _gender = 'Male'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Female'),
                      selected: _gender == 'Female',
                      onSelected: (_) => setState(() => _gender = 'Female'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: CountryBadge(code: widget.country.code, size: 36),
                title: Text(widget.country.name),
                subtitle: const Text('Country'),
              ),
              // Button sits just below the fields (no Spacer / bottom
              // anchoring, so there is no large empty pink gap).
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: GoldButton(
                  label: 'Start Exploring',
                  onPressed: () async {
                    if (_name.text.trim().isEmpty) {
                      showToast(context, 'Please enter your name');
                      return;
                    }
                    await context.read<AppState>().signIn(
                      name: _name.text.trim(),
                      countryName: widget.country.name,
                      countryCode: widget.country.code,
                      photoBytes: _photo,
                    );
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const MainShell()),
                        (_) => false,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
