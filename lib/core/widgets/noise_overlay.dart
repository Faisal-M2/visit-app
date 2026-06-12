import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Static film-grain noise, painted once and cached via [RepaintBoundary].
/// Used by `PerspectiveHoverCard` to add texture over its imagery.
class NoiseOverlay extends StatelessWidget {
  const NoiseOverlay({super.key, required this.opacity, required this.density});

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
    final count = (size.width * size.height * density).clamp(0, 8000).toInt();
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
