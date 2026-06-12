import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/section_label.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';

/// Bottom sheet that lets the user filter the map by category, area,
/// budget and visit time, with a live result count + estimate.
class MapFilterSheet extends StatelessWidget {
  const MapFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const MapFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();
    final resultCount = viewModel.filteredPlaces.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  context.t('map.filter.title'),
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (viewModel.hasActiveFilters)
                  TextButton(
                    onPressed: viewModel.clearFilters,
                    child: Text(
                      context.t('map.filter.reset'),
                      style: const TextStyle(
                        color: AppColors.fuchsia,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Category ──────────────────────────────────────
            SectionLabel(
              context.t('map.filter.category'),
              style: _mapFilterSectionLabelStyle,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in const [
                  MapPlaceCategory.cafe,
                  MapPlaceCategory.restaurant,
                  MapPlaceCategory.hotel,
                  MapPlaceCategory.event,
                  MapPlaceCategory.attraction,
                ])
                  _CategoryChip(
                    category: category,
                    selected: viewModel.selectedCategories.contains(category),
                    onTap: () => viewModel.toggleCategory(category),
                  ),
              ],
            ),
            const SizedBox(height: 22),

            // ── Area ──────────────────────────────────────────
            SectionLabel(
              context.t('map.filter.area'),
              style: _mapFilterSectionLabelStyle,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _AreaChip(
                  label: context.t('map.filter.allAreas'),
                  selected: viewModel.selectedRegion == null,
                  onTap: () => viewModel.setRegion(null),
                ),
                for (final region in viewModel.availableRegions)
                  _AreaChip(
                    label: regionLabel(context, region),
                    selected: viewModel.selectedRegion == region,
                    onTap: () => viewModel.setRegion(region),
                  ),
              ],
            ),
            const SizedBox(height: 22),

            // ── Budget ────────────────────────────────────────
            _SliderRow(
              label: context.t('map.filter.budget'),
              valueLabel: viewModel.maxBudget >= viewModel.budgetCeil
                  ? context.t('map.filter.any')
                  : context.t(
                      'map.filter.upTo',
                      namedArgs: {
                        'value':
                            '${viewModel.maxBudget.toStringAsFixed(0)} SAR',
                      },
                    ),
              value: viewModel.maxBudget,
              min: 0,
              max: viewModel.budgetCeil,
              divisions: (viewModel.budgetCeil / 10).round().clamp(1, 100),
              onChanged: (value) => viewModel.setMaxBudget(value),
            ),
            const SizedBox(height: 16),

            // ── Time ──────────────────────────────────────────
            _SliderRow(
              label: context.t('map.filter.time'),
              valueLabel: viewModel.maxMinutes >= viewModel.minutesCeil
                  ? context.t('map.filter.any')
                  : context.t(
                      'map.filter.upTo',
                      namedArgs: {
                        'value': formatVisitDuration(
                          context,
                          viewModel.maxMinutes,
                          approx: false,
                        ),
                      },
                    ),
              value: viewModel.maxMinutes.toDouble(),
              min: 0,
              max: viewModel.minutesCeil.toDouble(),
              divisions: (viewModel.minutesCeil / 15).round().clamp(1, 100),
              onChanged: (value) => viewModel.setMaxMinutes(value.round()),
            ),
            const SizedBox(height: 24),

            // ── Apply ─────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.fuchsia,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  resultCount == 0
                      ? context.t('map.filter.noMatch')
                      : context.t(
                          'map.filter.show',
                          namedArgs: {'count': '$resultCount'},
                        ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Style for the section labels in the map filter sheet.
const TextStyle _mapFilterSectionLabelStyle = TextStyle(
  color: AppColors.secondaryText,
  fontSize: 13,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.2,
);

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final MapPlaceCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(category);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? style.color.withValues(alpha: 0.18)
              : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? style.color : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(style.icon, size: 18, color: style.color),
            const SizedBox(width: 8),
            Text(
              context.t(style.labelKey),
              style: TextStyle(
                color: selected
                    ? AppColors.primaryText
                    : AppColors.secondaryText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaChip extends StatelessWidget {
  const _AreaChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.fuchsia.withValues(alpha: 0.16)
              : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.fuchsia : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primaryText : AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SectionLabel(label, style: _mapFilterSectionLabelStyle),
            const Spacer(),
            Text(
              valueLabel,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.fuchsia,
            inactiveTrackColor: AppColors.border,
            thumbColor: AppColors.fuchsia,
            overlayColor: AppColors.fuchsia.withValues(alpha: 0.16),
            trackHeight: 4,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
