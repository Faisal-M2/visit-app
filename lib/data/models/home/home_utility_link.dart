import 'package:flutter/material.dart';

/// A utility link row (icon + title) in the Home utility links section.
class HomeUtilityLink {
  const HomeUtilityLink({
    required this.id,
    required this.title,
    required this.icon,
  });

  final String id;
  final String title;
  final IconData icon;
}
