import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';

// ─────────────────────────────────────────────────────────────
// FavoriteCard — favourite destination row card (taps into detail)
// ─────────────────────────────────────────────────────────────

/// Row card for a favourited destination, showing its image, title, rating
/// and price; tapping opens [DestinationDetailView]. Used by [FavoritesView].
class FavoriteCard extends StatelessWidget {
  const FavoriteCard({
    super.key,
    required this.destination,
    required this.copy,
    required this.onRemove,
  });

  final Destination destination;
  final Map<String, String> copy;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              DestinationDetailView(destination: destination, copy: copy),
        ),
      ),
      child: _FavoriteRow(
        heroTag: 'fav_${destination.id}',
        imageUrl: destination.imageUrl,
        title: destination.title,
        onRemove: onRemove,
        trailing: Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 14),
            const SizedBox(width: 3),
            Text(
              destination.rating.toStringAsFixed(1),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              destination.price.isNotEmpty
                  ? destination.price
                  : context.t('common.free'),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FavoriteEventCard — favourite event row card (tap handled by caller)
// ─────────────────────────────────────────────────────────────

/// Row card for a favourited event, showing its image, title, date/subtitle
/// and price label; the tap action is provided by the caller. Used by
/// [FavoritesView].
class FavoriteEventCard extends StatelessWidget {
  const FavoriteEventCard({
    super.key,
    required this.event,
    required this.onTap,
    required this.onRemove,
  });

  final HomeEventCard event;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final subtitle = event.dateLabel.isNotEmpty
        ? event.dateLabel
        : event.subtitle;
    return GestureDetector(
      onTap: onTap,
      child: _FavoriteRow(
        heroTag: 'fav_event_${event.id}',
        imageUrl: event.imageUrl,
        title: event.title,
        onRemove: onRemove,
        trailing: Row(
          children: [
            if (subtitle.isNotEmpty)
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
            if (event.priceLabel.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                event.priceLabel,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _FavoriteRow — shared row layout for both favourite cards
// ─────────────────────────────────────────────────────────────

/// Shared row layout for a favourite card (image + title + trailing + remove).
class _FavoriteRow extends StatelessWidget {
  const _FavoriteRow({
    required this.heroTag,
    required this.imageUrl,
    required this.title,
    required this.trailing,
    required this.onRemove,
  });

  final String heroTag;
  final String imageUrl;
  final String title;
  final Widget trailing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadiusDirectional.horizontal(
              start: Radius.circular(20),
            ),
            child: SizedBox(
              width: 120,
              child: Hero(
                tag: heroTag,
                child: NetworkImageFill(url: imageUrl),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  trailing,
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.favorite_rounded, color: AppColors.fuchsia),
          ),
        ],
      ),
    );
  }
}
