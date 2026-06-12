import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/essentials/widgets/essentials_launcher.dart';

// ─────────────────────────────────────────────────────────────
// EssentialsDetailPage — full-screen page listing external links
// ─────────────────────────────────────────────────────────────

/// Full-screen detail page with an intro paragraph and a bordered card of
/// external [EssentialsLink] tiles. Pushed by [EssentialsView] for useful
/// apps, travel guides, phone/SIM, and weather pages.
class EssentialsDetailPage extends StatelessWidget {
  const EssentialsDetailPage({
    super.key,
    required this.title,
    required this.intro,
    required this.links,
  });

  final String title;
  final String intro;
  final List<EssentialsLink> links;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: EssentialsDetailAppBar(title: title),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          Text(
            intro,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var index = 0; index < links.length; index++) ...[
                  _EssentialsLinkTile(link: links[index]),
                  if (index != links.length - 1)
                    const Divider(
                      color: AppColors.border,
                      height: 1,
                      indent: 56,
                      endIndent: 16,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// EssentialsDetailAppBar — simple back-button app bar for detail pages
// ─────────────────────────────────────────────────────────────

/// App bar with a back button and bold title, shared by
/// [EssentialsDetailPage] and the tickets-and-booking page in
/// [EssentialsView].
class EssentialsDetailAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const EssentialsDetailAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// EssentialsLink — data class for an external link entry
// ─────────────────────────────────────────────────────────────

/// Plain data class describing an external link (icon, title, subtitle, URL)
/// shown on an [EssentialsDetailPage]. Constructed by [EssentialsView].
class EssentialsLink {
  const EssentialsLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;
}

// ─────────────────────────────────────────────────────────────
// _EssentialsLinkTile — tappable row that opens an EssentialsLink
// ─────────────────────────────────────────────────────────────

class _EssentialsLinkTile extends StatelessWidget {
  const _EssentialsLinkTile({required this.link});

  final EssentialsLink link;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => launchEssentialsUri(context, link.url),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(link.icon, color: AppColors.fuchsia, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.title,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      link.subtitle,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.open_in_new_rounded,
                color: AppColors.mutedText,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
