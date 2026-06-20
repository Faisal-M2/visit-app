import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';

/// Deals & offers page — cinema-style "free ticket" bundles
/// (e.g. take 3 tickets, 1 is free) attached to real bookable events.
/// Reached from the home "Get it now" banner.
class DealsView extends StatelessWidget {
  const DealsView({super.key});

  // Offer styling per card, matched to events by position.
  static const List<_DealStyle> _deals = [
    _DealStyle('bundle2', AppColors.fuchsia),
    _DealStyle('bundle4', AppColors.categoryBlue),
    _DealStyle('family', AppColors.categoryPurple),
    _DealStyle('weekday', AppColors.categoryGreen),
  ];

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final destinations = viewModel.destinations;
    final copy = viewModel.copy;

    // Pair each offer with a bookable event.
    final cards = <Widget>[];
    final count = destinations.length < _deals.length
        ? destinations.length
        : _deals.length;
    for (var i = 0; i < count; i++) {
      cards.add(
        _DealCard(
          dealKey: _deals[i].id,
          accent: _deals[i].accent,
          destination: destinations[i],
          copy: copy,
        ),
      );
      cards.add(const SizedBox(height: 16));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(context.t('deals.title')),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
        children: [
          Text(
            context.t('deals.subtitle'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 15,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          ...cards,
          const SizedBox(height: 4),
          _HowItWorks(),
        ],
      ),
    );
  }
}

class _DealStyle {
  const _DealStyle(this.id, this.accent);

  final String id;
  final Color accent;
}

class _DealCard extends StatelessWidget {
  const _DealCard({
    required this.dealKey,
    required this.accent,
    required this.destination,
    required this.copy,
  });

  final String dealKey;
  final Color accent;
  final Destination destination;
  final Map<String, String> copy;

  void _openBooking(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            DestinationDetailView(destination: destination, copy: copy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = 'deals.items.$dealKey';

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 210,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Blurred event image.
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Transform.scale(
                scale: 1.12,
                child: NetworkImageFill(url: destination.imageUrl),
              ),
            ),
            // Dark scrim for legible text.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x55000000), Color(0xDD000000)],
                ),
              ),
            ),
            // Offer + event content.
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Free-ticket badge.
                  if (dealKey != 'family')
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        context.t('$base.badge'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  const Spacer(),
                  // Event title.
                  Text(
                    destination.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Offer line.
                  Text(
                    context.t('$base.title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Book button → event booking page.
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _openBooking(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.fuchsia,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        context.t('detail.bookNow'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.fuchsia.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.fuchsia.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.fuchsia,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                context.t('deals.howItWorks'),
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.t('deals.howItWorksBody'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.t('deals.ctaHint'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
