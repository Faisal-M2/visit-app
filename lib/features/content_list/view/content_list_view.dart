import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/core/widgets/offer_logo_tab.dart';
import 'package:visit_app/features/home/widgets/shared/home_badges.dart';

/// Generic content list page used for "View All" and category browsing.
class ContentListView extends StatelessWidget {
  const ContentListView({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
    this.onItemTap,
  });

  final String title;
  final String? subtitle;
  final List<ContentListItem> items;

  /// Optional tap handler. When provided, cards become tappable.
  final ValueChanged<ContentListItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(title),
        leading: const BackButton(),
      ),
      body: items.isEmpty
          ? Center(
              child: Text(
                'No items yet',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            )
          : CustomScrollView(
              slivers: [
                if (subtitle != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.86,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _ContentCard(item: items[index], onTap: onItemTap),
                      childCount: items.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
    );
  }
}

class ContentListItem {
  const ContentListItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.badge,
    this.imageUrl = '',
    this.priceLabel,
    this.oldPriceLabel,
    this.priceBadge = false,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? badge;
  final String imageUrl;
  final String? priceLabel;
  final String? oldPriceLabel;

  /// When true, the price renders as the maroon [PriceBadge] on the image
  /// (offers) instead of a plain gold label.
  final bool priceBadge;
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.item, this.onTap});

  final ContentListItem item;
  final ValueChanged<ContentListItem>? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageFill(url: item.imageUrl),
                  // Offers carry the top-left logo frame (matches the home card).
                  if (item.priceBadge)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: OfferLogoTab(
                        width: 118,
                        cornerRadius: 20,
                        logoAsset: offerLogoAssets[item.id],
                      ),
                    ),
                  if (item.badge != null)
                    // Offer cards carry the logo tab at the top-start, so their
                    // category badge moves to the top-end (right in LTR).
                    PositionedDirectional(
                      start: item.priceBadge ? null : 10,
                      end: item.priceBadge ? 10 : null,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.fuchsia.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            color: AppColors.fuchsia,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (item.priceBadge && (item.priceLabel?.isNotEmpty ?? false))
                    PositionedDirectional(
                      start: 10,
                      bottom: 8,
                      child: PriceBadge(
                        priceLabel: item.priceLabel!,
                        oldPriceLabel: item.oldPriceLabel ?? '',
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                        height: 1.25,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (!item.priceBadge && item.priceLabel != null)
                    Text(
                      item.priceLabel!,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;
    return GestureDetector(
      onTap: () => onTap!(item),
      behavior: HitTestBehavior.opaque,
      child: card,
    );
  }
}
