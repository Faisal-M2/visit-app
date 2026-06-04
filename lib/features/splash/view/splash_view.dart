import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with TickerProviderStateMixin {
  // Jellyfish float — gentle up/down bob + soft scale pulse
  late final AnimationController _jellyController;

  // Fade out at the end
  late final AnimationController _fadeOutController;
  late final Animation<double> _fadeOut;

  bool _didInit = false;
  bool _imagesLoaded = false;

  @override
  void initState() {
    super.initState();

    // Jellyfish floating — loops continuously
    _jellyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    // Fade out
    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeOutController, curve: Curves.easeIn),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _didInit = true;
      _precacheAndStart();
    }
  }

  Future<void> _precacheAndStart() async {
    final textLogoAsset = context.localeCode == 'ar'
        ? 'assets/logos/text-logo-ar.png'
        : 'assets/logos/text-logo-en.png';

    // Wait for BOTH images to fully load before showing anything
    await Future.wait([
      precacheImage(const AssetImage('assets/logos/App-icon.png'), context),
      precacheImage(AssetImage(textLogoAsset), context),
    ]);

    if (!mounted) return;
    setState(() {
      _imagesLoaded = true;
    });
    _startAnimation();
  }

  Future<void> _startAnimation() async {
    // Start jellyfish floating immediately
    _jellyController.repeat(reverse: true);

    // Hold for a while
    await Future.delayed(const Duration(milliseconds: 2500));

    // Stop floating and fade out
    _jellyController.stop();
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
    _jellyController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textLogoAsset = context.localeCode == 'ar'
        ? 'assets/logos/text-logo-ar.png'
        : 'assets/logos/text-logo-en.png';

    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: _fadeOut,
        builder: (context, child) => Opacity(
          opacity: _fadeOut.value,
          child: child,
        ),
        child: !_imagesLoaded ? const SizedBox.shrink() : Center(
          child: AnimatedBuilder(
            animation: _jellyController,
            builder: (context, child) {
              // Jellyfish bob: gentle vertical float
              final bobY = math.sin(_jellyController.value * math.pi) * 8;
              // Jellyfish pulse: subtle scale breathing
              final breathe =
                  1.0 + math.sin(_jellyController.value * math.pi) * 0.04;

              return Transform.translate(
                offset: Offset(0, -bobY),
                child: Transform.scale(
                  scale: breathe,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo
                Image.asset(
                  'assets/logos/App-icon.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 28),
                // Text logo
                Image.asset(
                  textLogoAsset,
                  width: 220,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
