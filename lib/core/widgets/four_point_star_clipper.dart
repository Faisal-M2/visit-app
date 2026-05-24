import 'package:flutter/material.dart';

/// Reusable Visit logo mask for brand-shaped image clips.
class FourPointStarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(w * 0.44, h * 0.04)
      ..lineTo(w * 0.62, h * 0.04)
      ..lineTo(w * 0.62, h * 0.40)
      ..lineTo(w * 0.96, h * 0.40)
      ..lineTo(w * 0.96, h * 0.58)
      ..cubicTo(w * 0.76, h * 0.58, w * 0.58, h * 0.78, w * 0.58, h * 0.96)
      ..lineTo(w * 0.40, h * 0.96)
      ..lineTo(w * 0.40, h * 0.61)
      ..lineTo(w * 0.07, h * 0.61)
      ..lineTo(w * 0.07, h * 0.43)
      ..cubicTo(w * 0.26, h * 0.43, w * 0.44, h * 0.24, w * 0.44, h * 0.04)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
