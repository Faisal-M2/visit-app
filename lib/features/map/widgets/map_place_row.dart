import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';

/// A single place row inside [MapPlacesListSheet]: leading thumbnail (photo
/// or category icon), name with category·region and rating, trailing price
/// and visit duration, plus a toggle to add/remove the place from the trip.
class MapPlaceRow extends StatelessWidget {
  const MapPlaceRow({
    super.key,
    required this.place,
    required this.selected,
    required this.onToggleSelect,
    required this.onTap,
  });

  final MapPlace place;
  final bool selected;
  final VoidCallback onToggleSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage =
        place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            // Leading thumbnail (photo or category icon).
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: style.color, width: 1.5),
              ),
              child: ClipOval(
                child: hasImage
                    ? Image.network(
                        place.imageUrl!,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) =>
                            Icon(style.icon, color: style.color, size: 22),
                      )
                    : Icon(style.icon, color: style.color, size: 22),
              ),
            ),
            const SizedBox(width: 14),
            // Name + category·region.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${context.t(style.labelKey)} · '
                          '${regionLabel(context, place.region)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (place.rating > 0) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          place.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Trailing price + time.
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  place.priceFrom <= 0
                      ? context.t('map.free')
                      : context.t(
                          'map.price',
                          namedArgs: {
                            'price': place.priceFrom.toStringAsFixed(0),
                            'currency': place.currencyCode,
                          },
                        ),
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  formatVisitDuration(context, place.avgVisitMinutes),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            // Add/remove this place from the trip.
            IconButton(
              onPressed: onToggleSelect,
              icon: Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                color: selected ? AppColors.gold : AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
