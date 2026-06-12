import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/reviews/viewmodel/reviews_viewmodel.dart';

// ── Write-a-review form (signed-in users) ───────────────────────────────────

/// Write-a-review form shown to signed-in users: an interactive star
/// selector, an optional comment field, and a submit button wired to
/// [ReviewsViewModel].
class ReviewForm extends StatefulWidget {
  const ReviewForm({super.key});

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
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
