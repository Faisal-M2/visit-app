import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/home_content_sections.dart';
import 'package:visit_app/features/home/widgets/marketing_hero.dart';

// ─────────────────────────────────────────────────────────────
// HomeDesktopHeroSection — hero that adapts between desktop marketing
// layout and the mobile featured carousel
// ─────────────────────────────────────────────────────────────

/// Desktop hero: full viewport height (minus header), matching visit-website style.
/// Mobile: keeps original header + carousel layout.
///
/// Used by `HomeView` as the first sliver of the Home scroll.
class HomeDesktopHeroSection extends StatelessWidget {
  const HomeDesktopHeroSection({
    super.key,
    required this.content,
    required this.isDesktop,
    required this.onItemTap,
  });

  final HomeContent content;
  final bool isDesktop;
  final ValueChanged<HomeFeatureCard> onItemTap;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) {
      return FeaturedCarouselSection(
        items: content.featured,
        onItemTap: onItemTap,
      );
    }

    return Column(
      children: [
        MarketingHero(content: content, onItemTap: onItemTap),
        // Featured destinations grid below hero (3 columns)
        if (content.featured.length > 1)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FEATURED DESTINATIONS',
                        style: TextStyle(
                          color: AppColors.fuchsia,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Explore what awaits',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 32),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: content.featured.length > 6
                            ? 6
                            : content.featured.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.85,
                            ),
                        itemBuilder: (context, index) {
                          final item = content.featured[index];
                          return _DesktopFeaturedCard(
                            item: item,
                            onTap: () => onItemTap(item),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _DesktopFeaturedCard — hover-animated featured destination card
// in the desktop grid
// ─────────────────────────────────────────────────────────────

class _DesktopFeaturedCard extends StatefulWidget {
  const _DesktopFeaturedCard({required this.item, required this.onTap});

  final HomeFeatureCard item;
  final VoidCallback onTap;

  @override
  State<_DesktopFeaturedCard> createState() => _DesktopFeaturedCardState();
}

class _DesktopFeaturedCardState extends State<_DesktopFeaturedCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image (4:3 ratio)
              Expanded(
                flex: 3,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hovered ? 1.05 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: NetworkImageFill(url: widget.item.imageUrl),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0x88000000)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 14,
                        bottom: 14,
                        right: 14,
                        child: Text(
                          widget.item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Details
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    widget.item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HomeSectionReveal — fade + slide-up scroll-reveal wrapper for
// desktop Home sections
// ─────────────────────────────────────────────────────────────

/// Wraps a section so it fades + slides up when it scrolls into view.
/// Slivers build lazily as they enter the viewport cache, so animating on
/// first build gives a scroll-reveal effect between sections.
///
/// Used by `HomeView` around each desktop-constrained section.
class HomeSectionReveal extends StatefulWidget {
  const HomeSectionReveal({super.key, required this.child});

  final Widget child;

  @override
  State<HomeSectionReveal> createState() => _HomeSectionRevealState();
}

class _HomeSectionRevealState extends State<HomeSectionReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.05),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
