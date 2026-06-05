import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.brandWord});

  final String brandWord;
  static const String _logoAsset = 'assets/logos/Logo.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _logoAsset,
      height: 38,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Text(
        brandWord,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
