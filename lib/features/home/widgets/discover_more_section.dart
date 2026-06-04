import 'package:flutter/material.dart';
import 'package:visit_app/core/widgets/section_title.dart';
import 'package:visit_app/data/models/discover_item.dart';
import 'package:visit_app/features/home/widgets/star_image_tile.dart';

class DiscoverMoreSection extends StatelessWidget {
  const DiscoverMoreSection({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.items,
    this.onViewAll,
    this.onItemTap,
  });

  final String title;
  final String actionLabel;
  final List<DiscoverItem> items;
  final VoidCallback? onViewAll;
  final ValueChanged<DiscoverItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 28, 0, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: SectionTitle(
              title: title,
              action: actionLabel,
              onAction: onViewAll,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 126,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) => StarImageTile(
                item: items[index],
                onTap: onItemTap != null
                    ? () => onItemTap!(items[index])
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
