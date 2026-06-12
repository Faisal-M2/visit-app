import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/home/home_content.dart';

class SharqiaSignInCard extends StatelessWidget {
  const SharqiaSignInCard({
    super.key,
    required this.cta,
    required this.onPressed,
    this.greeting,
  });

  final HomeSignInCta cta;
  final VoidCallback onPressed;
  final String? greeting;

  static const _radius = Radius.circular(24);
  static const _bottomRadius = BorderRadius.only(
    bottomLeft: _radius,
    bottomRight: _radius,
  );

  // The crenellated top edge is the brand SVG, rendered full-width via an
  // AspectRatio so it fills the card and scales without overflowing.
  static const double _crenelAspect = 958.14392 / 62.014664; // width / height

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        // Stretch makes the card take the full available width like the other
        // home cards (it previously shrank to its content inside a Stack).
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Crenellated (castle-wall) top edge — the brand SVG, full width.
          AspectRatio(
            aspectRatio: _crenelAspect,
            child: SvgPicture.asset(
              'assets/images/patterns/path2.svg',
              fit: BoxFit.fill,
            ),
          ),
          // Card body.
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: _bottomRadius,
              border: Border.fromBorderSide(
                BorderSide(color: AppColors.brandLightBlue),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    greeting ?? cta.greeting,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.brandLightBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cta.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cta.summary,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: onPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: Text(
                      cta.buttonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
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
