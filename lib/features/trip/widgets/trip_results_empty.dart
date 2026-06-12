import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

// ---------------------------------------------------------------------------
// TripResultsEmpty — no places matched the Smart Filter answers
// ---------------------------------------------------------------------------

/// Empty state shown when the Smart Filter found no matching places, with a
/// button to go back and edit the answers.
class TripResultsEmpty extends StatelessWidget {
  const TripResultsEmpty({super.key, required this.onEditAnswers});

  final VoidCallback onEditAnswers;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.travel_explore_rounded,
              size: 56,
              color: AppColors.mutedText,
            ),
            const SizedBox(height: 16),
            Text(
              context.t('trip.results.emptyTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.t('trip.results.emptyBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onEditAnswers,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryText,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(context.t('trip.results.edit')),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TripResultsAllDone — every matched place has been decided on
// ---------------------------------------------------------------------------

/// Shown after the user has decided on every matched place.
class TripResultsAllDone extends StatelessWidget {
  const TripResultsAllDone({super.key, required this.onEditAnswers});

  final VoidCallback onEditAnswers;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 56,
              color: AppColors.fuchsia,
            ),
            const SizedBox(height: 16),
            Text(
              context.t('trip.results.allDone'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onEditAnswers,
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(context.t('trip.results.edit')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryText,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
