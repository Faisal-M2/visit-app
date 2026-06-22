import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';

import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_badges.dart';

/// Rich single-column event card for the events "View All" list: rounded hero
/// image with a favourite heart, category badge and date pill, then the title,
/// location/time meta and tag/price pills below.
class EventListCard extends StatelessWidget {
  const EventListCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final HomeEventCard item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  static const double _imageHeight = 180;
  static const double _imageCorner = 24; // matches the card radius

  @override
  Widget build(BuildContext context) {
    final category = item.tags.isNotEmpty ? item.tags.first : null;
    final chips = item.tags.skip(1).toList(growable: false);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero image (flush to card edges, top corners rounded) ─
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_imageCorner),
              ),
              child: SizedBox(
                height: _imageHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageFill(
                      url: item.imageUrl,
                      alignment: const Alignment(0, -0.5),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [Color(0x55000000), Color(0x00000000)],
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 10,
                      top: 10,
                      child: _HeartButton(
                        isFavorite: isFavorite,
                        onTap: onFavoriteTap,
                      ),
                    ),
                    if (category != null)
                      PositionedDirectional(
                        end: 10,
                        top: 10,
                        child: _CategoryBadge(label: category),
                      ),
                    if (item.dateLabel.isNotEmpty)
                      PositionedDirectional(
                        start: 0,
                        bottom: 0,
                        child: DateRangeBadge(label: item.dateLabel),
                      ),
                  ],
                ),
              ),
            ),
            // ── Info ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (item.subtitle.isNotEmpty)
                    _MetaRow(
                      icon: Icons.location_on_outlined,
                      text: item.subtitle,
                    ),
                  if (item.durationLabel != null &&
                      item.durationLabel!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    _MetaRow(
                      icon: Icons.access_time_rounded,
                      text: item.durationLabel!,
                    ),
                  ],
                  if (chips.isNotEmpty || item.priceLabel.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in chips)
                          _Pill(
                            label: tag,
                            color: AppColors.elevatedSurface,
                            textColor: AppColors.secondaryText,
                          ),
                        if (item.priceLabel.isNotEmpty)
                          _Pill(
                            label: item.priceLabel,
                            color: AppColors.gold.withValues(alpha: 0.16),
                            textColor: AppColors.gold,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x4D0A1C28),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: isFavorite ? AppColors.fuchsia : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xCC0A1C28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_activity_outlined,
            size: 13,
            color: AppColors.gold,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.mutedText),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12.5,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
