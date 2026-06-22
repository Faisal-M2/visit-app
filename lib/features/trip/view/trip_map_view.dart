import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// A focused map that shows ONLY the stops in the user's current trip, numbered
/// in visiting order and connected by a route line. Includes an "Open in Google
/// Maps" action that launches turn-by-turn directions with the stops as
/// waypoints.
class TripMapView extends StatelessWidget {
  const TripMapView({super.key});

  // Dark basemap matching the main map.
  static const String _tileUrl =
      'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
  static const String _userAgent = 'com.kashet.visit_app';

  static Future<void> push(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TripMapView()));
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripViewModel>();
    // Only stops with real coordinates can be plotted (places added from
    // destination/event pages may not carry a lat/lng).
    final stops = trip.selectedPlaces
        .where((p) => p.latitude != 0 && p.longitude != 0)
        .toList();
    final points = stops.map((p) => LatLng(p.latitude, p.longitude)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(count: stops.length),
            Expanded(
              child: points.isEmpty
                  ? const _NoLocations()
                  : FlutterMap(
                      options: MapOptions(
                        initialCameraFit: points.length >= 2
                            ? CameraFit.coordinates(
                                coordinates: points,
                                padding: const EdgeInsets.all(64),
                              )
                            : null,
                        initialCenter: points.length == 1
                            ? points.first
                            : const LatLng(26.3, 50.1),
                        initialZoom: points.length == 1 ? 14 : 11,
                        minZoom: 5,
                        maxZoom: 18,
                        backgroundColor: AppColors.background,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: _tileUrl,
                          userAgentPackageName: _userAgent,
                        ),
                        if (points.length >= 2)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: points,
                                color: AppColors.fuchsia.withValues(
                                  alpha: 0.85,
                                ),
                                strokeWidth: 4,
                              ),
                            ],
                          ),
                        MarkerLayer(
                          markers: [
                            for (var i = 0; i < points.length; i++)
                              Marker(
                                point: points[i],
                                width: 34,
                                height: 34,
                                child: _NumberPin(number: i + 1),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
            _GoogleMapsButton(stops: stops),
          ],
        ),
      ),
    );
  }
}

// ── App bar ──────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  const _AppBar({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            context.t('trip.itinerary.title'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          if (count > 0)
            Text(
              context.t('map.places', namedArgs: {'count': '$count'}),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Numbered map pin ──────────────────────────────────────────────────────────

class _NumberPin extends StatelessWidget {
  const _NumberPin({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Center(
        child: Text(
          '$number',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

// ── No-locations state ────────────────────────────────────────────────────────

class _NoLocations extends StatelessWidget {
  const _NoLocations();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wrong_location_outlined,
              size: 56,
              color: AppColors.border,
            ),
            const SizedBox(height: 16),
            Text(
              context.t('trip.itinerary.noLocations'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Open-in-Google-Maps button ────────────────────────────────────────────────

class _GoogleMapsButton extends StatelessWidget {
  const _GoogleMapsButton({required this.stops});

  final List<MapPlace> stops;

  /// Builds a Google Maps directions URL with the stops as ordered waypoints.
  Uri _directionsUri() {
    final coords = stops.map((p) => '${p.latitude},${p.longitude}').toList();
    if (coords.length == 1) {
      return Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': coords.first,
        'travelmode': 'driving',
      });
    }
    final params = <String, String>{
      'api': '1',
      'origin': coords.first,
      'destination': coords.last,
      'travelmode': 'driving',
    };
    if (coords.length > 2) {
      params['waypoints'] = coords.sublist(1, coords.length - 1).join('|');
    }
    return Uri.https('www.google.com', '/maps/dir/', params);
  }

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.t('map.openError');
    try {
      final ok = await launchUrl(
        _directionsUri(),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(errorText)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(errorText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = stops.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: enabled ? () => _open(context) : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.fuchsia,
            disabledBackgroundColor: AppColors.surface,
            foregroundColor: Colors.white,
            disabledForegroundColor: AppColors.mutedText,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.directions_rounded, size: 20),
          label: Text(
            context.t('trip.itinerary.openInMaps'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
