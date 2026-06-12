import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/review.dart';

// ── A single review card (anonymous) ────────────────────────────────────────

/// A single (anonymous) review card showing the star rating, a relative
/// timestamp, and the optional comment.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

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

// ── Static (read-only) star row ──────────────────────────────────────────────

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
