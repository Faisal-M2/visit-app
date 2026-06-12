import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/app_locale.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/features/city_about/view/city_about_view.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// RegionPickerSheet — region/city picker bottom sheet content
// ─────────────────────────────────────────────────────────────

/// Bottom sheet listing all Sharqia regions with select + about actions.
/// Shown via [VisitTopAppBar.showRegionPicker]; expects a
/// [MainTabsViewModel] to be available above it in the widget tree.
class RegionPickerSheet extends StatelessWidget {
  const RegionPickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MainTabsViewModel>();
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        minChildSize: 0.34,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 36),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Text(context.t('regions.selectTitle'), style: titleStyle),
              const SizedBox(height: 16),
              ...SharqiaRegion.values.map(
                (region) => _RegionOption(
                  region: region,
                  isSelected: viewModel.selectedRegion == region,
                  onSelect: () {
                    context.read<MainTabsViewModel>().setRegion(region);
                    Navigator.of(context).pop();
                  },
                  onAbout: () {
                    final navigator = Navigator.of(context);
                    navigator.pop();
                    navigator.push(
                      MaterialPageRoute(
                        builder: (_) => CityAboutView(region: region),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _RegionOption — single selectable region row with about action
// ─────────────────────────────────────────────────────────────

class _RegionOption extends StatelessWidget {
  const _RegionOption({
    required this.region,
    required this.isSelected,
    required this.onSelect,
    required this.onAbout,
  });

  final SharqiaRegion region;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    final subtitleStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.secondaryText,
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.fuchsia.withValues(alpha: 0.12)
            : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.fuchsia : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onSelect,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.t(region.translationKey),
                            style: titleStyle,
                          ),
                          Text(
                            context.t(region.altTranslationKey),
                            style: subtitleStyle,
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.fuchsia,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          ),
          Tooltip(
            message: context.t('cityAbout.openAction'),
            child: IconButton(
              onPressed: onAbout,
              icon: const Icon(Icons.info_outline_rounded),
              color: AppColors.gold,
              iconSize: 21,
              padding: const EdgeInsetsDirectional.only(end: 10),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// LanguageOption — single language row in the language picker
// ─────────────────────────────────────────────────────────────

/// Tappable language row (icon + label) used by the language picker
/// bottom sheet in [VisitTopAppBar].
class LanguageOption extends StatelessWidget {
  const LanguageOption({
    super.key,
    required this.label,
    required this.locale,
    required this.onSelect,
  });

  final String label;
  final String locale;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    return GestureDetector(
      onTap: () => onSelect(locale),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(
              locale == AppLocale.arabic.languageCode
                  ? Icons.format_textdirection_r_to_l_rounded
                  : Icons.format_textdirection_l_to_r_rounded,
              color: AppColors.fuchsia,
              size: 22,
            ),
            const SizedBox(width: 14),
            Text(label, style: labelStyle),
          ],
        ),
      ),
    );
  }
}
