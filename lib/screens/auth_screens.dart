import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/seed.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/royal_ui.dart';
import '../main.dart';

/// Sign-in screen matched to 02-signin.webp: ornate gold frame, AD crown logo,
/// white Google pill, gold Mobile Number pill, and Country/Region selector card.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  Country _country = Seed.countries.first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const Spacer(),
                const AdCrownLogo(size: 86),
                const SizedBox(height: 12),
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Color(0xFFFFE58F), Color(0xFFF5B82E)],
                  ).createShader(b),
                  child: const Text(
                    'Apni Duniya',
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 0.6),
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Voice Chat  •  Earn Rewards', style: TextStyle(color: AppColors.goldLight, fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 22),
                const Text(
                  'Welcome to\nApni Duniya',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.15),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Connect, chat, and earn rewards\nthrough live voice rooms',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                const Spacer(),
                // Sign in with Google (white glossy pill matching 02-signin.webp)
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.goldLight, width: 1.5),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4))],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () => _googleSheet(context),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.g_mobiledata, size: 30, color: Color(0xFFDB4437)),
                              SizedBox(width: 8),
                              Text('Sign in with Google', style: TextStyle(color: Color(0xFF1F1F1F), fontSize: 15.5, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Sign in with Mobile Number (gold glossy pill matching 02-signin.webp)
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: 'Sign in with Mobile Number',
                    icon: Icons.phone_android_rounded,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MobileSignInScreen())),
                  ),
                ),
                const SizedBox(height: 14),
                // Country / Region selector card matching 02-signin.webp
                RoyalCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  onTap: _pickCountry,
                  child: Column(
                    children: [
                      const Text('Country / Region', style: TextStyle(color: AppColors.goldLight, fontSize: 11.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CountryBadge(code: _country.code, size: 32),
                          const SizedBox(width: 10),
                          Text('${_country.name} (${_country.dial})', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.goldLight, size: 22),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'By continuing, you agree to our Terms of Service • Privacy Policy.\nThis app is for users aged 18+.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, controller) => Column(children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Select Country', style: TextStyle(color: AppColors.goldLight, fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: Seed.countries.length,
              itemBuilder: (_, i) {
                final c = Seed.countries[i];
                return ListTile(
                  leading: CountryBadge(code: c.code, size: 34),
                  title: Text(c.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  trailing: Text(c.dial, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
                  onTap: () => Navigator.pop(ctx, c),
                );
              },
            ),
          ),
        ]),
      ),
    );
    if (picked != null) setState(() => _country = picked);
  }

  void _googleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Choose an account', style: TextStyle(color: AppColors.goldLight, fontSize: 18, fontWeight: FontWeight.w800)),
          const Text('to continue to Apni Duniya', style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 14),
          RoyalCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onTap: () async {
              Navigator.pop(ctx);
              await context.read<AppState>().signIn(name: 'Google User');
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
              }
            },
            child: const Row(children: [
              GlossyIcon(icon: Icons.person, size: 40, gradient: AppColors.pinkGradient),
              SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Continue with Google account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('Opens Google sign-in in production build', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]),
              ),
              Icon(Icons.chevron_right, color: AppColors.goldLight),
            ]),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

/// Mobile number sign-in with country picker (Royal Luxury style).
class MobileSignInScreen extends StatefulWidget {
  const MobileSignInScreen({super.key});
  @override
  State<MobileSignInScreen> createState() => _MobileSignInScreenState();
}

class _MobileSignInScreenState extends State<MobileSignInScreen> {
  Country _country = Seed.countries.first;
  final _number = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Mobile Sign In',
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Center(child: AdCrownLogo(size: 70)),
          const SizedBox(height: 16),
          const Text(
            'Select your country and enter your mobile number. We will send an OTP code by SMS.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13.5),
          ),
          const SizedBox(height: 18),
          RoyalCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: _pickCountry,
            child: Row(children: [
              CountryBadge(code: _country.code, size: 36),
              const SizedBox(width: 12),
              Expanded(child: Text(_country.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
              Text(_country.dial, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down, color: AppColors.goldLight),
            ]),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _number,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
            decoration: InputDecoration(
              prefixText: '${_country.dial} ',
              prefixStyle: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 16),
              hintText: '3XX XXXXXXX',
              prefixIcon: const Icon(Icons.phone_rounded),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: GoldButton(
              label: 'Send Code',
              icon: Icons.sms_rounded,
              onPressed: () {
                if (_number.text.replaceAll(RegExp(r'\D'), '').length < 7) {
                  showToast(context, 'Please enter a valid mobile number');
                  return;
                }
                Navigator.push(context, MaterialPageRoute(builder: (_) => OtpScreen(country: _country, number: _number.text.trim())));
              },
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, controller) => Column(children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('Select Country', style: TextStyle(color: AppColors.goldLight, fontSize: 18, fontWeight: FontWeight.w800))),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: Seed.countries.length,
              itemBuilder: (_, i) {
                final c = Seed.countries[i];
                return ListTile(
                  leading: CountryBadge(code: c.code, size: 34),
                  title: Text(c.name, style: const TextStyle(color: Colors.white)),
                  trailing: Text(c.dial, style: const TextStyle(color: AppColors.goldLight)),
                  onTap: () => Navigator.pop(ctx, c),
                );
              },
            ),
          ),
        ]),
      ),
    );
    if (picked != null) setState(() => _country = picked);
  }
}

