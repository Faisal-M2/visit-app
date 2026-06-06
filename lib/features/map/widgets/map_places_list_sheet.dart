import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';

/// A draggable list of the places currently shown on the map — like the
/// results list Google Maps shows when you tap a category. Stays in sync
/// with the active filters (it watches the view model).
class MapPlacesListSheet extends StatelessWidget {
  const MapPlacesListSheet({super.key, required this.onPlaceTap});

  /// Called when a row is tapped (after the sheet closes).
  final ValueChanged<MapPlace> onPlaceTap;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<MapPlace> onPlaceTap,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MapPlacesListSheet(onPlaceTap: onPlaceTap),
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = context.watch<MapViewModel>().filteredPlaces;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.place_rounded,
                      size: 20,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.t('map.places', namedArgs: {
                        'count': '${places.length}',
                      }),
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: places.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: places.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          indent: 76,
                          color: AppColors.border,
                        ),
                        itemBuilder: (context, index) {
                          final place = places[index];
                          return _PlaceRow(
                            place: place,
                            onTap: () {
                              Navigator.of(context).pop();
                              onPlaceTap(place);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.onTap});

  final MapPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage = place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;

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
                      : context.t('map.price', namedArgs: {
                          'price': place.priceFrom.toStringAsFixed(0),
                          'currency': place.currencyCode,
                        }),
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
          ],
        ),
      ),
    );
  }

}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 44,
              color: AppColors.mutedText,
            ),
            const SizedBox(height: 12),
            Text(
              context.t('map.listNoMatch'),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
