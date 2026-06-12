import 'package:flutter/material.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_section_layout.dart';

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
    return SectionShell(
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
