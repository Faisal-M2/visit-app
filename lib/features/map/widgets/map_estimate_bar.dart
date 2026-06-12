import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';

// ─────────────────────────────────────────────────────────────
// MapEstimateBar — trip count / budget / time summary bar
// ─────────────────────────────────────────────────────────────

/// Bottom bar summarising the user's selected trip (place count, estimated
/// budget and time). Shown on the map screen ([MapView]) whenever the trip
/// has a selection; tap opens the itinerary, X clears the trip.
class MapEstimateBar extends StatelessWidget {
  const MapEstimateBar({
    super.key,
    required this.count,
    required this.budget,
    required this.minutes,
    required this.onTap,
    required this.onClear,
    this.title,
  });

  final int count;
  final double budget;
  final int minutes;
  final VoidCallback onTap;
  final VoidCallback onClear;

  /// Set when the trip came from the quiz or AI agent — shown as a header so
  /// the user knows this is "Khobar Foodie Evening", not an ad-hoc selection.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final hasTitle = title != null && title!.trim().isNotEmpty;
    return Material(
      color: AppColors.surface.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasTitle) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 8, right: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 14,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Row(
                children: [
                  _EstimateItem(
                    icon: Icons.place_rounded,
                    label: context.t('map.myTrip'),
                    value: '$count',
                  ),
                  _divider(),
                  _EstimateItem(
                    icon: Icons.payments_outlined,
                    label: context.t('map.estBudget'),
                    value: count == 0
                        ? '—'
                        : '~${budget.toStringAsFixed(0)} SAR',
                  ),
                  _divider(),
                  _EstimateItem(
                    icon: Icons.schedule_rounded,
                    label: context.t('map.estTime'),
                    value: count == 0
                        ? '—'
                        : formatVisitDuration(context, minutes),
                  ),
                  IconButton(
                    onPressed: onClear,
                    tooltip: context.t('map.clear'),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.secondaryText,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 32,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: AppColors.border,
  );
}

// ─────────────────────────────────────────────────────────────
// _EstimateItem — single icon + label + value column in the bar
// ─────────────────────────────────────────────────────────────

class _EstimateItem extends StatelessWidget {
  const _EstimateItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.secondaryText),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
