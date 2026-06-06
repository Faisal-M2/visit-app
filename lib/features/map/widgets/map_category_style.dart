import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';

/// Visual style (colour + icon + translation key) for each map place category.
/// Shared by the markers, the dots, and the filter sheet.
class MapCategoryStyle {
  const MapCategoryStyle(this.color, this.icon, this.labelKey);

  final Color color;
  final IconData icon;

  /// easy_localization key, e.g. `map.categories.cafe`.
  final String labelKey;

  static MapCategoryStyle of(MapPlaceCategory category) {
    return switch (category) {
      MapPlaceCategory.cafe => const MapCategoryStyle(
        AppColors.categoryOrange,
        Icons.local_cafe_rounded,
        'map.categories.cafe',
      ),
      MapPlaceCategory.restaurant => const MapCategoryStyle(
        AppColors.categoryCoral,
        Icons.restaurant_rounded,
        'map.categories.restaurant',
      ),
      MapPlaceCategory.hotel => const MapCategoryStyle(
        AppColors.categoryCyan,
        Icons.hotel_rounded,
        'map.categories.hotel',
      ),
      MapPlaceCategory.event => const MapCategoryStyle(
        AppColors.categoryPurple,
        Icons.celebration_rounded,
        'map.categories.event',
      ),
      MapPlaceCategory.attraction => const MapCategoryStyle(
        AppColors.categoryGreen,
        Icons.attractions_rounded,
        'map.categories.attraction',
      ),
      MapPlaceCategory.other => const MapCategoryStyle(
        AppColors.blue,
        Icons.place_rounded,
        'map.categories.place',
      ),
    };
  }
}

/// Localized category label for [category].
String mapCategoryLabel(BuildContext context, MapPlaceCategory category) =>
    context.t(MapCategoryStyle.of(category).labelKey);

/// Localized region name (reuses the shared `regions.*` keys, e.g. الخبر).
String regionLabel(BuildContext context, String region) =>
    region.isEmpty ? '' : context.t('regions.$region');

/// Localized "~45 min" / "~2 h" style duration. [approx] adds the ~ prefix.
String formatVisitDuration(
  BuildContext context,
  int minutes, {
  bool approx = true,
}) {
  if (minutes < 60) {
    return context.t(
      approx ? 'map.durationMinApprox' : 'map.durationMin',
      namedArgs: {'value': '$minutes'},
    );
  }
  final hours = minutes / 60;
  final rounded = hours == hours.roundToDouble()
      ? hours.toStringAsFixed(0)
      : hours.toStringAsFixed(1);
  return context.t(
    approx ? 'map.durationHourApprox' : 'map.durationHour',
    namedArgs: {'value': rounded},
  );
}
