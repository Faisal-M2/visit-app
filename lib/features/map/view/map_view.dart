import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/map/widgets/map_filter_sheet.dart';
import 'package:visit_app/features/map/widgets/map_places_list_sheet.dart';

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

    if (viewModel.hasError && viewModel.isEmpty) {
      return CustomErrorWidget(
        message: viewModel.errorMessage?.isNotEmpty == true
            ? viewModel.errorMessage!
            : 'Could not load the map.',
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
            // Single cheap tint overlay (one layer, no per-tile saveLayer)
            // so the basemap picks up a faint app cast without hurting perf.
            const Positioned.fill(
              child: IgnorePointer(child: ColoredBox(color: _mapTint)),
            ),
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
            // Clustered place markers — keeps the map fast with hundreds of
            // pins (only the visible handful load photos when zoomed in).
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                maxClusterRadius: 48,
                size: const Size(46, 46),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(50),
                maxZoom: 16,
                markers: [
                  for (final place in places)
                    Marker(
                      point: LatLng(place.latitude, place.longitude),
                      width: 40,
                      height: 40,
                      child: _PlaceMarker(
                        place: place,
                        onTap: () => _showPlaceSheet(context, place),
                      ),
                    ),
                ],
                builder: (context, markers) => _ClusterBubble(
                  count: markers.length,
                ),
              ),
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

        // Action buttons (bottom-right): fit to results, locate me, filters.
        Positioned(
          right: 16,
          bottom: viewModel.hasActiveFilters ? 96 : 24,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapActionButton(
                  icon: Icons.fit_screen_rounded,
                  tooltip: 'Fit to results',
                  onTap: () => _fitTo(places),
                ),
                const SizedBox(height: 12),
                _MapActionButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'My location',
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

        // Live estimate bar (only when filters are active).
        if (viewModel.hasActiveFilters)
          Positioned(
            left: 12,
            right: 12,
            bottom: 16,
            child: SafeArea(
              child: _EstimateBar(
                count: places.length,
                budget: viewModel.estimatedBudget,
                minutes: viewModel.estimatedMinutes,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.locationError!)),
      );
    }
  }

  void _openPlacesList() {
    MapPlacesListSheet.show(
      context,
      onPlaceTap: (place) {
        _controller.move(LatLng(place.latitude, place.longitude), 15);
        _showPlaceSheet(context, place);
      },
    );
  }

  void _showPlaceSheet(BuildContext context, MapPlace place) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PlaceDetailSheet(place: place),
    );
  }
}

class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({required this.place, required this.onTap});

  final MapPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage = place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: style.color,
          shape: BoxShape.circle,
          // Coloured ring keeps categories distinguishable even with a photo.
          border: Border.all(color: style.color, width: 2.5),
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

class _ClusterBubble extends StatelessWidget {
  const _ClusterBubble({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.fuchsia,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        count > 999 ? '999+' : '$count',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: count > 99 ? 12 : 14,
        ),
      ),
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
                '$count ${count == 1 ? 'place' : 'places'}',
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

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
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
              const Text(
                'Filters',
                style: TextStyle(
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
  });

  final int count;
  final double budget;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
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
      child: Row(
        children: [
          _EstimateItem(
            icon: Icons.place_rounded,
            label: 'Places',
            value: '$count',
          ),
          _divider(),
          _EstimateItem(
            icon: Icons.payments_outlined,
            label: 'Est. budget',
            value: count == 0 ? '—' : '~${budget.toStringAsFixed(0)} SAR',
          ),
          _divider(),
          _EstimateItem(
            icon: Icons.schedule_rounded,
            label: 'Est. time',
            value: count == 0 ? '—' : '~${_formatMinutes(minutes)}',
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 32,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: AppColors.border,
  );

  static String _formatMinutes(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes / 60;
    final rounded = hours == hours.roundToDouble()
        ? hours.toStringAsFixed(0)
        : hours.toStringAsFixed(1);
    return '$rounded h';
  }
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
          if (place.imageUrl != null && place.imageUrl!.trim().isNotEmpty) ...[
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
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${style.label} · ${formatRegionLabel(place.region)}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (place.rating > 0)
                Row(
                  children: [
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
                ),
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
              _InfoChip(
                icon: Icons.payments_outlined,
                label: place.priceFrom <= 0
                    ? 'Free'
                    : 'from ${place.priceFrom.toStringAsFixed(0)} ${place.currencyCode}',
              ),
              const SizedBox(width: 10),
              _InfoChip(
                icon: Icons.schedule_rounded,
                label: _formatDuration(place.avgVisitMinutes),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '~$minutes min';
    final hours = minutes / 60;
    final rounded = hours == hours.roundToDouble()
        ? hours.toStringAsFixed(0)
        : hours.toStringAsFixed(1);
    return '~$rounded h';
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
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
