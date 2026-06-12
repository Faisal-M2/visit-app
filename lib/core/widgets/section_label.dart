import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// A small heading above a section of content. Optionally prefixed with a
/// leading [icon] (rendered in a row, as on the City About page).
///
/// Consolidates the per-feature `_SectionLabel` / `_SectionHeader` widgets.
/// The default [style] matches the plain bold label (AI Trip); callers with a
/// different look (uppercased account labels, muted map-filter labels, the
/// large icon header on City About) pass their own [style] and/or [icon].
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.style = _defaultStyle,
    this.icon,
    this.iconColor = AppColors.gold,
    this.iconSize = 20,
    this.iconGap = 9,
  });

  static const TextStyle _defaultStyle = TextStyle(
    color: AppColors.primaryText,
    fontSize: 15,
    fontWeight: FontWeight.w800,
  );

  final String text;
  final TextStyle style;

  /// Optional leading icon; when set the label is laid out as an icon + text row.
  final IconData? icon;
  final Color iconColor;
  final double iconSize;
  final double iconGap;

  @override
  Widget build(BuildContext context) {
    final label = Text(text, style: style);
    if (icon == null) return label;
    return Row(
      children: [
        Icon(icon, color: iconColor, size: iconSize),
        SizedBox(width: iconGap),
        Expanded(child: label),
      ],
    );
  }
}
