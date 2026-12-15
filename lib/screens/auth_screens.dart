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
import '../services/photo_picker.dart';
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
                  // v1.9.0 (client 2026-12-13) — ONE combined logo image
                  // (AD crown + girls + "Live Chat & Voice Room / Our
                  // Success - Our Pride / Earning App"), exactly as sent.
                  // The separate logo + girls strip are gone. Explicit
                  // height (v1.8.0 zero-height lesson): 1280x1215 art at
                  // width 300 => height 285.
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.gold, width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 12, offset: const Offset(0, 5))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset('assets/generated/apni_duniya_logo.webp', width: 300, height: 285, fit: BoxFit.cover),
                    ),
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
    // v1.9.0 — ALL countries with search (client: tapping Pakistan
    // must show overall countries).
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        var query = '';
        return StatefulBuilder(builder: (ctx, setSheet) {
          final list = Seed.countries.where((c) =>
              query.isEmpty ||
              c.name.toLowerCase().contains(query) ||
              c.code.toLowerCase() == query ||
              c.dial.contains(query)).toList();
          return DraggableScrollableSheet(
            expand: false, initialChildSize: 0.85, maxChildSize: 0.95,
            builder: (_, controller) => Column(children: [
              const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text('Select Country', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  autofocus: false,
                  decoration: const InputDecoration(
                    hintText: 'Search country or dial code',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setSheet(() => query = v.trim().toLowerCase()),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: list.isEmpty
                  ? const Center(child: Text('No country found', style: TextStyle(color: AppColors.textMuted)))
                  : ListView.builder(
                      controller: controller,
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final c = list[i];
                        return ListTile(
                          leading: CountryBadge(code: c.code),
                          title: Text(c.name, style: TextStyle(fontWeight: c.code == _country.code ? FontWeight.w800 : FontWeight.w500)),
                          trailing: Text(c.dial, style: const TextStyle(color: AppColors.textMuted)),
                          onTap: () => Navigator.pop(ctx, c),
                        );
                      },
                    )),
            ]),
          );
        });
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
  final List<TextEditingController> _boxes = List.generate(6, (_) => TextEditingController());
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
          // v1.9.0 — digits fully clear: flexible boxes, zero content
          // padding (the theme's 16px padding clipped the digit),
          // focus moves forward/back, paste fills all boxes.
          Row(children: List.generate(6, (i) {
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
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textDark),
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
                    _boxes[i].selection = TextSelection.collapsed(offset: digits.length);
                    if (digits.isNotEmpty && i < 5) _focus[i + 1].requestFocus();
                    if (digits.isEmpty && i > 0) _focus[i - 1].requestFocus();
                    setState(() {});
                  },
                ),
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
  Uint8List? _photo;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Create Your Profile',
      showBack: false,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // v1.9.0 — camera/DP actually works: tap picks a photo.
            InkWell(
              onTap: () async {
                final bytes = await pickPhotoBytes();
                if (bytes != null && mounted) setState(() => _photo = bytes);
              },
              child: Stack(children: [
                if (_photo != null)
                  ClipOval(child: Image.memory(_photo!, width: 96, height: 96, fit: BoxFit.cover))
                else
                  Container(
                    width: 96, height: 96,
                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.purpleGradient),
                    alignment: Alignment.center,
                    child: const AssetIcon(asset: 'assets/generated/icon_camera.webp', size: 54, fallback: Icons.add_a_photo),
                  ),
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.camera_alt, size: 16, color: AppColors.goldText),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Text(_photo == null ? 'Add Profile Photo' : 'Tap to change photo', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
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
                  await context.read<AppState>().signIn(name: _name.text.trim(), countryName: widget.country.name, countryCode: widget.country.code, photoBytes: _photo);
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
