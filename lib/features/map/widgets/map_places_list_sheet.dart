import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// A draggable list of places — like the results list Google Maps shows when
/// you tap a category. Has two tabs: all current results, or just the places
/// the user added to their trip. Stays in sync with the view model.
class MapPlacesListSheet extends StatefulWidget {
  const MapPlacesListSheet({
    super.key,
    required this.onPlaceTap,
    this.showSelected = false,
  });

  /// Called when a row is tapped (after the sheet closes).
  final ValueChanged<MapPlace> onPlaceTap;

  /// Whether to open on the "Trip" tab instead of "Results".
  final bool showSelected;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<MapPlace> onPlaceTap,
    bool showSelected = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MapPlacesListSheet(
        onPlaceTap: onPlaceTap,
        showSelected: showSelected,
      ),
    );
  }

  @override
  State<MapPlacesListSheet> createState() => _MapPlacesListSheetState();
}

class _MapPlacesListSheetState extends State<MapPlacesListSheet> {
  late bool _showSelected = widget.showSelected;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();
    final trip = context.watch<TripViewModel>();
    final places = _showSelected
        ? trip.selectedPlaces
        : viewModel.filteredPlaces;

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
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _Tab(
                            label: context.t('map.tabResults'),
                            selected: !_showSelected,
                            onTap: () => setState(() => _showSelected = false),
                          ),
                          const SizedBox(width: 8),
                          _Tab(
                            label: context.t(
                              'map.tabTrip',
                              namedArgs: {'count': '${trip.selectedCount}'},
                            ),
                            selected: _showSelected,
                            onTap: () => setState(() => _showSelected = true),
                          ),
                        ],
                      ),
                    ),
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
                    ? _EmptyState(showSelected: _showSelected)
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
                            selected: trip.isSelected(place),
                            onToggleSelect: () => trip.toggleSelected(place),
                            onTap: () {
                              Navigator.of(context).pop();
                              widget.onPlaceTap(place);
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

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.fuchsia.withValues(alpha: 0.16)
              : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.fuchsia : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primaryText : AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.showSelected});

  final bool showSelected;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              showSelected ? Icons.luggage_outlined : Icons.search_off_rounded,
              size: 44,
              color: AppColors.mutedText,
            ),
            const SizedBox(height: 12),
            Text(
              context.t(showSelected ? 'map.tripEmpty' : 'map.listNoMatch'),
              textAlign: TextAlign.center,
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
