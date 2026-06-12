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
import 'package:visit_app/features/business/view/add_business_screen.dart';
import 'package:visit_app/features/content_list/view/content_list_view.dart';
import 'package:visit_app/features/deals/view/deals_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/home/widgets/home_content_sections.dart';
import 'package:visit_app/features/home/widgets/marketing_hero.dart';
import 'package:visit_app/features/ai_trip/view/ai_trip_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static const double _desktopBreakpoint = 900;
  static const double _desktopMaxWidth = 1280;

  Future<void> _handleAddBusiness(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    if (!auth.isAuthenticated) {
      final signedIn = await AuthScreen.push(context, isRequired: false);
      if (signedIn != true) return;
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddBusinessScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final favoritesViewModel = context.watch<FavoritesViewModel>();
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
    final isDesktop = MediaQuery.sizeOf(context).width >= _desktopBreakpoint;

    final scroll = RefreshIndicator(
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
            bottom: _kHomeGap,
          ),
          // Quick access
          _homeSection(
            QuickAccessSection(
              items: content.quickAccessItems,
              selectedId: viewModel.selectedQuickAccessId,
              onItemTap: viewModel.selectQuickAccess,
            ),
            bottom: _kHomeGap,
          ),
          _homeSection(
            RelatedQuickAccessSection(
              item: selectedQuickAccess,
              favoriteIds: favoritesViewModel.favoriteEventIds,
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: favoritesViewModel.toggleEvent,
            ),
          ),
          // Plan with AI — the headline trip-planning entry on Home.
          _desktopConstrained(
            isDesktop,
            _AiTripBanner(onTap: () => AiTripView.push(context)),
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
              onItemTap: (item) =>
                  _openContentList(context, title: item.title, items: []),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            HomeCategoryButtonGrid(
              title: content.labels.categoriesTitle,
              items: content.categoryItems,
              isDesktop: isDesktop,
              onItemTap: (item) =>
                  _openCategoryDestinations(context, item.id, item.label),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            EventCardListSection(
              title: content.labels.whatsNewTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.whatsNew,
              favoriteIds: favoritesViewModel.favoriteEventIds,
              isDesktop: isDesktop,
              onViewAll: () => _openEventsPage(
                context,
                content.labels.whatsNewTitle,
                content.whatsNew,
              ),
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: favoritesViewModel.toggleEvent,
            ),
          ),
          _desktopConstrained(
            isDesktop,
            EventCardListSection(
              title: content.labels.eventsForYouTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.eventsForYou,
              favoriteIds: favoritesViewModel.favoriteEventIds,
              isDesktop: isDesktop,
              onViewAll: () => _openEventsPage(
                context,
                content.labels.eventsForYouTitle,
                content.eventsForYou,
              ),
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: favoritesViewModel.toggleEvent,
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
              onItemTap: (item) =>
                  _openContentList(context, title: item.title, items: []),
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
                    .map(
                      (p) => ContentListItem(
                        id: p.title,
                        title: p.title,
                        imageUrl: p.imageUrl,
                        priceLabel: p.priceLabel,
                      ),
                    )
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
                  onAddBusiness: () => _handleAddBusiness(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // Sections sit on the solid app background (same as phone); the plasma
    // wallpaper lives only in the hero.
    return scroll;
  }

  SliverToBoxAdapter _desktopConstrained(bool isDesktop, Widget child) {
    if (!isDesktop) return _homeSection(child);
    return SliverToBoxAdapter(
      child: _SectionReveal(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _desktopMaxWidth),
            child: Padding(
              padding: const EdgeInsets.only(bottom: _kHomeGap),
              child: child,
            ),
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
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const DealsView()));
  }

  /// Opens a tappable list of destinations for a category. Tapping a card
  /// opens its bookable detail screen.
  ///
  /// Each event row carries a `category` slug (from the `events` table), so we
  /// filter by an exact match against the tapped category's slug. Categories with
  /// no matching events show an empty state ("No items yet") rather than the full
  /// list — so different categories genuinely show different results.
  void _openCategoryDestinations(
    BuildContext context,
    String categorySlug,
    String title,
  ) {
    final viewModel = context.read<HomeViewModel>();
    final destinations = viewModel.destinations;
    if (destinations.isEmpty) {
      _showPreparedAction(
        context,
        viewModel.homeContent?.labels.preparedActionMessage ?? '',
      );
      return;
    }

    final filtered = destinations
        .where((destination) => destination.category == categorySlug)
        .toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContentListView(
          title: title,
          items: filtered
              .map(
                (destination) => ContentListItem(
                  id: destination.id,
                  title: destination.title,
                  subtitle: destination.summary,
                  imageUrl: destination.imageUrl,
                  priceLabel:
                      destination.price.isNotEmpty ? destination.price : null,
                ),
              )
              .toList(),
          onItemTap: (item) {
            final destination = destinations.firstWhere(
              (candidate) => candidate.id == item.id,
            );
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DestinationDetailView(
                  destination: destination,
                  copy: viewModel.copy,
                ),
              ),
            );
          },
        ),
      ),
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
        builder: (_) =>
            ContentListView(title: title, subtitle: subtitle, items: items),
      ),
    );
  }

  void _openEventsPage(
    BuildContext context,
    String title,
    List<HomeEventCard> items,
  ) {
    _openContentList(
      context,
      title: title,
      items: items
          .map(
            (e) => ContentListItem(
              id: e.id,
              title: e.title,
              subtitle: e.description,
              badge: e.tags.isNotEmpty ? e.tags.first : null,
              imageUrl: e.imageUrl,
              priceLabel: e.priceLabel.isNotEmpty ? e.priceLabel : null,
            ),
          )
          .toList(),
    );
  }

  void _openOffersPage(
    BuildContext context,
    String title,
    List<HomeOfferCard> items,
  ) {
    _openContentList(
      context,
      title: title,
      items: items
          .map(
            (e) => ContentListItem(
              id: e.id,
              title: e.title,
              subtitle: e.description,
              badge: e.category,
              imageUrl: e.imageUrl,
              priceLabel: e.priceLabel,
            ),
          )
          .toList(),
    );
  }

  void _openAttractionsPage(
    BuildContext context,
    String title,
    List<HomeAttractionCard> items,
  ) {
    _openContentList(
      context,
      title: title,
      items: items
          .map(
            (e) => ContentListItem(
              id: e.id,
              title: e.title,
              subtitle: e.description,
              badge: e.category,
              imageUrl: e.imageUrl,
            ),
          )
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

/// Shared Home spacing — keeps every section's side margin and the gap between
/// sections identical.
const double _kHomeMargin = 20;
const double _kHomeGap = 20;

SliverToBoxAdapter _homeSection(Widget child, {double bottom = _kHomeGap}) {
  return SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: child,
    ),
  );
}

/// Full-width gradient call-to-action that opens the guided Trip Builder.
/// Full-width gradient call-to-action that opens the AI Trip Agent. Uses the
/// fuchsia "perfect trip" styling now that it's the only planning banner.
class _AiTripBanner extends StatelessWidget {
  const _AiTripBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _kHomeMargin),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.t('aiTrip.homeTitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.t('aiTrip.homeSubtitle'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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

/// Wraps a section so it fades + slides up when it scrolls into view.
/// Slivers build lazily as they enter the viewport cache, so animating on
/// first build gives a scroll-reveal effect between sections.
class _SectionReveal extends StatefulWidget {
  const _SectionReveal({required this.child});

  final Widget child;

  @override
  State<_SectionReveal> createState() => _SectionRevealState();
}

class _SectionRevealState extends State<_SectionReveal>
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


class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading(
      child: CustomScrollView(
        slivers: [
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
