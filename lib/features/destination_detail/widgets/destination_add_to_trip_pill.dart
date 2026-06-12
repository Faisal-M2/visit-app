import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

/// Outlined pill button that adds the destination to (or removes it from)
/// the user's trip, switching its label and luggage icon accordingly.
class DestinationAddToTripPill extends StatelessWidget {
  const DestinationAddToTripPill({
    super.key,
    required this.inTrip,
    required this.onTap,
  });

  final bool inTrip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = inTrip
        ? context.t('map.removeFromTrip')
        : context.t('map.addToTrip');
    final icon = inTrip ? Icons.luggage_rounded : Icons.luggage_outlined;
    final color = AppColors.fuchsia;

    return SizedBox(
      height: 42,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
