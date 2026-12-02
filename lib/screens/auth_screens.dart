import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/seed.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../main.dart';

/// Sign-in screen: Google + Mobile number (Structure Module A).
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 96, height: 96,
                  decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.goldGradient),
                  child: const Icon(Icons.public, size: 54, color: AppColors.deepPurple),
                ),
                const SizedBox(height: 18),
                const Text('Welcome to Apni Duniya!', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Connect • Chat • Enjoy', style: TextStyle(color: AppColors.goldLight, fontSize: 14)),
                const Spacer(),
                // Google
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.textDark),
                    icon: const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
                    label: const Text('Sign in with Google'),
                    onPressed: () => _googleSheet(context),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: 'Sign in with Mobile Number',
                    icon: Icons.phone_android,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MobileSignInScreen())),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'By continuing you agree to the Terms of Use and Privacy Policy. This app is for users aged 18+.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _googleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Choose an account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const Text('to continue to Apni Duniya', style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 12),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: const Text('Continue with Google account'),
            subtitle: const Text('Opens Google sign-in in production build'),
            onTap: () async {
              Navigator.pop(ctx);
              await context.read<AppState>().signIn(name: 'Google User');
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
              }
            },
          ),
        ]),
      ),
    );
  }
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
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Sign in with Mobile Number',
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Select your country and enter your mobile number. We will send an OTP code by SMS.',
              style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 18),
          InkWell(
            onTap: _pickCountry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Text(_country.flag, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(child: Text(_country.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text(_country.dial, style: const TextStyle(color: AppColors.textMuted)),
                const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _number,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(prefixText: '${_country.dial} ', hintText: '3XX XXXXXXX', prefixIcon: const Icon(Icons.phone)),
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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false, initialChildSize: 0.7,
        builder: (_, controller) => Column(children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('Select Country', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
          Expanded(child: ListView.builder(
            controller: controller,
            itemCount: Seed.countries.length,
            itemBuilder: (_, i) {
              final c = Seed.countries[i];
              return ListTile(
                leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                title: Text(c.name),
                trailing: Text(c.dial),
                onTap: () => Navigator.pop(ctx, c),
              );
            },
          )),
        ]),
      ),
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
    return GradientScaffold(
      title: 'Verification Code',
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Enter the 6-digit code sent to ${widget.country.dial} ${widget.number}',
              style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(6, (i) {
            return SizedBox(
              width: 48, height: 56,
              child: TextField(
                controller: _boxes[i],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                decoration: const InputDecoration(counterText: ''),
                onChanged: (v) {
                  if (v.isNotEmpty && i < 5) FocusScope.of(context).nextFocus();
                  if (v.isEmpty && i > 0) FocusScope.of(context).previousFocus();
                },
              ),
            );
          })),
          const SizedBox(height: 18),
          Row(children: [
            const Text('Did not receive the code? ', style: TextStyle(color: AppColors.textMuted)),
            TextButton(
              onPressed: _seconds == 0 ? () { _startTimer(); showToast(context, 'A new code has been sent'); } : null,
              child: Text(_seconds == 0 ? 'Resend Code' : 'Resend in ${_seconds}s'),
            ),
          ]),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: GoldButton(
              label: 'Verify & Continue',
              onPressed: () async {
                if (_code.length < 6) {
                  showToast(context, 'Please enter the complete 6-digit code');
                  return;
                }
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileSetupScreen(country: widget.country)));
              },
            ),
          ),
        ]),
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

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Create Your Profile',
      showBack: false,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const CircleAvatar(radius: 44, backgroundColor: AppColors.purple, child: Icon(Icons.add_a_photo, color: Colors.white, size: 30)),
          const SizedBox(height: 8),
          const Text('Add Profile Photo', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 20),
          TextField(controller: _name, decoration: const InputDecoration(hintText: 'Your name', prefixIcon: Icon(Icons.person))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: ChoiceChip(label: const Text('Male'), selected: _gender == 'Male', onSelected: (_) => setState(() => _gender = 'Male'))),
            const SizedBox(width: 10),
            Expanded(child: ChoiceChip(label: const Text('Female'), selected: _gender == 'Female', onSelected: (_) => setState(() => _gender = 'Female'))),
          ]),
          const SizedBox(height: 8),
          ListTile(
            leading: Text(widget.country.flag, style: const TextStyle(fontSize: 22)),
            title: Text(widget.country.name),
            subtitle: const Text('Country'),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: GoldButton(
              label: 'Start Exploring',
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
        ]),
      ),
    );
  }
}
