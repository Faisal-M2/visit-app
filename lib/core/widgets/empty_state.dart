import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// Centered empty/placeholder state: an optional [icon] above a [title] and
/// optional [subtitle]. Used by list, trip, favorites and AI screens when
/// there's nothing to show.
///
/// Superset of the old per-feature `_EmptyState` / `_EmptyHint` /
/// `_EmptyFavorites` widgets — the size/colour/spacing/style params let each
/// call site reproduce its original look exactly. Omit [icon] for a pure-text
/// hint (e.g. the AI trip empty hint).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon,
    this.iconSize = 48,
    this.iconColor = AppColors.border,
    required this.title,
    this.titleStyle,
    this.subtitle,
    this.subtitleStyle,
    this.padding = const EdgeInsets.all(32),
    this.iconGap = 16,
    this.subtitleGap = 8,
  });

  final IconData? icon;
  final double iconSize;
  final Color iconColor;
  final String title;
  final TextStyle? titleStyle;
  final String? subtitle;
  final TextStyle? subtitleStyle;
  final EdgeInsetsGeometry padding;

  /// Vertical gap between the icon and the title.
  final double iconGap;

  /// Vertical gap between the title and the subtitle.
  final double subtitleGap;

  @override
  Widget build(BuildContext context) {
    final resolvedTitleStyle =
        titleStyle ??
        const TextStyle(
          color: AppColors.secondaryText,
          fontSize: 15,
          height: 1.5,
        );

    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: iconSize, color: iconColor),
              SizedBox(height: iconGap),
            ],
            Text(title, textAlign: TextAlign.center, style: resolvedTitleStyle),
            if (subtitle != null) ...[
              SizedBox(height: subtitleGap),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style:
                    subtitleStyle ??
                    const TextStyle(color: AppColors.secondaryText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
