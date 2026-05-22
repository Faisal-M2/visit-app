import 'package:flutter/material.dart';
import 'package:visit_app/core/utils/color_parser.dart';
import 'package:visit_app/core/utils/icon_mapper.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.slug,
    required this.icon,
    required this.label,
    required this.color,
  });

  final String id;
  final String slug;
  final IconData icon;
  final String label;
  final Color color;

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: json['id'] as String,
      slug: json['slug'] as String? ?? '',
      icon: IconMapper.fromKey(json['icon_key'] as String?),
      label: json['label'] as String? ?? '',
      color: ColorParser.fromHex(json['color_hex'] as String?),
    );
  }
}
