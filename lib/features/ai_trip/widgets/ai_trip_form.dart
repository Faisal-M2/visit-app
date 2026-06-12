import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/section_label.dart';
import 'package:visit_app/core/widgets/visit_chip.dart';
import 'package:visit_app/features/ai_trip/viewmodel/ai_trip_viewmodel.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/view/trip_l10n.dart';

// ─────────────────────────────────────────────────────────────
// AiFormSection — guided trip form (areas, budget, interests, location)
// ─────────────────────────────────────────────────────────────

/// Guided form section of the AI Trip page: area, budget and interest chips
/// plus the "use my location" toggle. Used by [AiTripView] above the results.
class AiFormSection extends StatelessWidget {
  const AiFormSection({super.key, required this.vm});

  final AiTripViewModel vm;

  @override
  Widget build(BuildContext context) {
    final availableRegions = vm.availableRegions();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Areas
        if (availableRegions.isNotEmpty) ...[
          SectionLabel(context.t('aiTrip.areas')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: availableRegions.map((r) {
              return VisitChip(
                label: regionChipLabel(context, r),
                selected: vm.regions.contains(r),
                onTap: () => vm.toggleRegion(r),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],
        // Budget
        SectionLabel(context.t('aiTrip.budget')),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BudgetTier.values.map((b) {
            return VisitChip(
              label: budgetLabel(context, b),
              selected: vm.budget == b,
              onTap: () => vm.setBudget(vm.budget == b ? null : b),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        // Interests
        SectionLabel(context.t('aiTrip.interests')),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TripVibe.values.map((v) {
            return VisitChip(
              label: vibeLabel(context, v),
              selected: vm.interests.contains(v),
              onTap: () => vm.toggleInterest(v),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        // Use my location toggle
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: SwitchListTile(
            value: vm.useMyLocation,
            onChanged: vm.setUseMyLocation,
            title: Text(
              context.t('aiTrip.useLocation'),
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            secondary: const Icon(
              Icons.my_location_rounded,
              color: AppColors.fuchsia,
              size: 20,
            ),
            activeThumbColor: AppColors.fuchsia,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// AiPrimaryButton — full-width fuchsia CTA with loading spinner
// ─────────────────────────────────────────────────────────────

/// Full-width primary call-to-action button of the AI Trip page ("Suggest a
/// trip"). Shows a spinner instead of the label while [loading] is true.
class AiPrimaryButton extends StatelessWidget {
  const AiPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.fuchsia,
          disabledBackgroundColor: AppColors.surface,
          foregroundColor: Colors.white,
          disabledForegroundColor: AppColors.mutedText,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}
