import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/data/models/home_content.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/content_list/view/content_list_view.dart';
import 'package:visit_app/features/deals/view/deals_view.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/home/widgets/home_content_sections.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static const double _desktopBreakpoint = 900;
  static const double _desktopMaxWidth = 1280;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final isAuthenticated = context.watch<AuthViewModel>().isAuthenticated;
    final content = viewModel.homeContent;

    if (viewModel.hasError && content == null) {
      return CustomErrorWidget(
        message: viewModel.errorMessage?.isNotEmpty == true
            ? viewModel.errorMessage!
            : context.t('errors.generic'),
        onRetry: viewModel.loadContent,
      );
    }

    if (content == null) {
      return const _HomeSkeleton();
    }
    final selectedQuickAccess = viewModel.selectedQuickAccessItem;
    final isDesktop =
        MediaQuery.sizeOf(context).width >= _desktopBreakpoint;

    return RefreshIndicator(
      color: AppColors.fuchsia,
      backgroundColor: AppColors.surface,
      onRefresh: viewModel.refreshData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // Hero section — full width on desktop
          _homeSection(
            _DesktopHeroSection(
              content: content,
              isDesktop: isDesktop,
              onItemTap: (item) => _openFeaturedDetails(context, item),
            ),
            bottom: isDesktop ? 40 : 18,
          ),
          // Quick access
          _homeSection(
            QuickAccessSection(
              items: content.quickAccessItems,
              selectedId: viewModel.selectedQuickAccessId,
              onItemTap: viewModel.selectQuickAccess,
            ),
            bottom: 8,
          ),
          _homeSection(
            RelatedQuickAccessSection(
              item: selectedQuickAccess,
              favoriteIds: viewModel.favoriteHomeCardIds,
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: viewModel.toggleHomeCardFavorite,
            ),
          ),
          if (!isAuthenticated)
            _desktopConstrained(
              isDesktop,
              SharqiaSignInCard(
                cta: content.signInCta,
                greeting: _homeGreeting(context),
                onPressed: () => AuthScreen.push(context),
              ),
            ),
          _desktopConstrained(
            isDesktop,
            SharqiaPromoBanner(
              banner: content.promoBanner,
              onPressed: () => _openDeals(context),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            DiscoverNavigationSection(
              title: content.labels.discoverMoreTitle,
              items: content.discoverCards,
              isDesktop: isDesktop,
              onItemTap: (item) => _openContentList(
                context,
                title: item.title,
                items: [],
              ),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            HomeCategoryButtonGrid(
              title: content.labels.categoriesTitle,
              items: content.categoryItems,
              isDesktop: isDesktop,
              onItemTap: (item) => _openContentList(
                context,
                title: item.label,
                items: [],
              ),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            EventCardListSection(
              title: content.labels.whatsNewTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.whatsNew,
              favoriteIds: viewModel.favoriteHomeCardIds,
              isDesktop: isDesktop,
              onViewAll: () => _openEventsPage(
                context,
                content.labels.whatsNewTitle,
                content.whatsNew,
              ),
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: viewModel.toggleHomeCardFavorite,
            ),
          ),
          _desktopConstrained(
            isDesktop,
            EventCardListSection(
              title: content.labels.eventsForYouTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.eventsForYou,
              favoriteIds: viewModel.favoriteHomeCardIds,
              isDesktop: isDesktop,
              onViewAll: () => _openEventsPage(
                context,
                content.labels.eventsForYouTitle,
                content.eventsForYou,
              ),
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: viewModel.toggleHomeCardFavorite,
            ),
          ),
          _desktopConstrained(
            isDesktop,
            OfferCardListSection(
              title: content.labels.exploreOffersTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.offers,
              isDesktop: isDesktop,
              onViewAll: () => _openOffersPage(
                context,
                content.labels.exploreOffersTitle,
                content.offers,
              ),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            AttractionCardListSection(
              title: content.labels.exploreAttractionsTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.attractions,
              isDesktop: isDesktop,
              onViewAll: () => _openAttractionsPage(
                context,
                content.labels.exploreAttractionsTitle,
                content.attractions,
              ),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            ExperienceGridSection(
              title: content.labels.findExperienceTitle,
              items: content.experiences,
              isDesktop: isDesktop,
              onItemTap: (item) => _openContentList(
                context,
                title: item.title,
                items: [],
              ),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            VisitStoreSection(
              title: content.labels.visitStoreTitle,
              subtitle: content.storeSubtitle,
              actionLabel: content.labels.viewAllLabel,
              products: content.products,
              paymentLink: content.storePaymentLink,
              onViewAll: () => _openContentList(
                context,
                title: content.labels.visitStoreTitle,
                items: content.products
                    .map((p) => ContentListItem(
                          id: p.title,
                          title: p.title,
                          imageUrl: p.imageUrl,
                          priceLabel: p.priceLabel,
                        ))
                    .toList(),
              ),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            UtilityLinksSection(items: content.utilityLinks),
          ),
          _desktopConstrained(
            isDesktop,
            WhatsOnSection(
              title: content.labels.whatsOnTitle,
              items: content.whatsOn,
              isDesktop: isDesktop,
            ),
          ),
          _desktopConstrained(
            isDesktop,
            SocialFollowSection(
              items: content.social,
              followLabel: content.labels.followLabel,
              title: content.labels.socialTitle,
              headline: content.labels.socialHeadline,
              subtitle: content.labels.socialSubtitle,
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? _desktopMaxWidth : double.infinity,
                ),
                child: HomeFooterSection(
                  footer: content.footer,
                  selectedRating: viewModel.selectedRating,
                  onRatingSelected: viewModel.selectRating,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  SliverToBoxAdapter _desktopConstrained(bool isDesktop, Widget child) {
    if (!isDesktop) return _homeSection(child);
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _desktopMaxWidth),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: child,
          ),
        ),
      ),
    );
  }

  void _openFeaturedDetails(BuildContext context, HomeFeatureCard item) {
    _openEventDetail(context, HomeEventDetail.fromFeature(item));
  }

  void _openEventDetails(BuildContext context, HomeEventCard item) {
    _openEventDetail(context, HomeEventDetail.fromEvent(item));
  }

  void _openEventDetail(BuildContext context, HomeEventDetail event) {
    final viewModel = context.read<HomeViewModel>();
    final detailDestination = viewModel.detailDestinationFor(event);
    if (detailDestination == null) {
      _showPreparedAction(
        context,
        viewModel.homeContent?.labels.preparedActionMessage ?? '',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailView(
          destination: detailDestination,
          copy: viewModel.copy,
        ),
      ),
    );
  }

  void _openDeals(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DealsView()),
    );
  }

  void _showPreparedAction(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openContentList(
    BuildContext context, {
    required String title,
    String? subtitle,
    required List<ContentListItem> items,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContentListView(
          title: title,
          subtitle: subtitle,
          items: items,
        ),
      ),
    );
  }

  void _openEventsPage(BuildContext context, String title, List<HomeEventCard> items) {
    _openContentList(
      context,
      title: title,
      items: items
          .map((e) => ContentListItem(
                id: e.id,
                title: e.title,
                subtitle: e.description,
                badge: e.tags.isNotEmpty ? e.tags.first : null,
                imageUrl: e.imageUrl,
                priceLabel: e.priceLabel.isNotEmpty ? e.priceLabel : null,
              ))
          .toList(),
    );
  }

  void _openOffersPage(BuildContext context, String title, List<HomeOfferCard> items) {
    _openContentList(
      context,
      title: title,
      items: items
          .map((e) => ContentListItem(
                id: e.id,
                title: e.title,
                subtitle: e.description,
                badge: e.category,
                imageUrl: e.imageUrl,
                priceLabel: e.priceLabel,
              ))
          .toList(),
    );
  }

  void _openAttractionsPage(
      BuildContext context, String title, List<HomeAttractionCard> items) {
    _openContentList(
      context,
      title: title,
      items: items
          .map((e) => ContentListItem(
                id: e.id,
                title: e.title,
                subtitle: e.description,
                badge: e.category,
                imageUrl: e.imageUrl,
              ))
          .toList(),
    );
  }


  String _homeGreeting(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (!auth.isAuthenticated) return context.t('home.helloGuest');

    final name = auth.currentUserDisplayName.trim();
    return name.isEmpty
        ? context.t('home.hello')
        : context.t('home.helloName', namedArgs: {'name': name});
  }
}

SliverToBoxAdapter _homeSection(Widget child, {double bottom = 24}) {
  return SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: child,
    ),
  );
}

