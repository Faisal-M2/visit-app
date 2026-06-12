import 'package:flutter/material.dart';

/// A "discover more" navigation card on Home (image + icon + title).
class HomeNavigationCard {
  const HomeNavigationCard({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.icon,
  });

  final String id;
  final String title;
  final String imageUrl;
  final IconData icon;
}
