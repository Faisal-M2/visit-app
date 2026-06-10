import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/theme/app_typography.dart';

/// App theme configuration.
class AppTheme {
  AppTheme._();

  static ThemeData darkTheme({String localeCode = 'en'}) {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.fontFamilyFor(localeCode),
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: AppColors.fuchsia,
        primary: AppColors.fuchsia,
        secondary: AppColors.gold,
        surface: AppColors.surface,
        onPrimary: AppColors.primaryText,
        onSecondary: AppColors.primaryText,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      textTheme: AppTypography.textTheme(localeCode: localeCode),
      useMaterial3: true,
    );
  }
}
