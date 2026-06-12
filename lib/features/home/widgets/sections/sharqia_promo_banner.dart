import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:visit_app/data/models/home/home_content.dart';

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
          const SizedBox(height: 8),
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
