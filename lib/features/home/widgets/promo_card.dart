import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:visit_app/data/models/promotion.dart';

/// Visit Card promo. A crenellation strip caps the top edge, then the hero
/// artwork (a hand holding the Visit Sharqia card on a deep-indigo backdrop,
/// with the brand floral ornament baked in) fills the card body, with the copy
/// and CTA on the lower navy area.
class PromoCard extends StatelessWidget {
  const PromoCard({super.key, required this.promotion, required this.onCta});

  final Promotion promotion;
  final VoidCallback onCta;

  // Deep indigo navy of the Card Photo backdrop — the merlons and scrim
  // share it so the strip reads as the card's crenellated top edge.
  static const Color _photoNavy = Color(0xFF20266A);
  // Muted sage-teal CTA from the brand artwork.
  static const Color _ctaTeal = Color(0xFF5E8C8C);
  // path2.svg (pure crenellation) intrinsic ratio — rendered full-width via an
  // AspectRatio so it never overflows, same as the sign-in card.
  static const double _crenelAspect = 958.14392 / 62.014664; // width / height

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Crenellated top edge — merlons in the card navy, the notches reveal
          // the page background behind for the castle-wall silhouette. Full
          // width via AspectRatio so it can't overflow at any screen size.
          AspectRatio(
            aspectRatio: _crenelAspect,
            child: SvgPicture.asset(
              'assets/images/patterns/path2.svg',
              fit: BoxFit.fill,
              colorFilter: const ColorFilter.mode(_photoNavy, BlendMode.srcIn),
            ),
          ),
          // Gap between the crenellation strip and the card body.
          const SizedBox(height: 8),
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
                          promotion.title,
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
                          promotion.summary,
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
                          onPressed: onCta,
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
                            promotion.ctaLabel,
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
