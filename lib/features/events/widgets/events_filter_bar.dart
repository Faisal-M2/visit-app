import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/visit_text_field.dart';

/// Search box + category-type dropdown for the events list. The search box
/// collapses (and the parent surfaces a search icon) once the list is scrolled;
/// the dropdown stays put. Pure View layer — state and filtering live in the
/// parent.
class EventsFilterBar extends StatelessWidget {
  const EventsFilterBar({
    super.key,
    required this.searchController,
    required this.searchCollapsed,
    required this.categories,
    required this.selectedCategory,
    required this.onQueryChanged,
    required this.onCategorySelected,
  });

  final TextEditingController searchController;

  /// When true the search box is hidden (the list has been scrolled).
  final bool searchCollapsed;

  /// Distinct event types present in the data, in display order.
  final List<String> categories;

  /// Currently selected type, or null for "All".
  final String? selectedCategory;

  final ValueChanged<String> onQueryChanged;

  /// Fires with a category to filter by, or null to clear ("All").
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeInOut,
            crossFadeState: searchCollapsed
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: Column(
              children: [
                VisitTextField(
                  controller: searchController,
                  label: context.t('events.searchHint'),
                  icon: Icons.search_rounded,
                  fillColor: AppColors.surface,
                  onChanged: onQueryChanged,
                ),
                const SizedBox(height: 12),
              ],
            ),
            secondChild: const SizedBox(width: double.infinity),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _CategoryDropdown(
              categories: categories,
              selected: selectedCategory,
              allLabel: context.t('events.all'),
              onSelected: onCategorySelected,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill-styled dropdown that opens a menu of event types. Empty value = "All".
class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.categories,
    required this.selected,
    required this.allLabel,
    required this.onSelected,
  });

  final List<String> categories;
  final String? selected;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final active = selected != null;
    return PopupMenuButton<String>(
      color: AppColors.surface,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      onSelected: (value) => onSelected(value.isEmpty ? null : value),
      itemBuilder: (context) => [
        _item('', allLabel, selected == null),
        for (final category in categories)
          _item(category, category, selected == category),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? AppColors.fuchsia.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppColors.fuchsia : AppColors.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_activity_outlined,
              size: 18,
              color: AppColors.fuchsia,
            ),
            const SizedBox(width: 8),
            Text(
              selected ?? allLabel,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _item(String value, String label, bool isSelected) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppColors.primaryText
                    : AppColors.secondaryText,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          if (isSelected)
            const Icon(Icons.check_rounded, size: 18, color: AppColors.fuchsia),
        ],
      ),
    );
  }
}
