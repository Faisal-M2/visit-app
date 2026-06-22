import 'package:flutter/material.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_cards.dart';
import 'package:visit_app/features/home/widgets/shared/home_section_layout.dart';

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
      return DesktopGridSection(
        title: title,
        actionLabel: actionLabel,
        onViewAll: onViewAll,
        itemCount: items.length,
        crossAxisCount: 3,
        mainAxisExtent: 370,
        itemBuilder: (context, index) {
          final item = items[index];
          return EventCard(
            item: item,
            isFavorite: favoriteIds.contains(item.id),
            onTap: () => onItemTap(item),
            onFavoriteTap: () => onFavoriteTap(item.id),
            flushDateBadge: true,
          );
        },
      );
    }
    return HorizontalSection(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      height: 330,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return EventCard(
          item: item,
          isFavorite: favoriteIds.contains(item.id),
          onTap: () => onItemTap(item),
          onFavoriteTap: () => onFavoriteTap(item.id),
          flushDateBadge: true,
        );
      },
    );
  }
}
