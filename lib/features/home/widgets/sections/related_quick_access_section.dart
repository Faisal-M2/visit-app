import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_cards.dart';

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
                return EventCard(
                  item: event,
                  isFavorite: favoriteIds.contains(event.id),
                  onTap: () => onItemTap(event),
                  onFavoriteTap: () => onFavoriteTap(event.id),
                  flushDateBadge: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
