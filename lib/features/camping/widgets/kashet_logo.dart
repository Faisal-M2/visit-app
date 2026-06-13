import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// The Kashet tent logo, recolored to fit the app identity. The asset is a brown
/// tent on a transparent background; `BlendMode.srcIn` repaints its opaque
/// pixels with [color] (default brand gold) while preserving the shape's alpha.
class KashetLogo extends StatelessWidget {
  const KashetLogo({super.key, this.size = 28, this.color = AppColors.gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      child: Image.asset(
        'assets/logos/kashet_tent.png',
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
