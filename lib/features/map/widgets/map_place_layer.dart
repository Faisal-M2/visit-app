import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';

// ─────────────────────────────────────────────────────────────
// MapPlaceDotsLayer — one marker per place, culled to the viewport
// ─────────────────────────────────────────────────────────────

/// Renders one marker per place, culled to the visible viewport. Shows a
/// small category dot when zoomed out and the full circle when zoomed in.
/// Rebuilds on camera change because it reads [MapCamera.of].
/// Used by the map screen ([MapView]) inside its [FlutterMap] children.
class MapPlaceDotsLayer extends StatelessWidget {
  const MapPlaceDotsLayer({
    super.key,
    required this.places,
    required this.selectedIds,
    required this.onTap,
  });

  final List<MapPlace> places;
  final Set<String> selectedIds;
  final void Function(MapPlace) onTap;

  // Zoom at/above which a place becomes its full photo circle.
  static const double _detailZoom = 14.0;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final bounds = camera.visibleBounds;
    final zoom = camera.zoom;
    final detailed = zoom >= _detailZoom;

    // Dot grows with zoom so the region view stays tiny dots (not a blanket
    // of circles), then becomes the full 40px circle when zoomed in.
    final t = ((zoom - 8.0) / (_detailZoom - 8.0)).clamp(0.0, 1.0);
    final dotSize = 5.0 + 8.0 * t; // ~5px at region zoom -> ~13px near detail

    final markers = <Marker>[];
    for (final place in places) {
      final point = LatLng(place.latitude, place.longitude);
      if (!bounds.contains(point)) continue;
      final selected = selectedIds.contains(place.id);
      markers.add(
        Marker(
          point: point,
          width: detailed ? 40 : dotSize,
          height: detailed ? 40 : dotSize,
          child: detailed
              ? _PlaceMarker(
                  place: place,
                  selected: selected,
                  onTap: () => onTap(place),
                )
              : _PlaceDot(
                  category: place.category,
                  size: dotSize,
                  selected: selected,
                  onTap: () => onTap(place),
                ),
        ),
      );
    }
    return MarkerLayer(markers: markers);
  }
}

// ─────────────────────────────────────────────────────────────
// _PlaceDot — small category-coloured dot shown when zoomed out
// ─────────────────────────────────────────────────────────────

class _PlaceDot extends StatelessWidget {
  const _PlaceDot({
    required this.category,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final MapPlaceCategory category;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(category);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : style.color,
          shape: BoxShape.circle,
          // Gold ring marks a selected (trip) place; thin white ring otherwise.
          border: selected
              ? Border.all(color: AppColors.gold, width: 2)
              : size >= 9
              ? Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1)
              : null,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _PlaceMarker — full 40px photo circle shown when zoomed in
// ─────────────────────────────────────────────────────────────

class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({
    required this.place,
    required this.selected,
    required this.onTap,
  });

  final MapPlace place;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage =
        place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: style.color,
              shape: BoxShape.circle,
              // Gold ring when the place is in the trip, else the category ring.
              border: Border.all(
                color: selected ? AppColors.gold : style.color,
                width: selected ? 3 : 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: hasImage
                  ? Image.network(
                      place.imageUrl!,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.low,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      errorBuilder: (_, _, _) => _IconFallback(style: style),
                    )
                  : _IconFallback(style: style),
            ),
          ),
          if (selected)
            const Positioned(right: -2, top: -2, child: _SelectedBadge()),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _SelectedBadge — gold check badge on a selected place marker
// ─────────────────────────────────────────────────────────────

class _SelectedBadge extends StatelessWidget {
  const _SelectedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.gold,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: const Icon(Icons.check, size: 10, color: Colors.white),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _IconFallback — category icon shown when the place photo fails
// ─────────────────────────────────────────────────────────────

class _IconFallback extends StatelessWidget {
  const _IconFallback({required this.style});

  final MapCategoryStyle style;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: style.color,
      child: Center(child: Icon(style.icon, size: 20, color: Colors.white)),
    );
  }
}
