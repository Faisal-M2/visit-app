import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/map/widgets/map_filter_sheet.dart';
import 'package:visit_app/features/map/widgets/map_heatmap_layer.dart';
import 'package:visit_app/features/map/widgets/map_places_list_sheet.dart';
import 'package:visit_app/features/trip/view/trip_builder_view.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// Interactive map of the Eastern Province showing cafes, restaurants,
/// events and attractions, with category / area / budget / time filters.
class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  // Dark basemap that matches the app's dark theme. CartoDB "dark_all"
  // raster tiles render identically on web, iOS and Android.
  static const String _tileUrl =
      'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
  static const String _userAgent = 'com.kashet.visit_app';

  // Subtle translucent tint drawn once over the basemap. Must stay low-alpha
  // (it sits on top of the tiles). Higher alpha = darker/more tinted.
  static const Color _mapTint = Color(0x1A140A16);

  // Fallback camera if there are no places to fit (centre of the province).
  static final LatLng _provinceCenter = LatLng(26.45, 50.05);

  // Keeps the camera within the Eastern Province so you can't zoom/pan out
  // into the whole (mostly empty) world — which is what caused the freeze.
  static final LatLngBounds _easternBounds = LatLngBounds(
    LatLng(25.55, 49.30),
    LatLng(27.45, 50.65),
  );

  final MapController _controller = MapController();
  bool _didInitialFit = false;
  bool _showHeatmap = false;

  void _fitTo(List<MapPlace> places) {
    if (places.isEmpty) return;
    if (places.length == 1) {
      _controller.move(
        LatLng(places.first.latitude, places.first.longitude),
        13,
      );
      return;
    }
    _controller.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(
          places.map((p) => LatLng(p.latitude, p.longitude)).toList(),
        ),
        padding: const EdgeInsets.all(64),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();
    final trip = context.watch<TripViewModel>();

    if (viewModel.hasError && viewModel.isEmpty) {
      return CustomErrorWidget(
        message: viewModel.errorMessage?.isNotEmpty == true
            ? viewModel.errorMessage!
            : context.t('map.loadError'),
        onRetry: viewModel.loadPlaces,
      );
    }

    if (viewModel.isLoading && viewModel.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.fuchsia),
      );
    }

    final places = viewModel.filteredPlaces;

    // Fit to all places once, after the first load.
    if (!_didInitialFit && viewModel.places.isNotEmpty) {
      _didInitialFit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitTo(viewModel.places);
      });
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _provinceCenter,
            initialZoom: 8.2,
            // minZoom bounds how far out you can zoom (the freeze came from
            // zooming out into the whole world); containCenter keeps panning
            // within the region without fighting the viewport size.
            minZoom: 8,
            maxZoom: 18,
            backgroundColor: AppColors.background,
            cameraConstraint: CameraConstraint.containCenter(
              bounds: _easternBounds,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: _tileUrl,
              userAgentPackageName: _userAgent,
              // Retain/prefetch fewer tiles so zooming doesn't churn.
              panBuffer: 0,
              keepBuffer: 1,
            ),
            // Single cheap tint overlay so the dark basemap picks up a faint
            // app cast without hurting performance.
            const Positioned.fill(
              child: IgnorePointer(child: ColoredBox(color: _mapTint)),
            ),
            // Snapchat-style crowd heat (popularity × time of day).
            if (_showHeatmap)
              MapHeatmapLayer(places: places, now: DateTime.now()),
            // User location: soft accuracy halo + dot.
            if (viewModel.userLocation != null)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: viewModel.userLocation!,
                    radius: 16,
                    useRadiusInMeter: false,
                    color: AppColors.blue.withValues(alpha: 0.18),
                    borderColor: AppColors.blue.withValues(alpha: 0.45),
                    borderStrokeWidth: 1,
                  ),
                ],
              ),
            // Every place is its own marker: a small category-coloured dot
            // when zoomed out, expanding into the full circle when zoomed in.
            // Self-culls to the viewport so hundreds of dots stay fast.
            _PlaceDotsLayer(
              places: places,
              selectedIds: trip.selectedPlaceIds,
              onTap: (place) => _showPlaceSheet(context, place),
            ),
            if (viewModel.userLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: viewModel.userLocation!,
                    width: 22,
                    height: 22,
                    child: const _UserLocationDot(),
                  ),
                ],
              ),
          ],
        ),

        // Result count pill (top-left) — tap to open the list of places.
        Positioned(
          left: 12,
          top: 12,
          child: SafeArea(
            child: _CountPill(count: places.length, onTap: _openPlacesList),
          ),
        ),

        // Build-a-trip entry (top-right) — opens the guided Trip Builder quiz.
        Positioned(
          right: 12,
          top: 12,
          child: SafeArea(
            child: _BuildTripPill(onTap: () => TripBuilderView.push(context)),
          ),
        ),

        // Action buttons (bottom-right): fit to results, locate me, filters.
        Positioned(
          right: 16,
          bottom: trip.hasSelection ? 96 : 24,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapActionButton(
                  icon: Icons.local_fire_department_rounded,
                  tooltip: _showHeatmap
                      ? context.t('map.showPins')
                      : context.t('map.crowdHeatmap'),
                  active: _showHeatmap,
                  onTap: () => setState(() => _showHeatmap = !_showHeatmap),
                ),
                const SizedBox(height: 12),
                _MapActionButton(
                  icon: Icons.fit_screen_rounded,
                  tooltip: context.t('map.fitToResults'),
                  onTap: () => _fitTo(places),
                ),
                const SizedBox(height: 12),
                _MapActionButton(
                  icon: Icons.my_location_rounded,
                  tooltip: context.t('map.myLocation'),
                  busy: viewModel.isLocating,
                  onTap: _onLocate,
                ),
                const SizedBox(height: 12),
                _FilterButton(
                  activeCount: viewModel.activeFilterCount,
                  onTap: () => MapFilterSheet.show(context),
                ),
              ],
            ),
          ),
        ),

        // Trip estimate bar — based on the places the user selected, not the
        // filtered results. Tap to review the trip; X to clear it.
        if (trip.hasSelection)
          Positioned(
            left: 12,
            right: 12,
            bottom: 16,
            child: SafeArea(
              child: _EstimateBar(
                count: trip.selectedCount,
                budget: trip.tripBudget,
                minutes: trip.tripMinutes,
                title: trip.title,
                onTap: () => TripItineraryView.push(context),
                onClear: trip.clearSelection,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _onLocate() async {
    final viewModel = context.read<MapViewModel>();
    final location = await viewModel.locateUser();
    if (!mounted) return;
    if (location != null) {
      _controller.move(location, 13);
    } else if (viewModel.locationError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(viewModel.locationError!)));
    }
  }

  void _openPlacesList({bool showSelected = false}) {
    MapPlacesListSheet.show(
      context,
      showSelected: showSelected,
      onPlaceTap: (place) {
        _controller.move(LatLng(place.latitude, place.longitude), 15);
        _showPlaceSheet(context, place);
      },
    );
  }

  void _showPlaceSheet(BuildContext context, MapPlace place) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PlaceDetailSheet(place: place),
    );
  }
}

