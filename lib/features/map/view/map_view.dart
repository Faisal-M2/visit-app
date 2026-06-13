import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_controls.dart';
import 'package:visit_app/features/map/widgets/map_detail_sheet.dart';
import 'package:visit_app/features/map/widgets/map_estimate_bar.dart';
import 'package:visit_app/features/map/widgets/map_filter_sheet.dart';
import 'package:visit_app/features/map/widgets/map_heatmap_layer.dart';
import 'package:visit_app/features/map/widgets/map_place_layer.dart';
import 'package:visit_app/features/map/widgets/map_places_list_sheet.dart';
import 'package:visit_app/features/map/widgets/map_user_dot.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/view/trip_start_view.dart';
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

  // Translucent app-background tint drawn over the basemap so the map blends
  // with the app's dark navy theme. It sits above the tiles but below the place
  // markers, so dots/photos stay fully visible. This is AppColors.background
  // (#0A1C28) at ~70% — raise/lower the alpha for a stronger/weaker app cast.
  static const Color _mapTint = Color(0xB30A1C28);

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
            // Drive the initial camera only once the map is ready. Doing this in
            // a post-frame callback (before the controller is ready, while the
            // map builds off-screen in the tab PageView) left tiles unpainted
            // until a gesture — the "map only loads after I touch it" bug.
            onMapReady: () {
              if (_didInitialFit) return;
              final all = context.read<MapViewModel>().places;
              if (all.isEmpty) return;
              _didInitialFit = true;
              _fitTo(all);
            },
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
            MapPlaceDotsLayer(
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
                    child: const MapUserLocationDot(),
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
            child: MapCountPill(count: places.length, onTap: _openPlacesList),
          ),
        ),

        // Build-a-trip entry (top-right) — opens the guided Trip Builder quiz.
        Positioned(
          right: 12,
          top: 12,
          child: SafeArea(
            child: MapBuildTripPill(onTap: () => TripStartView.push(context)),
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
                MapActionButton(
                  icon: Icons.local_fire_department_rounded,
                  tooltip: _showHeatmap
                      ? context.t('map.showPins')
                      : context.t('map.crowdHeatmap'),
                  active: _showHeatmap,
                  onTap: () => setState(() => _showHeatmap = !_showHeatmap),
                ),
                const SizedBox(height: 12),
                MapActionButton(
                  icon: Icons.fit_screen_rounded,
                  tooltip: context.t('map.fitToResults'),
                  onTap: () => _fitTo(places),
                ),
                const SizedBox(height: 12),
                MapActionButton(
                  icon: Icons.my_location_rounded,
                  tooltip: context.t('map.myLocation'),
                  busy: viewModel.isLocating,
                  onTap: _onLocate,
                ),
                const SizedBox(height: 12),
                MapFilterButton(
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
              child: MapEstimateBar(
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
      builder: (_) => MapPlaceDetailSheet(place: place),
    );
  }
}
