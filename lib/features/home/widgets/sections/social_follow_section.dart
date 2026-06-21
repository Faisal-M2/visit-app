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
            // Hero image — full rounded rectangle.
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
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
                      child: _SocialColumn(
                        item: item,
                        followLabel: followLabel,
                      ),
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
    // Strip a leading '@' and lowercase, but keep the underscore so the
    // real handle (visit_sharqia) reads correctly.
    final handle = item.handle.replaceAll('@', '').toLowerCase();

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

    FaIconData _brandIcon(String id) {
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
// (Hero image is a plain rounded rectangle — no custom clipper needed.)
