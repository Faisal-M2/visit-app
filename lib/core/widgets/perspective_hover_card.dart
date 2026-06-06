import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A desktop-only, mouse-reactive card wrapper.
///
/// Wraps [child] with a rich hover treatment:
///  * a 3D perspective tilt that follows the pointer,
///  * a specular radial highlight that tracks the cursor,
///  * an iridescent sheen whose direction shifts with the pointer,
///  * a cached film-grain noise overlay,
///  * a reactive lift + colored glow shadow.
///
/// Every aspect is tunable via the constructor so the effect can be dialed
/// in per surface. Pointer tracking relies on a mouse, so this is intended
/// for desktop / web layouts only.
class PerspectiveHoverCard extends StatefulWidget {
  const PerspectiveHoverCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    // --- Tilt ---
    this.enableTilt = true,
    this.maxTilt = 10,
    this.perspective = 0.0014,
    this.hoverScale = 1.04,
    // --- Motion ---
    this.settleDuration = const Duration(milliseconds: 110),
    this.settleCurve = Curves.easeOut,
    this.overlayFadeDuration = const Duration(milliseconds: 220),
    // --- Specular glow ---
    this.enableGlow = true,
    this.specularColor = Colors.white,
    this.specularOpacity = 0.35,
    this.specularRadius = 0.85,
    // --- Iridescence ---
    this.enableIridescence = true,
    this.iridescentColors = _defaultIridescent,
    this.iridescentOpacity = 0.45,
    this.iridescentSpread = 0.8,
    // --- Noise ---
    this.enableNoise = true,
    this.noiseOpacity = 0.05,
    this.noiseDensity = 0.04,
    // --- Shadow ---
    this.enableShadow = true,
    this.glowColor = const Color(0x663BE6FF),
    this.glowBlur = 34,
    this.glowSpread = -6,
    this.liftColor = const Color(0x66000000),
    this.liftElevation = 16,
  });

  final Widget child;
  final double borderRadius;

  /// Whether the 3D perspective tilt is applied.
  final bool enableTilt;

  /// Maximum tilt in degrees applied at the card edges.
  final double maxTilt;

  /// Perspective depth (Matrix4 entry 3,2). Larger = stronger perspective.
  final double perspective;

  /// Scale applied while hovered.
  final double hoverScale;

  /// How quickly the tilt follows / settles back. Doubles as the trailing
  /// follow lag and the return-to-flat animation on exit.
  final Duration settleDuration;
  final Curve settleCurve;

  /// Fade duration for the glow / iridescence overlays.
  final Duration overlayFadeDuration;

  /// Whether the cursor-tracking specular highlight is shown.
  final bool enableGlow;
  final Color specularColor;
  final double specularOpacity;

  /// Radius of the specular radial gradient (fraction of the card).
  final double specularRadius;

  /// Whether the iridescent sheen is shown.
  final bool enableIridescence;
  final List<Color> iridescentColors;
  final double iridescentOpacity;

  /// How far the iridescent gradient is offset by the pointer.
  final double iridescentSpread;

  /// Whether the film-grain noise overlay is shown.
  final bool enableNoise;
  final double noiseOpacity;

  /// Speckle density (fraction of pixels covered, roughly).
  final double noiseDensity;

  /// Whether the reactive lift + glow shadow is drawn on hover.
  final bool enableShadow;
  final Color glowColor;
  final double glowBlur;
  final double glowSpread;
  final Color liftColor;
  final double liftElevation;

  static const List<Color> _defaultIridescent = [
    Color(0x5900E5FF),
    Color(0x59B14BFF),
    Color(0x59FF2D95),
    Color(0x59FFE53D),
    Color(0x5900FFA3),
  ];

  @override
  State<PerspectiveHoverCard> createState() => _PerspectiveHoverCardState();
}

class _PerspectiveHoverCardState extends State<PerspectiveHoverCard> {
  final GlobalKey _key = GlobalKey();

