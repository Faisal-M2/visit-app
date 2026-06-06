import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

/// Colors from the HTML design.
const _kBrand = Color(0xFF97268B);
const _kBrandLite = Color(0xFFC44FB8);
const _kInk0 = Color(0xFF0E0A14);
const _kInk1 = Color(0xFF221A2B);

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
  late final AnimationController _drawController;
  late final AnimationController _glowController;
  late final AnimationController _wordmarkController;
  late final AnimationController _haloController;
  late final AnimationController _fadeOutController;

  bool _didInit = false;
  bool _logoFilled = false;
  bool _drawVisible = true;

  @override
  void initState() {
    super.initState();

    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _wordmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _haloController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 60000),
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
    _drawController.forward();

    await Future.delayed(const Duration(milliseconds: 2720));
    if (!mounted) return;

    setState(() {
      _logoFilled = true;
      _drawVisible = false;
    });

    await Future.delayed(const Duration(milliseconds: 850));
    if (!mounted) return;

    _glowController.forward();
    _haloController.repeat();

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    _wordmarkController.forward();

    await Future.delayed(const Duration(milliseconds: 2000));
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
    _drawController.dispose();
    _glowController.dispose();
    _wordmarkController.dispose();
    _haloController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textLogoAsset = context.localeCode == 'ar'
        ? 'assets/logos/text-logo-ar.png'
        : 'assets/logos/text-logo-en.png';

    // How far the logo center is from the top of the screen
    // (used for the lead-in line length)
    final screenH = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: _kInk0,
      body: AnimatedBuilder(
        animation: _fadeOutController,
        builder: (context, child) {
          final v = Curves.easeIn.transform(_fadeOutController.value);
          return Opacity(opacity: 1.0 - v, child: child);
        },
        child: Stack(
          children: [
            // Background radial gradient
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.16),
                    radius: 1.2,
                    colors: [_kInk1, _kInk0],
                    stops: [0.0, 0.68],
                  ),
                ),
              ),
            ),

            // Ambient room light
            AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                final v = Curves.easeIn.transform(_glowController.value);
                return v < 0.01
                    ? const SizedBox.shrink()
                    : Positioned.fill(
                        child: Opacity(opacity: v, child: child!),
                      );
              },
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.16),
                    radius: 0.58,
                    colors: [
                      Color(0x3897268B),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.7],
                  ),
                ),
              ),
            ),

            // Main content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Loader cluster: halo + logo + pen (all in the same Stack)
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none, // let pen line overflow to top
                      children: [
                        // Halo glow
                        RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _haloController,
                            builder: (context, _) {
                              final glowV =
                                  Curves.easeIn.transform(_glowController.value);
                              if (glowV < 0.01) return const SizedBox.shrink();

                              final t = _haloController.value * 60;
                              final morphValue =
                                  (math.sin(t * math.pi / 3) + 1) / 2;
                              final spinAngle = (t / 18) * 2 * math.pi;
                              final breatheOpacity =
                                  0.42 + 0.20 * math.sin(t * math.pi / 1.7);

                              return Opacity(
                                opacity: glowV,
                                child: Transform.rotate(
                                  angle: spinAngle,
                                  child: _HaloBlob(
                                    morphValue: morphValue,
                                    opacity: breatheOpacity,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Logo fill + pen stroke — SAME 112×112 box
                        SizedBox(
                          width: 112,
                          height: 112,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Pen draw (visible first, hides after fill)
                              if (_drawVisible)
                                Positioned.fill(
                                  child: RepaintBoundary(
                                    child: AnimatedBuilder(
                                      animation: _drawController,
                                      builder: (context, _) => CustomPaint(
                                        painter: _PenDrawPainter(
                                          progress: _drawController.value,
                                          distanceToTop: screenH / 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Filled logo (fades in after pen finishes)
                              Positioned.fill(
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 600),
                                  opacity: _logoFilled ? 1.0 : 0.0,
                                  child: const CustomPaint(
                                    painter: _LogoPainter(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 54),

                  // Wordmark
                  AnimatedBuilder(
                    animation: _wordmarkController,
                    builder: (context, child) {
                      final fade =
                          Curves.easeOut.transform(_wordmarkController.value);
                      final slide = Curves.easeOutCubic
                          .transform(_wordmarkController.value);
                      return Opacity(
                        opacity: fade,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - slide)),
                          child: child,
                        ),
                      );
                    },
                    child: SizedBox(
                      width: 260,
                      child: Image.asset(
                        textLogoAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fills the Visit logo shape (no background).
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

/// Morphing blob halo.
class _HaloBlob extends StatelessWidget {
  const _HaloBlob({required this.morphValue, required this.opacity});

  final double morphValue;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(175, 175),
      painter: _HaloPainter(morphValue: morphValue, opacity: opacity),
    );
  }
}

class _HaloPainter extends CustomPainter {
  _HaloPainter({required this.morphValue, required this.opacity});

  final double morphValue;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rx = size.width / 2;
    final ry = size.height / 2;

    final path = Path();
    const segments = 48;
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final angle = t * 2 * math.pi;

      final r1 = 1.0 +
          0.08 * math.sin(angle * 3 + morphValue * math.pi * 2) +
          0.05 * math.cos(angle * 5 - morphValue * math.pi);
      final r2 = 1.0 +
          0.06 * math.sin(angle * 4 - morphValue * math.pi) +
          0.04 * math.cos(angle * 2 + morphValue * math.pi * 2);
      final r = (r1 + r2) / 2;

      final x = center.dx + rx * r * math.cos(angle);
      final y = center.dy + ry * r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final paint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(center.dx, center.dy * 0.9),
        size.width * 0.5,
        [
          _kBrandLite.withValues(alpha: opacity),
          _kBrand.withValues(alpha: opacity * 0.8),
          const Color(0x00000000),
        ],
        [0.0, 0.55, 1.0],
      )
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) =>
      oldDelegate.morphValue != morphValue || oldDelegate.opacity != opacity;
}

/// Draws the logo outline progressively inside the same 112×112 box as _LogoPainter.
/// Both painters use _buildLogoPath(size) so they align pixel-perfectly.
/// The lead-in line extends above the box (overflow allowed via Clip.none).
class _PenDrawPainter extends CustomPainter {
  _PenDrawPainter({
    required this.progress,
    required this.distanceToTop,
  });

  final double progress;
  final double distanceToTop; // how far above to start the lead-in line

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    // The logo path drawn in local coordinates (same as _LogoPainter)
    final logoPath = _buildLogoPath(size);

    // First point of the logo: (221/512 * w, 31/512 * h)
    final firstX = (221 / 512) * size.width;
    final firstY = (31 / 512) * size.height;

    // Lead-in line from far above down to the first point
    final leadIn = Path()
      ..moveTo(firstX, -distanceToTop) // way above the screen
      ..lineTo(firstX, firstY);

    // Combine: lead-in + logo outline
    final fullPath = Path()
      ..addPath(leadIn, Offset.zero)
      ..addPath(logoPath, Offset.zero);

    final metrics = fullPath.computeMetrics().toList();

    double totalLength = 0;
    for (final m in metrics) {
      totalLength += m.length;
    }
    final drawLength = totalLength * progress;

    final drawnPath = Path();
    double drawn = 0;
    for (final m in metrics) {
      if (drawn >= drawLength) break;
      final remaining = drawLength - drawn;
      final segLen = math.min(remaining, m.length);
      drawnPath.addPath(m.extractPath(0, segLen), Offset.zero);
      drawn += m.length;
    }

    // Glow layer
    canvas.drawPath(
      drawnPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = _kBrandLite.withValues(alpha: 0.7)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
    );

    // Main stroke
    canvas.drawPath(
      drawnPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = _kBrandLite
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PenDrawPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
