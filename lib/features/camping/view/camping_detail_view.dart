import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/features/camping/model/camping_trip.dart';
import 'package:visit_app/features/camping/widgets/kashet_logo.dart';
import 'package:visit_app/features/home/widgets/shared/home_badges.dart';

/// Detail page for a Kashet desert camping experience, with a clear
/// "Powered by Kashet" attribution and the recolored Kashet mark.
class CampingDetailView extends StatelessWidget {
  const CampingDetailView({super.key, required this.trip});

  final CampingTrip trip;

  void _book(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.t('camping.bookingSoon'))));
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.localeCode;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NetworkImageFill(url: trip.imageUrl),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x33000000), Color(0xCC0A1C28)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.location(loc),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        trip.title(loc),
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: trip.tags
                            .map((tag) => HomeTag(label: tag(loc)))
                            .toList(growable: false),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        trip.description(loc),
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _PoweredByKashet(),
                      const SizedBox(height: 140),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Back button over the hero.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.background.withValues(alpha: 0.6),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
          // Sticky booking bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BookingBar(trip: trip, onBook: () => _book(context)),
          ),
        ],
      ),
    );
  }
}

class _PoweredByKashet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const KashetLogo(size: 34),
          const SizedBox(width: 12),
          Text(
            context.t('camping.poweredBy'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.trip, required this.onBook});

  final CampingTrip trip;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t(
                    'camping.priceFrom',
                    namedArgs: {'amount': '${trip.priceFrom}'},
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  context.t('camping.perNight'),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onBook,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: Text(
              context.t('camping.bookNow'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