  /// Normalized pointer position within the card (0..1 on each axis).
  Offset _pointer = const Offset(0.5, 0.5);
  bool _hovering = false;

  void _onHover(PointerHoverEvent event) {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final size = box.size;
    setState(() {
      _pointer = Offset(
        (event.localPosition.dx / size.width).clamp(0.0, 1.0),
        (event.localPosition.dy / size.height).clamp(0.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // -0.5..0.5 from the card center.
    final dx = _pointer.dx - 0.5;
    final dy = _pointer.dy - 0.5;

    final tiltActive = widget.enableTilt && _hovering;
    final rotY = tiltActive ? dx * widget.maxTilt * math.pi / 180 : 0.0;
    final rotX = tiltActive ? -dy * widget.maxTilt * math.pi / 180 : 0.0;
    final scale = _hovering ? widget.hoverScale : 1.0;

    final transform = Matrix4.identity()
      ..setEntry(3, 2, widget.perspective)
      ..rotateX(rotX)
      ..rotateY(rotY)
      ..scaleByDouble(scale, scale, scale, 1);

    final radius = BorderRadius.circular(widget.borderRadius);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onHover: _onHover,
      onExit: (_) => setState(() {
        _hovering = false;
        _pointer = const Offset(0.5, 0.5);
      }),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: widget.settleDuration,
        curve: widget.settleCurve,
        transform: transform,
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: widget.enableShadow && _hovering
              ? [
                  // Reactive lift — shifts opposite to the tilt direction.
                  BoxShadow(
                    color: widget.liftColor,
                    blurRadius: widget.liftElevation * 1.6,
                    offset: Offset(
                      -dx * 26,
                      widget.liftElevation - dy * 16,
                    ),
                  ),
                  // Colored glow.
                  BoxShadow(
                    color: widget.glowColor,
                    blurRadius: widget.glowBlur,
                    spreadRadius: widget.glowSpread,
                  ),
                ]
              : const [],
        ),
        child: Stack(
          key: _key,
          children: [
            widget.child,
            // Overlays clipped to the card shape; never block pointer events.
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: radius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.enableNoise)
                        _NoiseOverlay(
                          opacity: widget.noiseOpacity,
                          density: widget.noiseDensity,
                        ),
                      if (widget.enableIridescence)
                        AnimatedOpacity(
                          opacity: _hovering ? widget.iridescentOpacity : 0,
                          duration: widget.overlayFadeDuration,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(
                                  dx * 2 - widget.iridescentSpread,
                                  dy * 2 - widget.iridescentSpread,
                                ),
                                end: Alignment(
                                  dx * 2 + widget.iridescentSpread,
                                  dy * 2 + widget.iridescentSpread,
                                ),
                                colors: widget.iridescentColors,
                              ),
                            ),
                          ),
                        ),
                      if (widget.enableGlow)
                        AnimatedOpacity(
                          opacity: _hovering ? 1 : 0,
                          duration: widget.overlayFadeDuration,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(dx * 2, dy * 2),
                                radius: widget.specularRadius,
                                colors: [
                                  widget.specularColor.withValues(
                                    alpha: widget.specularOpacity,
                                  ),
                                  widget.specularColor.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static film-grain noise, painted once and cached via [RepaintBoundary].
class _NoiseOverlay extends StatelessWidget {
  const _NoiseOverlay({required this.opacity, required this.density});

  final double opacity;
  final double density;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _NoisePainter(density: density),
          isComplex: true,
          willChange: false,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _NoisePainter extends CustomPainter {
  _NoisePainter({required this.density});

  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    // Fixed seed → stable grain that doesn't shimmer between paints.
    final rnd = math.Random(42);
    final count = (size.width * size.height * density)
        .clamp(0, 8000)
        .toInt();
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final bright = rnd.nextBool();
      paint.color = (bright ? Colors.white : Colors.black).withValues(
        alpha: rnd.nextDouble() * 0.6,
      );
      canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_NoisePainter oldDelegate) =>
      oldDelegate.density != density;
}
