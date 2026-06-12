import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// MapPlaceDetailSheet — bottom sheet with a place's full details
// ─────────────────────────────────────────────────────────────

/// Bottom sheet showing a place's photo, details, add-to-trip toggle and
/// ride/directions shortcuts. Opened from the map screen ([MapView]) when a
/// place marker or list item is tapped.
class MapPlaceDetailSheet extends StatelessWidget {
  const MapPlaceDetailSheet({super.key, required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final selected = context.watch<TripViewModel>().isSelected(place);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        // Cap the height and scroll, so the action buttons are never pushed
        // off-screen and content never overflows.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (place.imageUrl != null &&
                  place.imageUrl!.trim().isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: NetworkImageFill(url: place.imageUrl!),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: style.color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(style.icon, color: style.color, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${context.t(style.labelKey)} · '
                          '${regionLabel(context, place.region)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (place.rating > 0) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      place.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              if (place.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  place.description,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Flexible(
                    child: _InfoChip(
                      icon: Icons.payments_outlined,
                      label: place.priceFrom <= 0
                          ? context.t('map.free')
                          : context.t(
                              'map.priceFrom',
                              namedArgs: {
                                'price': place.priceFrom.toStringAsFixed(0),
                                'currency': place.currencyCode,
                              },
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: _InfoChip(
                      icon: Icons.schedule_rounded,
                      label: formatVisitDuration(
                        context,
                        place.avgVisitMinutes,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Add / remove this place from the trip the estimate is based on.
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.read<TripViewModel>().toggleSelected(place),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: selected
                        ? AppColors.gold
                        : AppColors.primaryText,
                    side: BorderSide(
                      color: selected ? AppColors.gold : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.add_circle_outline_rounded,
                    size: 20,
                  ),
                  label: Text(
                    context.t(
                      selected ? 'map.removeFromTrip' : 'map.addToTrip',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.t('map.getThere'),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _RideButton(
                      label: context.t('map.uber'),
                      icon: Icons.local_taxi_rounded,
                      background: const Color(0xFF000000),
                      foreground: Colors.white,
                      onTap: () => _openUber(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RideButton(
                      label: context.t('map.directions'),
                      icon: Icons.directions_rounded,
                      background: AppColors.blue,
                      foreground: Colors.white,
                      onTap: () => _openMaps(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Opens Uber with the dropoff pre-set to this place. The universal link
  // opens the app if installed, otherwise the Uber web flow.
  //
  // Uber only populates the dropoff if `dropoff[formatted_address]` is present
  // alongside the coordinates — with lat/lng + nickname only, it opens the app
  // but leaves the destination empty.
  Future<void> _openUber(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final address = place.address != null && place.address!.trim().isNotEmpty
        ? place.address!
        : '${place.name}, ${regionLabel(context, place.region)}';
    final uri = Uri.parse(
      'https://m.uber.com/ul/?action=setPickup&pickup=my_location'
      '&dropoff[latitude]=${place.latitude}'
      '&dropoff[longitude]=${place.longitude}'
      '&dropoff[nickname]=${Uri.encodeComponent(place.name)}'
      '&dropoff[formatted_address]=${Uri.encodeComponent(address)}',
    );
    await _launchExternal(messenger, uri, context.t('map.openError'));
  }

  // Opens Google Maps with directions to this place (uses the device's
  // current location as the start). Opens the app if installed, else web.
  Future<void> _openMaps(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${place.latitude},${place.longitude}',
    );
    await _launchExternal(messenger, uri, context.t('map.openError'));
  }

  Future<void> _launchExternal(
    ScaffoldMessengerState messenger,
    Uri uri,
    String errorMessage,
  ) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}

// ─────────────────────────────────────────────────────────────
// _InfoChip — small bordered chip showing price / visit duration
// ─────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.secondaryText),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _RideButton — full-width Uber / directions action button
// ─────────────────────────────────────────────────────────────

class _RideButton extends StatelessWidget {
  const _RideButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
