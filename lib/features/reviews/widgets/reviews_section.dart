import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/features/reviews/viewmodel/reviews_viewmodel.dart';
import 'package:visit_app/features/reviews/widgets/review_card.dart';
import 'package:visit_app/features/reviews/widgets/review_form.dart';

// ── Reviews section ─────────────────────────────────────────────────────────

/// Reviews block shown on the destination detail screen: average rating,
/// the list of (anonymous) reviews, and a write-a-review form for signed-in
/// users.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ReviewsViewModel>();
    final reviews = viewModel.reviews;
    final count = reviews.length;
    final average = viewModel.averageRating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('reviews.title'),
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 22),
            const SizedBox(width: 6),
            Text(
              count == 0 ? '—' : average.toStringAsFixed(1),
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              context.t(
                'reviews.ratingCount',
                namedArgs: {'count': count.toString()},
              ),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (SupabaseService.instance.isAuthenticated)
          const ReviewForm()
        else
          const _SignInPrompt(),
        const SizedBox(height: 20),
        if (reviews.isEmpty)
          Text(
            context.t('reviews.empty'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reviews.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) => ReviewCard(review: reviews[index]),
          ),
      ],
    );
  }
}

// ── Sign-in prompt (signed-out users) ───────────────────────────────────────

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: AppColors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.t('reviews.signInToReview'),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
