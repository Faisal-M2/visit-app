import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';

/// Blue glowing dot marking the user's current location on the map.
/// Used by the map screen ([MapView]) inside a [MarkerLayer].
class MapUserLocationDot extends StatelessWidget {
  const MapUserLocationDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.6),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
