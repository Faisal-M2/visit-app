import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/home/widgets/hero_blob.dart';
import 'package:visit_app/features/home/widgets/hero_sticker_badge.dart';
import 'package:visit_app/features/home/widgets/marketing_hero_card.dart';

/// Warm off-white used across the marketing hero (sticker / card surfaces).
const Color _cream = Color(0xFFF4ECD8);

// ---------------------------------------------------------------------------
// MarketingHero
// ---------------------------------------------------------------------------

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
        HeroStickerBadge(label: badge),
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
            child: HeroBlob(
              size: 380,
              color: AppColors.blue.withValues(alpha: 0.22),
            ),
          ),
          Positioned(
            bottom: -130,
            left: -90,
            child: HeroBlob(
              size: 440,
              color: AppColors.gold.withValues(alpha: 0.16),
            ),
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
                            child: MarketingHeroCard(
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

// ---------------------------------------------------------------------------
// _CtaButton
// ---------------------------------------------------------------------------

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
