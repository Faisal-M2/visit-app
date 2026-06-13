import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';

/// Hero header sliver for the destination detail screen: cover image with a
/// dark-to-background gradient overlay, premium rating row, and large title.
class DestinationDetailHeader extends StatelessWidget {
  const DestinationDetailHeader({super.key, required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      automaticallyImplyLeading: false,
      expandedHeight: 356,
      pinned: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: destination.id.isNotEmpty
                  ? destination.id
                  : 'detail_${destination.slug}',
              child: NetworkImageFill(url: destination.imageUrl),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xAA000000),
                    Color(0x00000000),
                    AppColors.background,
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 20,
              end: 20,
              bottom: 34,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.gold,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        context.t(
                          'detail.premiumRated',
                          namedArgs: {'rating': destination.rating.toString()},
                        ),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    destination.title,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.copyWith(fontSize: 38),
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
