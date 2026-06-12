import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

/// Bottom-sheet content with directions options for a destination:
/// Uber, Careem, and Google Maps launchers.
class DestinationGettingThereSheet extends StatelessWidget {
  const DestinationGettingThereSheet({
    super.key,
    required this.destinationTitle,
    required this.onLaunchMaps,
  });

  final String destinationTitle;

  /// Called with the app key to open: 'uber', 'careem', or 'googlemaps'.
  final void Function(String app) onLaunchMaps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const Icon(Icons.route_outlined, color: AppColors.blue, size: 28),
          const SizedBox(height: 12),
          Text(
            context.t(
              'detail.gettingTo',
              namedArgs: {'destination': destinationTitle},
            ),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.t('detail.gettingThereBody'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onLaunchMaps('uber'),
                  icon: const Icon(Icons.local_taxi_outlined),
                  label: Text(context.t('detail.uber')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onLaunchMaps('careem'),
                  icon: const Icon(Icons.directions_car_outlined),
                  label: Text(context.t('detail.careem')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF1DB954),
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => onLaunchMaps('googlemaps'),
              icon: const Icon(Icons.map_outlined),
              label: Text(context.t('detail.openGoogleMaps')),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
