import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/home/home_content.dart';

const _heroImageUrl =
    'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/statics%20images/socile-media.png';

class SocialFollowSection extends StatelessWidget {
  const SocialFollowSection({
    super.key,
    required this.items,
    required this.followLabel,
    required this.title,
    required this.headline,
    required this.subtitle,
  });

  final List<HomeSocialLink> items;
  final String followLabel;
  final String title;
  final String headline;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            // Hero image with two concave-scooped corners.
            ClipPath(
              clipper: const _ScoopClipper(scoop: 42, round: 18),
              child: const SizedBox(
                height: 150,
                width: double.infinity,
                child: NetworkImageFill(url: _heroImageUrl),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items
                  .map(
                    (item) => Expanded(
                      child: _SocialColumn(item: item, followLabel: followLabel),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialColumn extends StatelessWidget {
  const _SocialColumn({required this.item, required this.followLabel});

  final HomeSocialLink item;
  final String followLabel;

  @override
  Widget build(BuildContext context) {
    final handle = item.handle
        .replaceAll('@', '')
        .replaceAll('_', '')
        .toLowerCase();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          FaIcon(_brandIcon(item.id), color: Colors.white, size: 30),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.verified, color: AppColors.fuchsia, size: 12),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.followers,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.secondaryText, fontSize: 9),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => launchUrl(
                Uri.parse(item.url),
                mode: LaunchMode.externalApplication,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.fuchsia,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                minimumSize: const Size(0, 34),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Text(
                followLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _brandIcon(String id) {
    switch (id) {
      case 'instagram':
        return FontAwesomeIcons.instagram;
      case 'x':
        return FontAwesomeIcons.xTwitter;
      case 'tiktok':
        return FontAwesomeIcons.tiktok;
      case 'snapchat':
        return FontAwesomeIcons.snapchat;
      default:
        return FontAwesomeIcons.link;
    }
  }
}

/// Rounded rectangle with two diagonally-opposite corners scooped inward
/// (concave) at the top-start and bottom-end, and the other two gently
/// rounded — the brand image frame.
class _ScoopClipper extends CustomClipper<Path> {
  const _ScoopClipper({required this.scoop, required this.round});

  final double scoop;
  final double round;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final s = scoop;
    final r = round;

    return Path()
      ..moveTo(s, 0)
      ..lineTo(w - r, 0)
      // top-end corner — convex round
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r), clockwise: true)
      ..lineTo(w, h - s)
      // bottom-end corner — concave scoop
      ..arcTo(
        Rect.fromCircle(center: Offset(w, h), radius: s),
        -math.pi / 2,
        -math.pi / 2,
        false,
      )
      ..lineTo(r, h)
      // bottom-start corner — convex round
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r), clockwise: true)
      ..lineTo(0, s)
      // top-start corner — concave scoop
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: s),
        math.pi / 2,
        -math.pi / 2,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(_ScoopClipper oldClipper) =>
      oldClipper.scoop != scoop || oldClipper.round != round;
}
