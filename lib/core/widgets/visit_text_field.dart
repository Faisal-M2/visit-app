import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// Labeled, validated text input used across the auth and business forms.
///
/// Renders a [TextFormField] with the app's rounded, filled styling and a
/// leading [icon]. Superset of the old per-screen `_Field` widgets:
/// - auth forms pass [obscureText]/[suffixIcon] (password toggle) and keep the
///   default [fillColor] of [AppColors.background];
/// - the add-business form passes [maxLines] (multi-line description) and
///   overrides [fillColor] to [AppColors.surface].
class VisitTextField extends StatelessWidget {
  const VisitTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.maxLines = 1,
    this.fillColor = AppColors.background,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final int maxLines;
  final Color fillColor;

  /// Called on every keystroke — used by live-filter inputs (e.g. search).
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.primaryText),
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        // Keep the label pinned to the top for multi-line inputs.
        alignLabelWithHint: maxLines > 1,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        prefixIcon: Icon(icon, color: AppColors.secondaryText, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fillColor,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.fuchsia),
        errorBorder: _border(AppColors.fuchsia),
        focusedErrorBorder: _border(AppColors.fuchsia),
      ),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}
