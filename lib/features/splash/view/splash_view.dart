import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

/// Colors from the HTML design.
const _kBrand = Color(0xFF97268B);
const _kBrandLite = Color(0xFFC44FB8);

/// Builds the Visit logo path (purple cross with curved corners)
/// in a box of [size] at offset [offset].
Path _buildLogoPath(Size size, [Offset offset = Offset.zero]) {
  final sx = size.width / 512;
  final sy = size.height / 512;
  final ox = offset.dx;
  final oy = offset.dy;

  return Path()
    ..moveTo(ox + 221 * sx, oy + 31 * sy)
    ..lineTo(ox + 308 * sx, oy + 31 * sy)
    ..lineTo(ox + 308 * sx, oy + 206 * sy)
    ..lineTo(ox + 480 * sx, oy + 206 * sy)
    ..lineTo(ox + 480 * sx, oy + 292 * sy)
    ..arcToPoint(
      Offset(ox + 291 * sx, oy + 481 * sy),
      radius: Radius.elliptical(189 * sx, 189 * sy),
      clockwise: false,
    )
    ..lineTo(ox + 204 * sx, oy + 481 * sy)
    ..lineTo(ox + 204 * sx, oy + 310 * sy)
    ..lineTo(ox + 31 * sx, oy + 310 * sy)
    ..lineTo(ox + 31 * sx, oy + 222 * sy)
    ..arcToPoint(
      Offset(ox + 222 * sx, oy + 31 * sy),
      radius: Radius.elliptical(191 * sx, 191 * sy),
      clockwise: false,
    )
    ..close();
}

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _beatController;
  late final AnimationController _fadeInController;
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

    // Simple fade-in
    _fadeInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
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
    // Both appear at the same time
    _fadeInController.forward();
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
    _fadeInController.dispose();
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
          child: SizedBox(
            width: 260,
            height: 360,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                // Logo + beating glow (fixed at top)
                Positioned(
                  top: 0,
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _beatController,
                        _fadeInController,
                      ]),
                      builder: (context, _) {
                        final fadeIn = Curves.easeOut
                            .transform(_fadeInController.value);

                        final beat = _heartbeatCurve(_beatController.value);

                        final logoScale = 1.0 + 0.08 * beat;
                        final glowScale = 1.0 + 0.14 * beat;
                        final glowOpacity = (0.35 + 0.40 * beat) * fadeIn;

                        return Opacity(
                          opacity: fadeIn,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: glowScale,
                                child: CustomPaint(
                                  size: const Size(175, 175),
                                  painter: _GlowPainter(
                                    opacity: glowOpacity,
                                  ),
                                ),
                              ),
                              Transform.scale(
                                scale: logoScale,
                                child: const SizedBox(
                                  width: 112,
                                  height: 112,
                                  child: CustomPaint(
                                    painter: _LogoPainter(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Wordmark (fixed below logo — no layout shift)
                Positioned(
                  top: 274,
                  left: 0,
                  right: 0,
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
                    child: Image.asset(
                      textLogoAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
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

/// Fills the Visit logo shape.
class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _buildLogoPath(size),
      Paint()..color = const Color(0xFF9D248E),
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

/// Radial glow behind the logo that pulses with the heartbeat.
class _GlowPainter extends CustomPainter {
  const _GlowPainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        size.width * 0.5,
        [
          _kBrandLite.withValues(alpha: opacity),
          _kBrand.withValues(alpha: opacity * 0.7),
          const Color(0x00000000),
        ],
        [0.0, 0.5, 1.0],
      )
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20);

    canvas.drawCircle(center, size.width * 0.5, paint);
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
