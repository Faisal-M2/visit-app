import 'package:flutter/material.dart';
import 'package:visit_app/core/widgets/perspective_hover_card.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_cards.dart';
import 'package:visit_app/features/home/widgets/shared/home_section_layout.dart';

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
      return DesktopGridSection(
        title: title,
        actionLabel: actionLabel,
        onViewAll: onViewAll,
        itemCount: items.length,
        crossAxisCount: 3,
        mainAxisExtent: 350,
        itemBuilder: (context, index) => PerspectiveHoverCard(
          glowColor: const Color(0x66FF2D95),
          child: AttractionCard(item: items[index]),
        ),
      );
    }
    return HorizontalSection(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      height: 312,
      itemCount: items.length,
      itemBuilder: (context, index) => AttractionCard(item: items[index]),
    );
  }
}
