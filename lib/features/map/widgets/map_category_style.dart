import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/map_place.dart';

/// Visual style (colour + icon + label) for each map place category.
/// Shared by the markers, the legend, and the filter sheet.
class MapCategoryStyle {
  const MapCategoryStyle(this.color, this.icon, this.label);

  final Color color;
  final IconData icon;
  final String label;

  static MapCategoryStyle of(MapPlaceCategory category) {
    return switch (category) {
      MapPlaceCategory.cafe => const MapCategoryStyle(
        AppColors.categoryOrange,
        Icons.local_cafe_rounded,
        'Cafe',
      ),
      MapPlaceCategory.restaurant => const MapCategoryStyle(
        AppColors.categoryCoral,
        Icons.restaurant_rounded,
        'Restaurant',
      ),
      MapPlaceCategory.hotel => const MapCategoryStyle(
        AppColors.categoryCyan,
        Icons.hotel_rounded,
        'Hotel',
      ),
      MapPlaceCategory.event => const MapCategoryStyle(
        AppColors.categoryPurple,
        Icons.celebration_rounded,
        'Event',
      ),
      MapPlaceCategory.attraction => const MapCategoryStyle(
        AppColors.categoryGreen,
        Icons.attractions_rounded,
        'Attraction',
      ),
      MapPlaceCategory.other => const MapCategoryStyle(
        AppColors.blue,
        Icons.place_rounded,
        'Place',
      ),
    };
  }
}

/// Capitalises a region key (e.g. "khobar" -> "Khobar") for display.
String formatRegionLabel(String region) {
  if (region.isEmpty) return region;
  return region[0].toUpperCase() + region.substring(1);
}
