import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/core/widgets/perspective_hover_card.dart';
import 'package:visit_app/core/widgets/section_title.dart';
import 'package:visit_app/data/models/home_content.dart';

class FeaturedCarouselSection extends StatelessWidget {
  const FeaturedCarouselSection({
    super.key,
    required this.items,
    required this.onItemTap,
  });

  final List<HomeFeatureCard> items;
  final ValueChanged<HomeFeatureCard> onItemTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = screenWidth.clamp(280.0, 430.0) - 42;

    return SizedBox(
      height: 232,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () => onItemTap(item),
            child: SizedBox(
              width: cardWidth,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageFill(url: item.imageUrl),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x22000000),
                            Color(0x33000000),
                            Color(0xEE000000),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.02,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class QuickAccessSection extends StatelessWidget {
  const QuickAccessSection({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onItemTap,
  });

  final List<HomeQuickAccessItem> items;
  final String? selectedId;
  final ValueChanged<HomeQuickAccessItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final labelFontFamily = AppTypography.fontFamilyFor(context.localeCode);
    return SizedBox(
      height: 124,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = selectedId == item.id;
          return GestureDetector(
            onTap: () => onItemTap(item),
            child: SizedBox(
              width: 76,
              child: Column(
                children: [
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOut,
                      padding: EdgeInsets.all(selected ? 4 : 0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? AppColors.fuchsia
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipOval(
                        child: NetworkImageFill(url: item.imageUrl),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    style: TextStyle(
                      color: selected
                          ? AppColors.fuchsia
                          : AppColors.secondaryText,
                      fontFamily: labelFontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                    child: Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class RelatedQuickAccessSection extends StatefulWidget {
  const RelatedQuickAccessSection({
    super.key,
    required this.item,
    required this.favoriteIds,
    required this.onItemTap,
    required this.onFavoriteTap,
  });

  final HomeQuickAccessItem? item;
  final Set<String> favoriteIds;
  final ValueChanged<HomeEventCard> onItemTap;
  final ValueChanged<String> onFavoriteTap;

  @override
  State<RelatedQuickAccessSection> createState() =>
      _RelatedQuickAccessSectionState();
}

class _RelatedQuickAccessSectionState extends State<RelatedQuickAccessSection>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final visible = item != null && item.relatedEvents.isNotEmpty;

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: visible
          ? AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.08),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _RelatedContent(
                key: ValueKey(item.id),
                item: item,
                favoriteIds: widget.favoriteIds,
                onItemTap: widget.onItemTap,
                onFavoriteTap: widget.onFavoriteTap,
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}

class _RelatedContent extends StatelessWidget {
  const _RelatedContent({
    super.key,
    required this.item,
    required this.favoriteIds,
    required this.onItemTap,
    required this.onFavoriteTap,
  });

  final HomeQuickAccessItem item;
  final Set<String> favoriteIds;
  final ValueChanged<HomeEventCard> onItemTap;
  final ValueChanged<String> onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.relatedTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.relatedSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 330,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: item.relatedEvents.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final event = item.relatedEvents[index];
                return _EventCard(
                  item: event,
                  isFavorite: favoriteIds.contains(event.id),
                  onTap: () => onItemTap(event),
                  onFavoriteTap: () => onFavoriteTap(event.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SharqiaSignInCard extends StatelessWidget {
  const SharqiaSignInCard({
    super.key,
    required this.cta,
    required this.onPressed,
    this.greeting,
  });

  final HomeSignInCta cta;
  final VoidCallback onPressed;
  final String? greeting;

  static const _radius = Radius.circular(24);
  static const _bottomRadius = BorderRadius.only(
    bottomLeft: _radius,
    bottomRight: _radius,
  );

  // SVG rendered with fitWidth so all battlements are visible (~23px at 360px wide).
  // We fix the box to 26px and offset the card below it, with 4px overlap at the
  // card top to hide the border seam.
  static const double _svgDisplayHeight = 26;
  static const double _cardTopOffset = 22;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: _cardTopOffset),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: _bottomRadius,
                border: Border.all(color: AppColors.brandLightBlue),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  _svgDisplayHeight - _cardTopOffset + 14,
                  18,
                  18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  Text(
                    greeting ?? cta.greeting,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.brandLightBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cta.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cta.summary,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: onPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: Text(
                      cta.buttonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: _svgDisplayHeight,
            width: double.infinity,
            child: SvgPicture.asset(
              'assets/images/patterns/path2.svg',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    ),
  );
  }
}

class SharqiaPromoBanner extends StatelessWidget {
  const SharqiaPromoBanner({
    super.key,
    required this.banner,
    required this.onPressed,
  });

  final HomePromoBanner banner;
  final VoidCallback onPressed;

  // Deep indigo navy of the Card Photo backdrop — the merlons and scrim share
  // it so the strip reads as the card's crenellated top edge.
  static const Color _photoNavy = Color(0xFF20266A);
  // Muted sage-teal CTA from the brand artwork.
  static const Color _ctaTeal = Color(0xFF5E8C8C);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Crenellated top edge — merlons in the card navy, the notches reveal
          // the page background behind for the castle-wall silhouette.
          SizedBox(
            height: 28,
            child: SvgPicture.asset(
              'assets/images/patterns/path3.svg',
              fit: BoxFit.fitWidth,
              colorFilter: const ColorFilter.mode(_photoNavy, BlendMode.srcIn),
            ),
          ),
          // Card body.
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            child: AspectRatio(
              aspectRatio: 0.95,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Hero artwork (hand + card + floral ornament baked in).
                  const ColoredBox(color: _photoNavy),
                  Image.asset(
                    'assets/images/Card Photo.jpg.jpeg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  // Gentle bottom scrim keeps the copy legible.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x0020266A), Color(0xCC20266A)],
                      ),
                    ),
                  ),
                  // Copy + CTA pinned to the lower area.
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 22,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          banner.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          banner.summary,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFC9D2E8),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: onPressed,
                          style: FilledButton.styleFrom(
                            backgroundColor: _ctaTeal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            banner.buttonLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverNavigationSection extends StatelessWidget {
  const DiscoverNavigationSection({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
    this.isDesktop = false,
  });

  final String title;
  final List<HomeNavigationCard> items;
  final ValueChanged<HomeNavigationCard> onItemTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: title,
      child: GridView.builder(
        itemCount: items.length,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 3 : 2,
          crossAxisSpacing: isDesktop ? 16 : 12,
          mainAxisSpacing: isDesktop ? 16 : 12,
          mainAxisExtent: isDesktop ? 140 : 96,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () => onItemTap(item),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageFill(url: item.imageUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x11000000), Color(0xDD000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Row(
                      children: [
                        Icon(item.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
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
        },
      ),
    );
  }
}

class HomeCategoryButtonGrid extends StatelessWidget {
  const HomeCategoryButtonGrid({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
    this.isDesktop = false,
  });

  final String title;
  final List<HomeCategoryButton> items;
  final ValueChanged<HomeCategoryButton> onItemTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final labelFontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return _SectionShell(
      title: title,
      child: GridView.builder(
        itemCount: items.length,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 6 : 4,
          crossAxisSpacing: isDesktop ? 20 : 12,
          mainAxisSpacing: isDesktop ? 24 : 18,
          mainAxisExtent: isDesktop ? 110 : 100,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () => onItemTap(item),
            child: Column(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.icon, color: Colors.white, size: 26),
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ).copyWith(fontFamily: labelFontFamily),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class EventCardListSection extends StatelessWidget {
  const EventCardListSection({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.items,
    required this.favoriteIds,
    required this.onViewAll,
    required this.onItemTap,
    required this.onFavoriteTap,
    this.isDesktop = false,
  });

  final String title;
  final String actionLabel;
  final List<HomeEventCard> items;
  final Set<String> favoriteIds;
  final VoidCallback onViewAll;
  final ValueChanged<HomeEventCard> onItemTap;
  final ValueChanged<String> onFavoriteTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return _DesktopGridSection(
        title: title,
        actionLabel: actionLabel,
        onViewAll: onViewAll,
        itemCount: items.length,
        crossAxisCount: 3,
        mainAxisExtent: 370,
        itemBuilder: (context, index) {
          final item = items[index];
          return _EventCard(
            item: item,
            isFavorite: favoriteIds.contains(item.id),
            onTap: () => onItemTap(item),
            onFavoriteTap: () => onFavoriteTap(item.id),
          );
        },
      );
    }
    return _HorizontalSection(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      height: 330,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _EventCard(
          item: item,
          isFavorite: favoriteIds.contains(item.id),
          onTap: () => onItemTap(item),
          onFavoriteTap: () => onFavoriteTap(item.id),
        );
      },
    );
  }
}

class OfferCardListSection extends StatelessWidget {
  const OfferCardListSection({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.items,
    required this.onViewAll,
    this.isDesktop = false,
  });

  final String title;
  final String actionLabel;
  final List<HomeOfferCard> items;
  final VoidCallback onViewAll;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return _DesktopGridSection(
        title: title,
        actionLabel: actionLabel,
        onViewAll: onViewAll,
        itemCount: items.length,
        crossAxisCount: 3,
        mainAxisExtent: 360,
        itemBuilder: (context, index) => PerspectiveHoverCard(
          child: _OfferCard(item: items[index]),
        ),
      );
    }
    return _HorizontalSection(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      height: 326,
      itemCount: items.length,
      itemBuilder: (context, index) => _OfferCard(item: items[index]),
    );
  }
}

class AttractionCardListSection extends StatelessWidget {
  const AttractionCardListSection({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.items,
    required this.onViewAll,
    this.isDesktop = false,
  });

  final String title;
  final String actionLabel;
  final List<HomeAttractionCard> items;
  final VoidCallback onViewAll;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return _DesktopGridSection(
        title: title,
        actionLabel: actionLabel,
        onViewAll: onViewAll,
        itemCount: items.length,
        crossAxisCount: 3,
        mainAxisExtent: 350,
        itemBuilder: (context, index) => PerspectiveHoverCard(
          glowColor: const Color(0x66FF2D95),
          child: _AttractionCard(item: items[index]),
        ),
      );
    }
    return _HorizontalSection(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      height: 312,
      itemCount: items.length,
      itemBuilder: (context, index) => _AttractionCard(item: items[index]),
    );
  }
}

class ExperienceGridSection extends StatelessWidget {
  const ExperienceGridSection({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
    this.isDesktop = false,
  });

  final String title;
  final List<HomeExperienceCard> items;
  final ValueChanged<HomeExperienceCard> onItemTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: title,
      child: GridView.builder(
        itemCount: items.length,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 4 : 2,
          crossAxisSpacing: isDesktop ? 16 : 12,
          mainAxisSpacing: isDesktop ? 16 : 12,
          mainAxisExtent: isDesktop ? 160 : 126,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () => onItemTap(item),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageFill(url: item.imageUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xDD000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class VisitStoreSection extends StatelessWidget {
  const VisitStoreSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.products,
    required this.paymentLink,
    required this.onViewAll,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final List<HomeProductCard> products;
  final String paymentLink;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      subtitle: subtitle,
      child: Column(
        children: [
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  _ProductCard(product: products[index]),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              paymentLink,
              style: const TextStyle(
                color: AppColors.fuchsia,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UtilityLinksSection extends StatelessWidget {
  const UtilityLinksSection({super.key, required this.items});

  final List<HomeUtilityLink> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(item.icon, color: AppColors.fuchsia),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.mutedText,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class WhatsOnSection extends StatelessWidget {
  const WhatsOnSection({
    super.key,
    required this.title,
    required this.items,
    this.isDesktop = false,
  });

  final String title;
  final List<HomeWhatsOnCard> items;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: title,
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.linkLabel,
                        style: const TextStyle(
                          color: AppColors.fuchsia,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class SocialFollowSection extends StatelessWidget {
  const SocialFollowSection({
    super.key,
    required this.items,
    required this.followLabel,
    required this.title,
    required this.headline,
    required this.subtitle,
  });

  final List<HomeSocialLink> items;
  final String followLabel;
  final String title;
  final String headline;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.fuchsia,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              headline,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 18),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.fuchsia.withValues(
                        alpha: 0.16,
                      ),
                      child: Icon(item.icon, color: AppColors.fuchsia),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.platform,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            item.handle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final uri = Uri.parse(item.url);
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.fuchsia,
                        side: const BorderSide(color: AppColors.fuchsia),
                      ),
                      child: Text(followLabel),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeFooterSection extends StatelessWidget {
  const HomeFooterSection({
    super.key,
    required this.footer,
    required this.selectedRating,
    required this.onRatingSelected,
    required this.onAddBusiness,
  });

  final HomeFooterContent footer;
  final String? selectedRating;
  final ValueChanged<String> onRatingSelected;
  final VoidCallback onAddBusiness;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            footer.poweredBy,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 64,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                footer.partnerLogosLabel,
                style: const TextStyle(color: AppColors.mutedText),
              ),
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onAddBusiness,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          footer.addBusinessTitle,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                footer.addBusinessSubtitle,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Directionality.of(context) == TextDirection.rtl
                                  ? Icons.arrow_back_ios_new_rounded
                                  : Icons.arrow_forward_ios_rounded,
                              color: AppColors.secondaryText,
                              size: 13,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Brand floral ornament in a navy tile.
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.fuchsia,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SvgPicture.asset(
                      'assets/images/patterns/path6.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  footer.ratingTitle,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  footer.ratingSubtitle,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(5, (index) {
                    final starValue = (index + 1).toString();
                    final filled =
                        selectedRating != null &&
                        int.tryParse(selectedRating!) != null &&
                        index < int.parse(selectedRating!);
                    return GestureDetector(
                      onTap: () => onRatingSelected(starValue),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: filled ? AppColors.gold : AppColors.mutedText,
                          size: 36,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            footer.copyright,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            footer.appVersion,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            footer.privacyPolicy,
            style: const TextStyle(color: AppColors.fuchsia, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _HorizontalSection extends StatelessWidget {
  const _HorizontalSection({
    required this.title,
    required this.actionLabel,
    required this.onViewAll,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onViewAll;
  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 0, 0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: SectionTitle(
              title: title,
              action: actionLabel,
              onAction: onViewAll,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: itemCount,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: itemBuilder,
            ),
          ),
        ],
      ),
    );
  }
}

/// Desktop grid layout for card sections — replaces horizontal scroll with a grid.
class _DesktopGridSection extends StatelessWidget {
  const _DesktopGridSection({
    required this.title,
    required this.actionLabel,
    required this.onViewAll,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 3,
    this.mainAxisExtent = 360,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onViewAll;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final int crossAxisCount;
  final double mainAxisExtent;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        children: [
          SectionTitle(
            title: title,
            action: actionLabel,
            onAction: onViewAll,
          ),
          const SizedBox(height: 16),
          GridView.builder(
            itemCount: itemCount,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: mainAxisExtent,
            ),
            itemBuilder: itemBuilder,
          ),
        ],
      ),
    );
  }
}

class _SectionShell extends StatelessWidget {
  const _SectionShell({
    required this.title,
    required this.child,
    this.actionLabel,
    this.onViewAll,
    this.subtitle,
  });

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onViewAll;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: title, action: actionLabel, onAction: onViewAll),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final HomeEventCard item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 252,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: SizedBox(
                height: 138,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageFill(url: item.imageUrl),
                    Positioned(
                      left: isRtl ? null : 0,
                      right: isRtl ? 0 : null,
                      bottom: 0,
                      child: _DateRangeBadge(label: item.dateLabel),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: IconButton.filledTonal(
                        onPressed: onFavoriteTap,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                        ),
                        color: isFavorite ? AppColors.fuchsia : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.tags
                        .map((tag) => _Tag(label: tag))
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      height: 1.25,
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

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.item});

  final HomeOfferCard item;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      width: 252,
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
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: SizedBox(
                  height: 132,
                  width: double.infinity,
                  child: NetworkImageFill(url: item.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Tag(label: item.category),
                    const SizedBox(height: 10),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: isRtl ? 14 : null,
            right: isRtl ? null : 14,
            top: 112,
            child: _PriceBadge(
              priceLabel: item.priceLabel,
              oldPriceLabel: item.oldPriceLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  const _PriceBadge({required this.priceLabel, required this.oldPriceLabel});

  final String priceLabel;
  final String oldPriceLabel;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final startingFrom = context.t('home.startingFrom');
    final price = priceLabel.replaceFirst(
      RegExp(
        r'^\s*(Starting from|' + RegExp.escape(startingFrom) + r')\s+',
        caseSensitive: false,
      ),
      '',
    );

    return ClipPath(
      clipper: _PriceBadgeClipper(isRtl: isRtl),
      child: Container(
        width: 96,
        height: 46,
        color: AppColors.fuchsia,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              startingFrom,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 7,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              price,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            if (oldPriceLabel.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                oldPriceLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriceBadgeClipper extends CustomClipper<Path> {
  const _PriceBadgeClipper({required bool isRtl}) : _isRtl = isRtl;

  final bool? _isRtl;
  bool get isRtl => _isRtl ?? false;

  @override
  Path getClip(Size size) {
    const curveDepth = 24.0;

    if (isRtl) {
      final curveStartX = size.width - curveDepth;
      return Path()
        ..moveTo(0, 0)
        ..lineTo(curveStartX, 0)
        ..quadraticBezierTo(
          size.width - 3,
          size.height * 0.28,
          size.width,
          size.height * 0.50,
        )
        ..quadraticBezierTo(
          size.width - 3,
          size.height * 0.72,
          curveStartX,
          size.height,
        )
        ..lineTo(0, size.height)
        ..close();
    }

    return Path()
      ..moveTo(curveDepth, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(curveDepth, size.height)
      ..quadraticBezierTo(3, size.height * 0.72, 0, size.height * 0.50)
      ..quadraticBezierTo(3, size.height * 0.28, curveDepth, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _PriceBadgeClipper oldClipper) =>
      oldClipper.isRtl != isRtl;
}

class _AttractionCard extends StatelessWidget {
  const _AttractionCard({required this.item});

  final HomeAttractionCard item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 252,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: SizedBox(
              height: 136,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageFill(url: item.imageUrl),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: _Badge(label: item.badge),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Tag(label: item.category),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.description,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final HomeProductCard product;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: SizedBox(
              height: 118,
              width: double.infinity,
              child: NetworkImageFill(url: product.imageUrl),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.priceLabel,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DateRangeBadge extends StatelessWidget {
  const _DateRangeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final dateTo = context.t('home.dateTo');
    final dates = _parseDateRange(label, dateTo);
    if (dates == null) return _Badge(label: label);

    return ClipPath(
      clipper: _DateRangeBadgeClipper(isRtl: isRtl),
      child: Container(
        width: 124,
        height: 44,
        color: AppColors.fuchsia,
        padding: EdgeInsetsDirectional.only(
          start: isRtl ? 0 : 2,
          end: isRtl ? 24 : 18,
        ),
        child: Row(
          children: [
            Expanded(
              child: _DateTile(
                day: dates.startDay,
                month: dates.startMonth,
                textAlign: isRtl ? TextAlign.right : TextAlign.center,
              ),
            ),
            SizedBox(
              width: 22,
              child: Text(
                dateTo,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
            ),
            Expanded(
              child: _DateTile(
                day: dates.endDay,
                month: dates.endMonth,
                textAlign: isRtl ? TextAlign.right : TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _DateRange? _parseDateRange(String value, String localizedSeparator) {
    final match = RegExp(
      r'^\s*(\d{1,2})\s+(.+?)\s+(?:to|' +
          RegExp.escape(localizedSeparator) +
          r')\s+(\d{1,2})\s+(.+?)\s*$',
      caseSensitive: false,
    ).firstMatch(value);
    if (match == null) return null;

    return _DateRange(
      startDay: match.group(1)!,
      startMonth: match.group(2)!,
      endDay: match.group(3)!,
      endMonth: match.group(4)!,
    );
  }
}

class _DateRangeBadgeClipper extends CustomClipper<Path> {
  const _DateRangeBadgeClipper({required bool isRtl}) : _isRtl = isRtl;

  final bool? _isRtl;
  bool get isRtl => _isRtl ?? false;

  @override
  Path getClip(Size size) {
    const curveDepth = 24.0;

    if (isRtl) {
      return Path()
        ..moveTo(size.width, 0)
        ..lineTo(curveDepth, 0)
        ..quadraticBezierTo(
          curveDepth - 3,
          size.height * 0.58,
          0,
          size.height * 0.72,
        )
        ..lineTo(0, size.height)
        ..lineTo(size.width, size.height)
        ..close();
    }

    final curveStartX = size.width - curveDepth;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(curveStartX, 0)
      ..quadraticBezierTo(
        curveStartX + 3,
        size.height * 0.58,
        size.width,
        size.height * 0.72,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _DateRangeBadgeClipper oldClipper) =>
      oldClipper.isRtl != isRtl;
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.day,
    required this.month,
    required this.textAlign,
  });

  final String day;
  final String month;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            maxLines: 1,
            textAlign: textAlign,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            month,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 7,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateRange {
  const _DateRange({
    required this.startDay,
    required this.startMonth,
    required this.endDay,
    required this.endMonth,
  });

  final String startDay;
  final String startMonth;
  final String endDay;
  final String endMonth;
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.fuchsia.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.fuchsia,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
