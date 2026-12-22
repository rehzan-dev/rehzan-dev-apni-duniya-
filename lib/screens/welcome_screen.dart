import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Hold the entire navigator offstage (unmounted) until the poster has
/// actually painted. The navigator starts on SignInScreen for every session.
class WelcomeGate extends StatefulWidget {
  const WelcomeGate({super.key, required this.navigator});

  final Widget navigator;
  static const poster = 'assets/generated/welcome_poster.webp';
  static const displayTime = Duration(seconds: 3);

  @override
  State<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends State<WelcomeGate> with WidgetsBindingObserver {
  Timer? _timer;
  bool _painted = false;
  bool _elapsed = false;
  bool _restored = false;
  bool _finished = false;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_restore());
  }

  Future<void> _restore() async {
    try {
      await context.read<AppState>().restoreSession();
    } catch (_) {
      // Storage may be unavailable, e.g. in a private browser window.
      debugPrint('Could not finish restoring local preferences.');
    }
    if (!mounted) return;
    _restored = true;
    _finishIfReady();
  }

  bool get _visible {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  void _onPosterFrame() {
    if (_painted) return;
    _painted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startTimer();
      unawaited(
        precacheImage(
          const AssetImage('assets/generated/apni_duniya_logo.webp'),
          context,
          onError: (_, _) {},
        ),
      );
    });
  }

  void _startTimer() {
    if (!_painted || !_visible || _timer != null || _finished) return;
    _timer = Timer(WelcomeGate.displayTime, () {
      _elapsed = true;
      _finishIfReady();
    });
  }

  void _finishIfReady() {
    if (!_elapsed || !_restored || !_visible || _finished) return;
    setState(() => _finished = true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_finished) return;
    if (state == AppLifecycleState.resumed) {
      _startTimer();
    } else {
      _timer?.cancel();
      _timer = null;
      _elapsed = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.launch,
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, 260),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _finished
            ? DecoratedBox(
                key: const ValueKey('app'),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: widget.navigator,
                  ),
                ),
              )
            : AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.light,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.welcomeGradient,
                  ),
                  child: SafeArea(
                    child: Center(
                      child: Image.asset(
                        WelcomeGate.poster,
                        key: ValueKey(_attempt),
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                        filterQuality: FilterQuality.high,
                        semanticLabel:
                            'Apni Duniya. Live Chat and Voice Room. '
                            'Our Success, Our Pride. Apni Duniya Earning App.',
                        frameBuilder: (_, child, frame, _) {
                          if (frame != null) _onPosterFrame();
                          return child;
                        },
                        errorBuilder: (_, _, _) => Center(
                          child: FilledButton.icon(
                            onPressed: () => setState(() => _attempt++),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reload welcome poster'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
