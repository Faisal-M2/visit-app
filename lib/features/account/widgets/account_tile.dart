import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Section label style
// ─────────────────────────────────────────────────────────────────────────────

/// Style for the small uppercase section labels on the account page.
const TextStyle accountSectionLabelStyle = TextStyle(
  color: AppColors.mutedText,
  fontSize: 11,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.2,
);

// ─────────────────────────────────────────────────────────────────────────────
// Account tile
// ─────────────────────────────────────────────────────────────────────────────

/// A tappable settings/link row used on the account page: leading icon,
/// label, and a direction-aware chevron.
class AccountTile extends StatelessWidget {
  const AccountTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? labelColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? AppColors.secondaryText, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: labelColor ?? AppColors.primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.arrow_back_ios_new_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: iconColor ?? AppColors.mutedText,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}
