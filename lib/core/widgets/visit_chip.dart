import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────
// VisitChip — standard selectable pill (rounded-99). Used by the
// AI Trip and Trip Builder option pickers.
// ─────────────────────────────────────────────────────────────
class VisitChip extends StatelessWidget {
  const VisitChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.fuchsia.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? AppColors.fuchsia : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primaryText : AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// VisitMiniChip — tiny non-interactive icon + label tag, used for
// inline metadata (e.g. trip stop duration/category).
// ─────────────────────────────────────────────────────────────
class VisitMiniChip extends StatelessWidget {
  const VisitMiniChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.mutedText),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// VisitFilterChip — toggleable filter chip (rounded-14) with an
// optional leading icon and a configurable accent colour. Used by
// the map filter sheet (area + category chips).
// ─────────────────────────────────────────────────────────────
class VisitFilterChip extends StatelessWidget {
  const VisitFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.accentColor = AppColors.fuchsia,
    this.selectedFillAlpha = 0.16,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Optional leading icon, tinted with [accentColor] (category chips).
  final IconData? icon;

  /// Accent colour for the selected border, fill and icon.
  final Color accentColor;

  /// Opacity of the [accentColor] fill when selected.
  final double selectedFillAlpha;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: selectedFillAlpha)
              : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accentColor : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppColors.primaryText
                    : AppColors.secondaryText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
