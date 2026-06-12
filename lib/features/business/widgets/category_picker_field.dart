import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

/// Dropdown form field for picking a business category on the
/// "Add your business" form. Options come from [categoryKeys] and are
/// localized via `business.categories.<key>`.
class BusinessCategoryField extends StatelessWidget {
  const BusinessCategoryField({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    required this.validator,
  });

  static const List<String> categoryKeys = [
    'restaurant',
    'cafe',
    'hotel',
    'attraction',
    'shop',
    'tour',
    'other',
  ];

  final String? value;
  final String label;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      validator: validator,
      isExpanded: true,
      dropdownColor: AppColors.surface,
      style: const TextStyle(color: AppColors.primaryText),
      icon: const Icon(
        Icons.expand_more_rounded,
        color: AppColors.secondaryText,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        prefixIcon: const Icon(
          Icons.category_outlined,
          color: AppColors.secondaryText,
          size: 20,
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.fuchsia),
        errorBorder: _border(AppColors.fuchsia),
        focusedErrorBorder: _border(AppColors.fuchsia),
      ),
      items: [
        for (final key in categoryKeys)
          DropdownMenuItem(
            value: key,
            child: Text(context.t('business.categories.$key')),
          ),
      ],
      onChanged: onChanged,
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}
