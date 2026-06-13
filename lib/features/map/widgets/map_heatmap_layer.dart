import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/map_place.dart';

/// Snapchat-Map-style heat overlay. Each place contributes a warm glow whose
/// intensity = popularity (Google review count) × a time-of-day "busyness"
/// curve, so the hotspots shift through the day. Overlapping glows add up, so
/// dense/popular areas burn brightest.
///
/// This is a presentation-only proxy for live crowds — swap [MapPlace]s for
/// real presence points later without touching the painter.
class MapHeatmapLayer extends StatelessWidget {
  const MapHeatmapLayer({super.key, required this.places, required this.now});

  final List<MapPlace> places;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _HeatPainter(camera: camera, places: places, now: now),
        ),
      ),
    );
  }
}

class _HeatPainter extends CustomPainter {
  _HeatPainter({required this.camera, required this.places, required this.now});

  final MapCamera camera;
  final List<MapPlace> places;
  final DateTime now;

  @override
  void paint(Canvas canvas, Size size) {
    // Paint all glows into one layer so they blend additively with each other
    // (not with the map below it).
    final bounds = Offset.zero & size;
    canvas.saveLayer(bounds, Paint());

    for (final place in places) {
      final weight = _weight(place);
      if (weight <= 0.02) continue;

      final offset = camera.latLngToScreenOffset(
        LatLng(place.latitude, place.longitude),
      );
      final radius = 10.0 + 26.0 * weight;

      // Cull glows fully off-screen.
      if (offset.dx < -radius ||
          offset.dy < -radius ||
          offset.dx > size.width + radius ||
          offset.dy > size.height + radius) {
        continue;
      }

      // Brand gold glow (AppColors.gold). Additive blending brightens the
      // busiest cores toward warm amber — reads as "heat" and matches the app
      // identity (replacing the old magenta).
      final paint = Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.18 * weight),
            AppColors.gold.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: offset, radius: radius));

      canvas.drawCircle(offset, radius, paint);
    }

    canvas.restore();
  }

  /// 0..1 popularity (log-scaled review count) × time-of-day factor.
  double _weight(MapPlace place) {
    final pop = math.log(1 + place.userRatingCount) / math.log(1 + 15000);
    final popN = pop.clamp(0.0, 1.0);
    return (0.15 + 0.85 * popN) * _timeFactor(place.category);
  }

  /// Category-specific "how busy right now" curve, 0.2..1.0.
  double _timeFactor(MapPlaceCategory category) {
    final h = now.hour + now.minute / 60.0;
    final weekend =
        now.weekday == DateTime.friday || now.weekday == DateTime.saturday;

    double bell(double center, double width) =>
        math.exp(-math.pow(h - center, 2) / (2 * width * width));

    return switch (category) {
      MapPlaceCategory.cafe =>
        (0.4 + 0.6 * math.max(bell(9, 2.2), bell(16.5, 2.6))).clamp(0.2, 1.0),
      MapPlaceCategory.restaurant =>
        (0.3 + 0.7 * math.max(bell(13.5, 1.6), bell(20.5, 2.1))).clamp(
          0.2,
          1.0,
        ),
      MapPlaceCategory.hotel => (0.5 + 0.4 * bell(22, 4)).clamp(0.3, 1.0),
      MapPlaceCategory.attraction =>
        ((weekend ? 0.6 : 0.4) + 0.6 * bell(18.5, 3.5)).clamp(0.25, 1.0),
      MapPlaceCategory.event => (0.3 + 0.7 * bell(20.5, 3)).clamp(0.2, 1.0),
      MapPlaceCategory.other => 0.4,
    };
  }

  @override
  bool shouldRepaint(_HeatPainter old) {
    return old.camera.center != camera.center ||
        old.camera.zoom != camera.zoom ||
        old.places.length != places.length ||
        old.now != now;
  }
}
