import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────
// EssentialsSection — titled card grouping a list of EssentialsItem rows
// ─────────────────────────────────────────────────────────────

/// Section header plus a bordered surface card listing [EssentialsItem]
/// rows separated by dividers. Used by [EssentialsView] to group the
/// contacts, tools, and information lists.
class EssentialsSection extends StatelessWidget {
  const EssentialsSection({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<EssentialsItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                items[index],
                if (index != items.length - 1)
                  const Divider(
                    color: AppColors.border,
                    height: 1,
                    indent: 56,
                    endIndent: 16,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// EssentialsItem — tappable icon + label row with a chevron
// ─────────────────────────────────────────────────────────────

/// Single tappable row (leading icon, label, directional chevron) inside an
/// [EssentialsSection]. Used by [EssentialsView] for each essentials entry.
class EssentialsItem extends StatelessWidget {
  const EssentialsItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: AppColors.fuchsia, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_ios_new_rounded
                    : Icons.arrow_forward_ios_rounded,
                color: AppColors.fuchsia,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
