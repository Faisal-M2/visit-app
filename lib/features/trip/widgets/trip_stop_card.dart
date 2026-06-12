import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/visit_chip.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/widgets/trip_action_buttons.dart';

// ─────────────────────────────────────────────────────────────
// TripStopCard — single itinerary stop row
// ─────────────────────────────────────────────────────────────

/// Card for a single stop in the trip itinerary: thumbnail (or numbered
/// category badge), name, schedule line, price/duration chips, calendar and
/// remove actions, and a drag handle for reordering. Used by the stops list
/// in [TripItineraryView].
class TripStopCard extends StatelessWidget {
  const TripStopCard({
    super.key,
    required this.stop,
    required this.index,
    required this.scheduledTime,
    required this.onRemove,
    required this.onCalendar,
  });

  final MapPlace stop;
  final int index;
  final DateTime scheduledTime;
  final VoidCallback onRemove;
  final VoidCallback onCalendar;

  String _formatTime(DateTime dt) {
    final tod = TimeOfDay(hour: dt.hour, minute: dt.minute);
    final h = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final m = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(stop.category);
    final hasImage = stop.imageUrl != null && stop.imageUrl!.trim().isNotEmpty;
    final categoryLabel = mapCategoryLabel(context, stop.category);
    final region = regionLabel(context, stop.region);
    final duration = formatVisitDuration(context, stop.avgVisitMinutes);
    final priceLabel = stop.priceFrom <= 0
        ? context.t('map.free')
        : '${stop.priceFrom.toStringAsFixed(0)} SAR';
    final timeLabel = _formatTime(scheduledTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Thumbnail or number badge
          Padding(
            padding: const EdgeInsets.all(12),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: Image.network(
                        stop.imageUrl!,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) =>
                            _CategoryFallback(style: style, size: 54),
                      ),
                    ),
                  )
                : _NumberBadge(
                    number: index + 1,
                    color: style.color,
                    icon: style.icon,
                  ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$categoryLabel · $region · $timeLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      VisitMiniChip(
                        icon: Icons.payments_outlined,
                        label: priceLabel,
                      ),
                      const SizedBox(width: 6),
                      VisitMiniChip(
                        icon: Icons.schedule_rounded,
                        label: duration,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Action buttons
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TripCalendarAddButton(onTap: onCalendar),
              IconButton(
                onPressed: onRemove,
                tooltip: context.t('trip.itinerary.remove'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
          // Drag handle (ReorderableListView uses this for reorder on mobile)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ReorderableDragStartListener(
              index: index,
              child: const Icon(
                Icons.drag_handle_rounded,
                color: AppColors.mutedText,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _NumberBadge — category-colored badge with stop number
// ─────────────────────────────────────────────────────────────

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({
    required this.number,
    required this.color,
    required this.icon,
  });

  final int number;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          Positioned(
            bottom: 3,
            right: 5,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _CategoryFallback — colored icon tile when an image fails
// ─────────────────────────────────────────────────────────────

class _CategoryFallback extends StatelessWidget {
  const _CategoryFallback({required this.style, required this.size});

  final MapCategoryStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: style.color.withValues(alpha: 0.25),
      child: Icon(style.icon, color: style.color, size: size * 0.45),
    );
  }
}
