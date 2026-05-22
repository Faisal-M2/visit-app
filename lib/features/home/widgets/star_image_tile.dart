import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/four_point_star_clipper.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/discover_item.dart';

class StarImageTile extends StatelessWidget {
  const StarImageTile({super.key, required this.item, this.onTap});

  final DiscoverItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 106,
        child: Column(
          children: [
            SizedBox(
              width: 98,
              height: 98,
              child: ClipPath(
                clipper: FourPointStarClipper(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageFill(url: item.imageUrl),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.fuchsia.withValues(alpha: 0.36),
                          width: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
