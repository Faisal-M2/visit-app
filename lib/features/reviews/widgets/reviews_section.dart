import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/review.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/features/reviews/viewmodel/reviews_viewmodel.dart';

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
          const _ReviewForm()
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
            itemBuilder: (_, index) => _ReviewCard(review: reviews[index]),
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

// ── Write-a-review form (signed-in users) ───────────────────────────────────

class _ReviewForm extends StatefulWidget {
  const _ReviewForm();

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  final TextEditingController _commentController = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit(ReviewsViewModel viewModel) async {
    final messenger = ScaffoldMessenger.of(context);
    final comment = _commentController.text.trim();
    final success = await viewModel.submit(
      rating: _rating,
      comment: comment.isEmpty ? null : comment,
    );
    if (!mounted) return;
    if (success) {
      setState(() {
        _rating = 0;
        _commentController.clear();
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.t('reviews.success')),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.t('reviews.error')),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ReviewsViewModel>();
    final isSubmitting = viewModel.isSubmitting;
    final canSubmit = _rating > 0 && !isSubmitting;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t('reviews.writeReview'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.t('reviews.yourRating'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          _StarSelector(
            rating: _rating,
            onChanged: isSubmitting
                ? null
                : (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _commentController,
            enabled: !isSubmitting,
            minLines: 2,
            maxLines: 5,
            maxLength: 500,
            style: const TextStyle(color: AppColors.primaryText),
            decoration: InputDecoration(
              hintText: context.t('reviews.commentHint'),
              hintStyle: const TextStyle(color: AppColors.mutedText),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.fuchsia),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: canSubmit ? () => _submit(viewModel) : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.fuchsia,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: isSubmitting
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(context.t('reviews.submitting')),
                      ],
                    )
                  : Text(context.t('reviews.submit')),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Interactive star selector ───────────────────────────────────────────────

class _StarSelector extends StatelessWidget {
  const _StarSelector({required this.rating, required this.onChanged});

  final int rating;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        final value = index + 1;
        final filled = value <= rating;
        return IconButton(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          constraints: const BoxConstraints(),
          visualDensity: VisualDensity.compact,
          onPressed: onChanged == null ? null : () => onChanged!(value),
          icon: Icon(
            filled ? Icons.star_rounded : Icons.star_border_rounded,
            color: AppColors.gold,
            size: 32,
          ),
        );
      }),
    );
  }
}

// ── A single review card (anonymous) ────────────────────────────────────────

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StaticStars(rating: review.rating),
              Text(
                _formatDate(context, review.createdAt),
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.comment!,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays >= 1) {
      return context.t(
        'reviews.daysAgo',
        namedArgs: {'count': diff.inDays.toString()},
      );
    }
    if (diff.inHours >= 1) {
      return context.t(
        'reviews.hoursAgo',
        namedArgs: {'count': diff.inHours.toString()},
      );
    }
    if (diff.inMinutes >= 1) {
      return context.t(
        'reviews.minutesAgo',
        namedArgs: {'count': diff.inMinutes.toString()},
      );
    }
    return context.t('reviews.justNow');
  }
}

class _StaticStars extends StatelessWidget {
  const _StaticStars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final filled = index < rating;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: AppColors.gold,
          size: 18,
        );
      }),
    );
  }
}
