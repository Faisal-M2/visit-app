import 'package:flutter/material.dart';
import 'package:visit_app/core/utils/icon_mapper.dart';

class NavigationItem {
  const NavigationItem({
    required this.icon,
    required this.routeKey,
    required this.label,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String routeKey;
  final String label;
  final String title;
  final String subtitle;

  factory NavigationItem.fromJson(Map<String, dynamic> json) {
    return NavigationItem(
      icon: IconMapper.fromKey(json['icon_key'] as String?),
      routeKey: json['route_key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
    );
  }
}
