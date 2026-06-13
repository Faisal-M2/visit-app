import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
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
      // Decode the backdrop before first paint so it never flashes in.
      precacheImage(const AssetImage(_backgroundAsset), context);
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Transparent system bars so the photo runs edge-to-edge behind the
      // status bar / Dynamic Island instead of a navy strip.
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: AnimatedBuilder(
          animation: _fadeOutController,
          builder: (context, child) {
            final v = Curves.easeIn.transform(_fadeOutController.value);
            return Opacity(opacity: 1.0 - v, child: child);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // BoxFit.cover scales the photo to fill any aspect ratio,
              // cropping the overflow — no letterbox bars on any screen size.
              Positioned.fill(
                child: Image.asset(_backgroundAsset, fit: BoxFit.cover),
              ),
              Center(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _wordmarkController,
                    _beatController,
                  ]),
                  builder: (context, child) {
                    final fade = Curves.easeOut.transform(
                      _wordmarkController.value,
                    );
                    final beat = _heartbeatCurve(_beatController.value);
                    final textScale = 1.0 + 0.04 * beat;
                    return Opacity(
                      opacity: fade,
                      child: Transform.scale(scale: textScale, child: child),
                    );
                  },
                  // Combined Arabic-above-English wordmark, same as the home
                  // app bar — shown regardless of the active locale.
                  child: SizedBox(
                    width: 240,
                    child: Image.asset(
                      'assets/logos/Logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Locally-bundled, WebP-compressed splash backdrop. Bundled (not fetched)
/// so the first screen paints instantly and works offline.
const String _backgroundAsset = 'assets/images/splash-bg.webp';

/// Smooth sine breathing — like a jellyfish pulse.
/// t in [0, 1], returns 0..1.
double _heartbeatCurve(double t) {
  return (math.sin(t * 2 * math.pi - math.pi / 2) + 1) / 2;
}
