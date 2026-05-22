import 'package:flutter/material.dart';

class IconMapper {
  IconMapper._();

  static IconData fromKey(String? key) {
    return switch (key) {
      'home_outlined' => Icons.home_outlined,
      'auto_awesome_outlined' => Icons.auto_awesome_outlined,
      'favorite_border' => Icons.favorite_border,
      'map_outlined' => Icons.map_outlined,
      'widgets_outlined' => Icons.widgets_outlined,
      'wallet_travel_outlined' => Icons.wallet_travel_outlined,
      'landscape_outlined' => Icons.landscape_outlined,
      'restaurant_outlined' => Icons.restaurant_outlined,
      'celebration_outlined' => Icons.celebration_outlined,
      'shopping_bag_outlined' => Icons.shopping_bag_outlined,
      'hotel_outlined' => Icons.hotel_outlined,
      'local_activity_outlined' => Icons.local_activity_outlined,
      'smart_toy_outlined' => Icons.smart_toy_outlined,
      _ => Icons.widgets_outlined,
    };
  }
}
