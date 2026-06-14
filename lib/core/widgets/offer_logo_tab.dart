import 'package:flutter/material.dart';

/// Partner/brand logos shown on the offer card tab, keyed by offer id.
const Map<String, String> offerLogoAssets = {
  'grand-hyatt': 'assets/images/path1093-3.jpg',
};

/// White rounded corner tab anchored to the top-left of an offer card — the
/// frame a partner/brand logo sits on. Used by the Explore Offers cards and
/// their "View All" list.
class OfferLogoTab extends StatelessWidget {
  const OfferLogoTab({
    super.key,
    this.width = 120,
    this.cornerRadius = 24,
    this.logoAsset,
  });

  /// Tab width; height follows the image's aspect ratio.
  final double width;

  /// Top-left corner radius — set to the host card's radius so the tab hugs
  /// the corner cleanly.
  final double cornerRadius;

  /// Optional partner logo painted on the white tab.
  final String? logoAsset;

  /// The tab art's solid fill (#FAFBFD), sampled from the asset.
  static const Color _fill = Color(0xFFFAFBFD);

  /// The art's baked top-left corner curve reaches ~0.28×width in; its rounding
  /// is larger than the card's, so we backfill the gap up to here.
  static const double _cornerSpan = 0.32;

  /// The art's height as a fraction of its width (756×359 source).
  static const double _aspect = 0.475;

  @override
  Widget build(BuildContext context) {
    final patch = width * _cornerSpan;
    final tabHeight = width * _aspect;
    return Stack(
      alignment: Alignment.topLeft,
      children: [
        // Fill the corner crescent (the art's round is bigger than the card's)
        // so the photo behind doesn't peek through. Its straight right/bottom
        // edges sit under the art's opaque fill, so only the gap shows.
        ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(cornerRadius),
          ),
          child: Container(width: patch, height: patch, color: _fill),
        ),
        Image.asset('assets/images/patterns/logo-part.png', width: width),
        if (logoAsset != null)
          // Brand logo centered on the white tab (within its opaque silhouette,
          // clear of the top-left corner cut and bottom-right curve).
          Positioned(
            left: width * 0.13,
            top: tabHeight * 0.27,
            right: width * 0.13,
            bottom: tabHeight * 0.25,
            child: Image.asset(logoAsset!, fit: BoxFit.contain),
          ),
      ],
    );
  }
}
