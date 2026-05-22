import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

class ColorParser {
  ColorParser._();

  static Color fromHex(String? value) {
    if (value == null || value.isEmpty) return AppColors.mutedText;

    final normalized = value.replaceFirst('#', '');
    if (normalized.length != 6) return AppColors.mutedText;

    final parsed = int.tryParse('FF$normalized', radix: 16);
    if (parsed == null) return AppColors.mutedText;
    return Color(parsed);
  }
}