/// Renders one marker per place, culled to the visible viewport. Shows a
/// small category dot when zoomed out and the full circle when zoomed in.
/// Rebuilds on camera change because it reads [MapCamera.of].
class _PlaceDotsLayer extends StatelessWidget {
  const _PlaceDotsLayer({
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

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.6),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.place_rounded, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(
                context.t('map.places', namedArgs: {'count': '$count'}),
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: AppColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Branded "Build a trip" entry that opens the guided quiz. Sits opposite the
/// count pill so the two trip entry points (manual list vs. guided) are both
/// reachable from the map's top edge.
class _BuildTripPill extends StatelessWidget {
  const _BuildTripPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fuchsia,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                context.t('trip.openBuilder'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.busy = false,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool busy;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? AppColors.fuchsia : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: active ? AppColors.fuchsia : AppColors.border,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: busy ? null : onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryText,
                    ),
                  )
                : Icon(icon, color: AppColors.primaryText, size: 22),
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.activeCount, required this.onTap});

  final int activeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fuchsia,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                context.t('map.filters'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (activeCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$activeCount',
                    style: const TextStyle(
                      color: AppColors.fuchsia,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EstimateBar extends StatelessWidget {
  const _EstimateBar({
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

class _PlaceDetailSheet extends StatelessWidget {
  const _PlaceDetailSheet({required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final selected = context.watch<TripViewModel>().isSelected(place);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        // Cap the height and scroll, so the action buttons are never pushed
        // off-screen and content never overflows.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (place.imageUrl != null &&
                  place.imageUrl!.trim().isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: NetworkImageFill(url: place.imageUrl!),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: style.color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(style.icon, color: style.color, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${context.t(style.labelKey)} · '
                          '${regionLabel(context, place.region)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (place.rating > 0) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      place.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              if (place.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  place.description,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Flexible(
                    child: _InfoChip(
                      icon: Icons.payments_outlined,
                      label: place.priceFrom <= 0
                          ? context.t('map.free')
                          : context.t(
                              'map.priceFrom',
                              namedArgs: {
                                'price': place.priceFrom.toStringAsFixed(0),
                                'currency': place.currencyCode,
                              },
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: _InfoChip(
                      icon: Icons.schedule_rounded,
                      label: formatVisitDuration(
                        context,
                        place.avgVisitMinutes,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Add / remove this place from the trip the estimate is based on.
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.read<TripViewModel>().toggleSelected(place),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: selected
                        ? AppColors.gold
                        : AppColors.primaryText,
                    side: BorderSide(
                      color: selected ? AppColors.gold : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.add_circle_outline_rounded,
                    size: 20,
                  ),
                  label: Text(
                    context.t(
                      selected ? 'map.removeFromTrip' : 'map.addToTrip',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.t('map.getThere'),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _RideButton(
                      label: context.t('map.uber'),
                      icon: Icons.local_taxi_rounded,
                      background: const Color(0xFF000000),
                      foreground: Colors.white,
                      onTap: () => _openUber(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RideButton(
                      label: context.t('map.directions'),
                      icon: Icons.directions_rounded,
                      background: AppColors.blue,
                      foreground: Colors.white,
                      onTap: () => _openMaps(context),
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

  // Opens Uber with the dropoff pre-set to this place. The universal link
  // opens the app if installed, otherwise the Uber web flow.
  //
  // Uber only populates the dropoff if `dropoff[formatted_address]` is present
  // alongside the coordinates — with lat/lng + nickname only, it opens the app
  // but leaves the destination empty.
  Future<void> _openUber(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final address = place.address != null && place.address!.trim().isNotEmpty
        ? place.address!
        : '${place.name}, ${regionLabel(context, place.region)}';
    final uri = Uri.parse(
      'https://m.uber.com/ul/?action=setPickup&pickup=my_location'
      '&dropoff[latitude]=${place.latitude}'
      '&dropoff[longitude]=${place.longitude}'
      '&dropoff[nickname]=${Uri.encodeComponent(place.name)}'
      '&dropoff[formatted_address]=${Uri.encodeComponent(address)}',
    );
    await _launchExternal(messenger, uri, context.t('map.openError'));
  }

  // Opens Google Maps with directions to this place (uses the device's
  // current location as the start). Opens the app if installed, else web.
  Future<void> _openMaps(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${place.latitude},${place.longitude}',
    );
    await _launchExternal(messenger, uri, context.t('map.openError'));
  }

  Future<void> _launchExternal(
    ScaffoldMessengerState messenger,
    Uri uri,
    String errorMessage,
  ) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.secondaryText),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RideButton extends StatelessWidget {
  const _RideButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
