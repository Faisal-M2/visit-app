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
  // Phase 1: Logo comes from behind the screen (tiny → full size)
  late final AnimationController _enterController;
  late final Animation<double> _enterScale;
  late final Animation<double> _enterOpacity;

  // Phase 2: Jellyfish float — gentle up/down bob + soft scale pulse
  late final AnimationController _jellyController;

  // Phase 3: Text logo fades in
  late final AnimationController _textController;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  // Phase 4: Fade out
  late final AnimationController _fadeOutController;
  late final Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    // Phase 1: Emerge from behind screen (0 → 1000ms)
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    // Start from 0 scale (far behind) → 1.0 (arrived)
    _enterScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _enterController, curve: Curves.easeOutCubic),
    );
    _enterOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _enterController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Phase 2: Jellyfish floating — loops continuously
    _jellyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    // Phase 3: Text logo
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );

    // Phase 4: Fade out
    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeOutController, curve: Curves.easeIn),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    // Logo emerges from behind
    _enterController.forward();

    await Future.delayed(const Duration(milliseconds: 800));

    // Start jellyfish floating
    _jellyController.repeat(reverse: true);

    // Text appears
    await Future.delayed(const Duration(milliseconds: 200));
    _textController.forward();

    // Hold and let it float
    await Future.delayed(const Duration(milliseconds: 1800));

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
    _enterController.dispose();
    _jellyController.dispose();
    _textController.dispose();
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
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo with jellyfish motion
              AnimatedBuilder(
                animation: Listenable.merge([
                  _enterController,
                  _jellyController,
                ]),
                builder: (context, _) {
                  // Jellyfish bob: gentle vertical float
                  final bobY = math.sin(_jellyController.value * math.pi) * 8;
                  // Jellyfish pulse: subtle scale breathing
                  final breathe =
                      1.0 + math.sin(_jellyController.value * math.pi) * 0.04;

                  return Transform.translate(
                    offset: Offset(0, -bobY),
                    child: Transform.scale(
                      scale: _enterScale.value * breathe,
                      child: Opacity(
                        opacity: _enterOpacity.value,
                        child: Image.asset(
                          'assets/logos/App-icon.png',
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              // Text logo
              AnimatedBuilder(
                animation: _textController,
                builder: (context, _) {
                  return SlideTransition(
                    position: _textSlide,
                    child: Opacity(
                      opacity: _textOpacity.value,
                      child: Image.asset(
                        textLogoAsset,
                        width: 220,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