/// OTP verification matched to 03-otp.webp: golden shield emblem, "Enter OTP",
/// 6 pink gold-rimmed digit boxes, resend timer, big gold Verify button, and security badge.
class OtpScreen extends StatefulWidget {
  final Country country;
  final String number;
  const OtpScreen({super.key, required this.country, required this.number});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _boxes = List.generate(6, (_) => TextEditingController());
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
    super.dispose();
  }

  String get _code => _boxes.map((b) => b.text).join();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.cardGlassGradient,
                          border: Border.all(color: AppColors.gold, width: 1.5),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, color: AppColors.goldLight, size: 16),
                      ),
                    ),
                    const Spacer(),
                    const AdCrownLogo(size: 56),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ],
                ),
                const SizedBox(height: 16),
                // Golden-bordered blue security shield matching 03-otp.webp
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.blueGradient,
                    border: Border.all(color: AppColors.goldLight, width: 2.5),
                    boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.45), blurRadius: 16)],
                  ),
                  child: const Icon(Icons.verified_user_rounded, color: AppColors.goldLight, size: 42),
                ),
                const SizedBox(height: 16),
                const Text('Enter OTP', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                  'Code sent to ${widget.country.dial} ${widget.number}',
                  style: const TextStyle(color: AppColors.goldLight, fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 22),
                // 6 Pink Gold-Rimmed OTP Digit Boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    return Container(
                      width: 46,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: AppColors.cardMagentaGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.goldLight, width: 1.8),
                        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: _boxes[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                        decoration: const InputDecoration(
                          counterText: '',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (v) {
                          if (v.isNotEmpty && i < 5) FocusScope.of(context).nextFocus();
                          if (v.isEmpty && i > 0) FocusScope.of(context).previousFocus();
                        },
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                TextButton.icon(
                  onPressed: _seconds == 0
                      ? () {
                          _startTimer();
                          showToast(context, 'A new code has been sent');
                        }
                      : null,
                  icon: const Icon(Icons.timer_outlined, color: AppColors.goldBright, size: 18),
                  label: Text(
                    _seconds == 0 ? 'Resend Code' : 'Resend code in 0:${_seconds.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: 'Verify',
                    onPressed: () async {
                      if (_code.length < 6) {
                        showToast(context, 'Please enter the complete 6-digit code');
                        return;
                      }
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileSetupScreen(country: widget.country)));
                    },
                  ),
                ),
                const Spacer(),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_rounded, color: AppColors.goldLight, size: 14),
                    SizedBox(width: 6),
                    Text('Your earnings are secured  •  Encrypted & Safe', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// First-time profile setup matched to 04-profile-setup.webp: AD header,
/// golden camera upload ring, Name input, Male/Female pills, Country, and Save & Continue.
class ProfileSetupScreen extends StatefulWidget {
  final Country country;
  const ProfileSetupScreen({super.key, required this.country});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _name = TextEditingController();
  final _dob = TextEditingController();
  String _gender = 'Male';

  @override
  void dispose() {
    _name.dispose();
    _dob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RoyalBackground(
        showGoldFrame: true,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Column(
              children: [
                const RoyalBrandHeader(showBack: false, subtitle: 'Voice · Chat · Earn · Connect'),
                const SizedBox(height: 10),
                const Text('Create Your Profile', style: TextStyle(color: AppColors.goldLight, fontSize: 23, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                const Text('Tell us about yourself to get started', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                const SizedBox(height: 18),
                // Golden Camera Upload Ring matching 04-profile-setup.webp
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldBorderGradient,
                        boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.45), blurRadius: 18)],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.cardGlassGradient),
                        child: const Icon(Icons.photo_camera_rounded, color: AppColors.goldLight, size: 48),
                      ),
                    ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.pinkGradient,
                        border: Border.all(color: AppColors.goldLight, width: 1.5),
                      ),
                      child: const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 17),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Your Name', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _name,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(hintText: 'Enter your name', prefixIcon: Icon(Icons.person_rounded)),
                ),
                const SizedBox(height: 14),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Gender', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _genderPill('Male', Icons.male_rounded)),
                    const SizedBox(width: 12),
                    Expanded(child: _genderPill('Female', Icons.female_rounded)),
                  ],
                ),
                const SizedBox(height: 14),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Date of Birth (Optional)', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _dob,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(hintText: 'DD / MM / YYYY', prefixIcon: Icon(Icons.calendar_month_rounded)),
                ),
                const SizedBox(height: 14),
                RoyalCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(children: [
                    CountryBadge(code: widget.country.code, size: 34),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(widget.country.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        const Text('Selected Country', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                      ]),
                    ),
                    Text(widget.country.dial, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
                  ]),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: 'Save & Continue',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () async {
                      if (_name.text.trim().isEmpty) {
                        showToast(context, 'Please enter your name');
                        return;
                      }
                      await context.read<AppState>().signIn(name: _name.text.trim(), countryName: widget.country.name, countryCode: widget.country.code);
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 10),
                const Text('You can edit this later in your profile settings', style: TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _genderPill(String label, IconData icon) {
    final active = _gender == label;
    return InkWell(
      onTap: () => setState(() => _gender = label),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          gradient: active ? AppColors.pinkGradient : AppColors.cardGlassGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: active ? AppColors.goldLight : AppColors.gold.withOpacity(0.5), width: active ? 2 : 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
