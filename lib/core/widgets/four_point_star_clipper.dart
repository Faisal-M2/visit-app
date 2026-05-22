import 'package:flutter/material.dart';

/// Reusable asymmetrical four-point star mask.
class FourPointStarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(w * 0.50, 0)
      ..cubicTo(w * 0.58, h * 0.21, w * 0.68, h * 0.31, w, h * 0.42)
      ..cubicTo(w * 0.77, h * 0.49, w * 0.68, h * 0.61, w * 0.60, h)
      ..cubicTo(w * 0.46, h * 0.74, w * 0.35, h * 0.66, 0, h * 0.58)
      ..cubicTo(w * 0.25, h * 0.45, w * 0.33, h * 0.34, w * 0.50, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
