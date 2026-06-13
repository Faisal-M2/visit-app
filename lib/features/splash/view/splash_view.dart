import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _beatController;
  late final AnimationController _wordmarkController;
  late final AnimationController _fadeOutController;

  bool _didInit = false;

  @override
  void initState() {
    super.initState();

    // Gentle breathing pulse
    _beatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _wordmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _didInit = true;
      _startAnimation();
    }
  }

  Future<void> _startAnimation() async {
    _wordmarkController.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // Start breathing
    _beatController.repeat();

    // Hold for a bit then exit
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    await _fadeOutController.forward();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainTabsView(),
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _beatController.dispose();
    _wordmarkController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textLogoAsset = context.localeCode == 'ar'
        ? 'assets/logos/text-logo-ar.png'
        : 'assets/logos/text-logo-en.png';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _fadeOutController,
        builder: (context, child) {
          final v = Curves.easeIn.transform(_fadeOutController.value);
          return Opacity(opacity: 1.0 - v, child: child);
        },
        child: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _wordmarkController,
              _beatController,
            ]),
            builder: (context, child) {
              final fade =
                  Curves.easeOut.transform(_wordmarkController.value);
              final beat = _heartbeatCurve(_beatController.value);
              final textScale = 1.0 + 0.04 * beat;
              return Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: textScale,
                  child: child,
                ),
              );
            },
            child: SizedBox(
              width: 180,
              child: Image.asset(
                textLogoAsset,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Smooth sine breathing — like a jellyfish pulse.
/// t in [0, 1], returns 0..1.
double _heartbeatCurve(double t) {
  return (math.sin(t * 2 * math.pi - math.pi / 2) + 1) / 2;
}

