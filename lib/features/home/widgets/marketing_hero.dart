import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';

/// Warm off-white used across the marketing hero (sticker / card surfaces).
const Color _cream = Color(0xFFF4ECD8);

/// Bold editorial marketing hero for the desktop home screen.
///
/// Brand-coloured (fuchsia gradient + gold/blue accents) statement section
/// that welcomes the user to "روح الشرقية" with a sticker badge, big bilingual
/// headline, tagline, CTA, and a rotated featured-destination card.
class MarketingHero extends StatelessWidget {
  const MarketingHero({
    super.key,
    required this.content,
    required this.onItemTap,
  });

  final HomeContent content;
  final ValueChanged<HomeFeatureCard> onItemTap;

  @override
  Widget build(BuildContext context) {
    final isRtl = context.watch<HomeViewModel>().locale == 'ar';
    final size = MediaQuery.sizeOf(context);
    final heroHeight = size.height.clamp(560.0, 880.0);
    final headingSize = (size.width * 0.046).clamp(40.0, 76.0);
    final compact = size.width < 1100;

    final badge = isRtl ? 'روح الشرقية' : 'VISIT SHARQIA';
    final headline = isRtl
        ? 'يا هلا فيك في\nروح الشرقية 💙'
        : 'Welcome to the\nspirit of Sharqia 💙';
    final tagline = isRtl
        ? 'أنت جزء من هالروح.\nمستعد نكتشف الشرقية سوا؟'
        : "You're part of this spirit.\nReady to explore Sharqia together?";
    final cta = isRtl ? 'نبدأ الاكتشاف' : 'Start exploring';
    final cardBadge = isRtl ? 'وجهة مميزة' : 'Featured';

    final heroCard = content.featured.isNotEmpty
        ? content.featured.first
        : null;

    final textColumn = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StickerBadge(label: badge),
        const SizedBox(height: 26),
        Text(
          headline,
          style: TextStyle(
            color: _cream,
            fontSize: headingSize,
            fontWeight: FontWeight.w900,
            height: 1.02,
            letterSpacing: isRtl ? 0 : -1.5,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          tagline,
          style: TextStyle(
            color: _cream.withValues(alpha: 0.88),
            fontSize: 18,
            height: 1.55,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 30),
        _CtaButton(
          label: cta,
          onTap: heroCard != null ? () => onItemTap(heroCard) : null,
        ),
      ],
    );

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Solid app background — same as the sections below the hero.
          const ColoredBox(color: AppColors.background),
          // Soft decorative colour blobs
          Positioned(
            top: -90,
            right: -70,
            child: _Blob(size: 380, color: AppColors.blue.withValues(alpha: 0.22)),
          ),
          Positioned(
            bottom: -130,
            left: -90,
            child: _Blob(size: 440, color: AppColors.gold.withValues(alpha: 0.16)),
          ),
          // Bottom fade — dissolves the blobs into the solid background so the
          // hero merges seamlessly into the section below (no hard edge).
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 220,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00121212), AppColors.background],
                  ),
                ),
              ),
            ),
          ),
          // Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(48, 40, 48, 40),
                child: compact || heroCard == null
                    ? textColumn
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 6, child: textColumn),
                          const SizedBox(width: 48),
                          Expanded(
                            flex: 5,
                            child: _HeroCard(
                              item: heroCard,
                              badge: cardBadge,
                              onTap: () => onItemTap(heroCard),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tilted cream "sticker" pill with a gold star — brand label.
class _StickerBadge extends StatelessWidget {
  const _StickerBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.04,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.fuchsia,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cream pill CTA with a circular fuchsia arrow.
class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.fuchsiaDark,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: AppColors.fuchsia,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tilted featured-destination "notecard" with image, badge, title and arrow.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.item,
    required this.badge,
    required this.onTap,
  });

  final HomeFeatureCard item;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform.rotate(
        angle: 0.02,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cream,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: NetworkImageFill(url: item.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 14, 4, 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.fuchsia,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.fuchsiaDark.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Spacer(),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.fuchsia,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.arrow_outward_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft radial colour blob used for depth behind the hero content.
class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
