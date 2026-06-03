import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Arial';
  static const String arabicFontFamily = 'Cairo';
  static const double textScale = 1;

  static TextScaler get textScaler => const TextScaler.linear(textScale);

  static String fontFamilyFor(String localeCode) {
    return localeCode == 'ar' ? arabicFontFamily : fontFamily;
  }

  static TextTheme textTheme({String localeCode = 'en'}) {
    final family = fontFamilyFor(localeCode);
    return TextTheme(
      headlineLarge: TextStyle(
        color: Colors.white,
        fontFamily: family,
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.02,
        letterSpacing: 0,
      ),
      headlineMedium: TextStyle(
        color: Colors.white,
        fontFamily: family,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
      headlineSmall: TextStyle(
        color: Colors.white,
        fontFamily: family,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
      titleLarge: TextStyle(
        color: Colors.white,
        fontFamily: family,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
      titleMedium: TextStyle(
        color: Colors.white,
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      bodyLarge: TextStyle(
        color: AppColors.primaryText,
        fontFamily: family,
        fontSize: 16,
        height: 1.45,
        letterSpacing: 0,
      ),
      bodyMedium: TextStyle(
        color: AppColors.secondaryText,
        fontFamily: family,
        fontSize: 14,
        height: 1.45,
        letterSpacing: 0,
      ),
      labelMedium: TextStyle(
        color: AppColors.secondaryText,
        fontFamily: family,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    );
  }
}
