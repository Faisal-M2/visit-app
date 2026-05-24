import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/four_point_star_clipper.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.brandWord});

  final String brandWord;
  static const String _logoAsset = 'assets/logos/visit-logo-black-1080.png';

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: FourPointStarClipper(),
      child: Image.asset(
        _logoAsset,
        width: 30,
        height: 30,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.fuchsia, Color(0xFFFF72D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
    );
  }
}