/// Desktop hero: full viewport height (minus header), matching visit-website style.
/// Mobile: keeps original header + carousel layout.
class _DesktopHeroSection extends StatelessWidget {
  const _DesktopHeroSection({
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HomeHeader(content: content),
          FeaturedCarouselSection(
            items: content.featured,
            onItemTap: onItemTap,
          ),
        ],
      );
    }

    final firstFeatured =
        content.featured.isNotEmpty ? content.featured.first : null;
    final selectedCity =
        context.t(context.watch<MainTabsViewModel>().selectedRegion.translationKey);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Column(
      children: [
        // Full-width hero — viewport height minus nav (72px)
        SizedBox(
          height: (screenHeight - 72).clamp(400, 800),
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image with slight zoom
              if (firstFeatured != null)
                GestureDetector(
                  onTap: () => onItemTap(firstFeatured),
                  child: Transform.scale(
                    scale: 1.02,
                    child: NetworkImageFill(url: firstFeatured.imageUrl),
                  ),
                ),
              // Multi-stop gradient overlay
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.3, 0.7, 1.0],
                    colors: [
                      Color(0x44000000),
                      Color(0x22000000),
                      Color(0x88000000),
                      Color(0xDD000000),
                    ],
                  ),
                ),
              ),
              // Content — aligned based on locale
              Positioned(
                left: 0,
                right: 0,
                bottom: 80,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Builder(builder: (context) {
                        final locale = context.watch<HomeViewModel>().locale;
                        final isRtl = locale == 'ar';
                        final alignment = isRtl
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start;
                        final textAlign =
                            isRtl ? TextAlign.right : TextAlign.left;

                        return Column(
                          crossAxisAlignment: alignment,
                          children: [
                            // Eyebrow
                            Text(
                              selectedCity.toUpperCase(),
                              textAlign: textAlign,
                              style: TextStyle(
                                color: AppColors.fuchsia,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: isRtl ? 0 : 2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Heading
                            Text(
                              firstFeatured?.title ?? content.title,
                              textAlign: textAlign,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 56,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Subtitle
                            SizedBox(
                              width: 600,
                              child: Text(
                                firstFeatured?.subtitle ?? content.summary,
                                textAlign: textAlign,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 18,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Search bar style CTA
                            Container(
                              width: 480,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Row(
                                textDirection:
                                    isRtl ? TextDirection.rtl : TextDirection.ltr,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: isRtl ? 0 : 20,
                                      right: isRtl ? 20 : 0,
                                    ),
                                    child: const Icon(
                                      Icons.search_rounded,
                                      color: AppColors.secondaryText,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      isRtl
                                          ? 'ابحث عن الوجهات، الفعاليات، الأنشطة...'
                                          : 'Search destinations, events, activities...',
                                      style: const TextStyle(
                                        color: AppColors.mutedText,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: FilledButton(
                                      onPressed: firstFeatured != null
                                          ? () => onItemTap(firstFeatured)
                                          : null,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.fuchsia,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(22),
                                        ),
                                      ),
                                      child: Text(
                                        isRtl ? 'استكشف' : 'Explore',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Featured destinations grid below hero (3 columns)
        if (content.featured.length > 1)
          Container(
            width: double.infinity,
            color: AppColors.background,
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
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.content});

  final HomeContent content;
  static const String _wordmarkArabicAsset = 'assets/logos/text-logo-ar.png';
  static const String _wordmarkEnglishAsset = 'assets/logos/text-logo-en.png';

  @override
  Widget build(BuildContext context) {
    final selectedCity = context.watch<MainTabsViewModel>().selectedRegion;
    final wordmarkAsset = context.localeCode == 'ar'
        ? _wordmarkArabicAsset
        : _wordmarkEnglishAsset;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: content.title,
            child: SizedBox(
              width: 250,
              height: 78,
              child: Image.asset(
                wordmarkAsset,
                fit: BoxFit.contain,
                alignment: AlignmentDirectional.centerStart,
                errorBuilder: (_, _, _) => Text(
                  content.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineLarge?.copyWith(fontSize: 34),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.t(selectedCity.translationKey),
            style: const TextStyle(
              color: AppColors.fuchsia,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(width: 220, height: 38, radius: 12),
                  SizedBox(height: 10),
                  Skeleton(width: double.infinity, height: 18, radius: 8),
                  SizedBox(height: 6),
                  Skeleton(width: 260, height: 18, radius: 8),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Skeleton(width: double.infinity, height: 250, radius: 28),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                children: [
                  Skeleton(width: double.infinity, height: 112, radius: 24),
                  SizedBox(height: 24),
                  Skeleton(width: double.infinity, height: 166, radius: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
