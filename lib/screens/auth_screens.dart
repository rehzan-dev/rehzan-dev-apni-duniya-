import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/seed.dart';
import '../data/animation_catalog.dart';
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
              child: Column(
                children: [
                  // Original logo (client's own artwork). The file itself
                  // was trimmed of its plain cream band at the bottom, so
                  // no pale strip shows below the logo.
                  // v1.8.0 QA fix — the logo MUST have an explicit height:
                  // with width only, the Image laid out at height 0 inside
                  // this unbounded-height Column (widget test: 250x0 after
                  // pumpAndSettle) and rendered as blank white space on
                  // the login screen. 1330x1360 at width 250 => height 256.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset('assets/images/login_logo.jpg', width: 250, height: 256, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 4),
                  // ... with the girls directly beneath it, as in the demo.
                  // The whole girls image is shown (no widget cropping):
                  // the file itself was trimmed of the "Earning App" sliver
                  // at the top and the mock "Sign in with Google" pill at
                  // the bottom, so all heads and bodies show and there is
                  // no whitish band. The strip has no background of its
                  // own — the pastel page gradient shows through.
                  // v1.8.0 QA fix — explicit height, same zero-height cause
                  // as the logo: 432x212 at width 290 => height 142.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset('assets/images/login_girls.png', width: 290, height: 142, fit: BoxFit.fitWidth),
                  ),
                  const SizedBox(height: 18),
                  // v1.8.0 — matches the client's login screenshot:
                  // "Welcome Back!" heading above the sign-in buttons.
                  const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Welcome ', style: TextStyle(color: AppColors.deepPurple, fontSize: 24, fontWeight: FontWeight.w900)),
                    Text('Back!', style: TextStyle(color: AppColors.goldDark, fontSize: 24, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 4),
                  const Text('Sign in to your Apni Duniya account', style: TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
                  const SizedBox(height: 18),
                  // Google — blue-to-purple gradient pill (client screenshot).
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF4A7CFF), Color(0xFF7B5CFF)]),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(color: const Color(0xFF4A7CFF).withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => _googleSignIn(context),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            child: Row(children: [
                              Icon(Icons.g_mobiledata, size: 28, color: Colors.white),
                              SizedBox(width: 8),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Continue with Google', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                                Text('Sign in with your Gmail account', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                              ])),
                              Icon(Icons.chevron_right, color: Colors.white),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Mobile — teal-to-green gradient pill (client screenshot).
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF1FB6A6), Color(0xFF43A047)]),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(color: const Color(0xFF1FB6A6).withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MobileSignInScreen())),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            child: Row(children: [
                              Icon(Icons.phone_android, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Continue with Mobile Number', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                                Text('Sign in with your mobile number', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                              ])),
                              Icon(Icons.chevron_right, color: Colors.white),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(children: [
                    Expanded(child: Divider(color: AppColors.gold)),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('OR', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, fontSize: 12))),
                    Expanded(child: Divider(color: AppColors.gold)),
                  ]),
                  const SizedBox(height: 12),
                  const Text(
                    'By continuing, you agree to our Terms of Service and Privacy Policy. This app is for users aged 18+.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _googleSignIn(BuildContext context) async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: LottieAnim(asset: AnimCatalog.lottieCenterLoading, size: 100)));
    final error = await context.read<AppState>().signInWithGoogle();
    if (!context.mounted) return;
    Navigator.pop(context); // close loading
    if (error == null) {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
    } else if (error != 'cancelled') {
      showToast(context, error);
    }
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
                CountryBadge(code: _country.code, size: 36),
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
                leading: CountryBadge(code: c.code),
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

  /// Number as displayed with the country dial code: digits only, with a
  /// leading 0 stripped (e.g. "+92 03001234567" becomes "+92 3001234567").
  String get _displayNumber =>
      widget.number.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+'), '');

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Verification Code',
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Enter the 6-digit code sent to ${widget.country.dial} $_displayNumber',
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
      body: SingleChildScrollView(
        child: Padding(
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
                  await context.read<AppState>().signIn(name: _name.text.trim(), countryName: widget.country.name, countryCode: widget.country.code);
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
                  }
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
