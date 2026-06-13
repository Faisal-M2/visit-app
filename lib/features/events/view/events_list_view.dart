import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/home/home_content.dart';

/// Full-screen "View All" list of events, rendered as rich single-column
/// cards modelled on the HungerStation restaurant card (inset rounded hero,
/// favourite heart, category badge, and a brand logo overlapping the image)
/// adapted to the app's dark theme. Uses the existing event data only.
class EventsListView extends StatefulWidget {
  const EventsListView({
    super.key,
    required this.title,
    required this.items,
    required this.favoriteIds,
    required this.onItemTap,
    required this.onFavoriteTap,
  });

  final String title;
  final List<HomeEventCard> items;
  final Set<String> favoriteIds;
  final ValueChanged<HomeEventCard> onItemTap;
  final ValueChanged<String> onFavoriteTap;

  @override
  State<EventsListView> createState() => _EventsListViewState();
}

class _EventsListViewState extends State<EventsListView> {
  late final Set<String> _favorites = {...widget.favoriteIds};

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.remove(id)) _favorites.add(id);
    });
    widget.onFavoriteTap(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(widget.title),
        leading: const BackButton(),
      ),
      body: widget.items.isEmpty
          ? Center(
              child: Text(
                'No events yet',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              itemCount: widget.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 18),
              itemBuilder: (context, index) {
                final item = widget.items[index];
                return _EventListCard(
                  item: item,
                  isFavorite: _favorites.contains(item.id),
                  onTap: () => widget.onItemTap(item),
                  onFavoriteTap: () => _toggleFavorite(item.id),
                );
              },
            ),
    );
  }
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final HomeEventCard item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  // Image geometry — used to place the overlapping logo.
  static const double _imageHeight = 180;
  static const double _logoSize = 94;
  static const double _logoStart = 16;
  static const double _infoPad = 14;
  static const double _imageCorner = 24; // matches the card radius
  // Horizontal space the title/meta must leave so the logo never covers them.
  static const double _titleInset = _logoStart + _logoSize - _infoPad + 12;

  // Notch carved out of the image so it scoops around the logo.
  static const double _notchInset = _logoStart + _logoSize / 2;
  static const double _notchRadius = _logoSize / 2 + 8;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final category = item.tags.isNotEmpty ? item.tags.first : null;
    final chips = item.tags.skip(1).toList(growable: false);
    // Logo top: bottom of the image minus part of the logo, so it overlaps.
    const logoTop = _imageHeight - (_logoSize * 0.5);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero image (flush to card edges, top corners rounded) ─
                ClipPath(
                  clipper: _LogoNotchClipper(
                    isRtl: isRtl,
                    inset: _notchInset,
                    notchRadius: _notchRadius,
                    corner: _imageCorner,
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
                            end: 12,
                            bottom: 12,
                            child: _DateBadge(label: item.dateLabel),
                          ),
                      ],
                    ),
                  ),
                ),
                // ── Info ────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + meta sit beside the overlapping logo.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: _titleInset),
                          Expanded(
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
                              ],
                            ),
                          ),
                        ],
                      ),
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
            // ── Brand logo, overlapping the image bottom-start ──────────
            PositionedDirectional(
              start: _logoStart,
              top: logoTop,
              child: _Logo(url: item.logoUrl, title: item.title),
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
          const Icon(Icons.local_activity_outlined,
              size: 13, color: AppColors.gold),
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

class _Logo extends StatelessWidget {
  const _Logo({required this.url, required this.title});

  final String? url;
  final String title;

  @override
  Widget build(BuildContext context) {
    const size = _EventListCard._logoSize;
    final hasLogo = url != null && url!.trim().isNotEmpty;
    final letter = title.trim().isNotEmpty ? title.trim()[0].toUpperCase() : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        // Circle in the card colour, with a ring the same colour — it merges
        // into the card while cutting a clean margin in the image scoop.
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(color: AppColors.surface, width: 4),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasLogo
          ? Padding(
              padding: const EdgeInsets.all(11),
              child: NetworkImageFill(url: url!, fit: BoxFit.contain),
            )
          : Center(
              child: Text(
                letter,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
    );
  }
}

/// Clips the hero image to a rounded rectangle with a circular bite taken out
/// of the bottom-start corner, so the image scoops around the overlapping logo
/// (HungerStation-style). The bite reveals the card colour behind, giving the
/// logo a uniform "merge" gap.
class _LogoNotchClipper extends CustomClipper<Path> {
  const _LogoNotchClipper({
    required this.isRtl,
    required this.inset,
    required this.notchRadius,
    required this.corner,
  });

  /// Distance of the notch centre from the start edge of the image.
  final double inset;
  final double notchRadius;
  final double corner;
  final bool isRtl;

  @override
  Path getClip(Size size) {
    final base = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: Radius.circular(corner),
          topRight: Radius.circular(corner),
        ),
      );
    final cx = isRtl ? size.width - inset : inset;
    final notch = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(cx, size.height), radius: notchRadius),
      );
    return Path.combine(PathOperation.difference, base, notch);
  }

  @override
  bool shouldReclip(_LogoNotchClipper oldClipper) =>
      oldClipper.isRtl != isRtl ||
      oldClipper.inset != inset ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.corner != corner;
}

/// The event period, shown as a solid SDA-blue pill on the hero image
/// (image-2 style). Always shows the date label text as-is.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.fuchsia,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
        ),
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
