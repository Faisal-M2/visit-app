import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/business/view/add_business_screen.dart';
import 'package:visit_app/features/content_list/view/content_list_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/camping/model/camping_trip.dart';
import 'package:visit_app/features/camping/view/camping_detail_view.dart';
import 'package:visit_app/features/camping/widgets/camping_section.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/events/view/events_list_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/home/widgets/home_ai_banner.dart';
import 'package:visit_app/features/home/widgets/home_content_sections.dart';
import 'package:visit_app/features/home/widgets/home_desktop_layout.dart';
import 'package:visit_app/features/home/widgets/home_skeleton.dart';
import 'package:visit_app/features/ai_trip/view/ai_trip_view.dart';
import 'package:visit_app/features/visit_card/view/visit_card_view.dart';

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
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddBusinessScreen()));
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
      return const HomeSkeleton();
    }
    final selectedQuickAccess = viewModel.selectedQuickAccessItem;
    final isDesktop = MediaQuery.sizeOf(context).width >= _desktopBreakpoint;

    // Prefer the live CMS promotion (mobile_promotions) when one is active;
    // fall back to the static home copy so the surface never disappears.
    final livePromo = viewModel.primaryPromotion;
    final useLivePromo = livePromo != null && livePromo.title.isNotEmpty;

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
            HomeDesktopHeroSection(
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
            HomeAiTripBanner(onTap: () => AiTripView.push(context)),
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
              title: useLivePromo ? livePromo.title : content.promoBanner.title,
              summary: useLivePromo
                  ? livePromo.summary
                  : content.promoBanner.summary,
              ctaLabel: useLivePromo
                  ? livePromo.ctaLabel
                  : content.promoBanner.buttonLabel,
              onPressed: () => _openVisitCard(context),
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
            CampingSection(
              onTripTap: (trip) => _openCampingDetail(context, trip),
            ),
          ),
          _desktopConstrained(
            isDesktop,
            OfferCardListSection(
              title: content.labels.exploreOffersTitle,
              actionLabel: content.labels.viewAllLabel,
              items: viewModel.offers,
              isDesktop: isDesktop,
              onViewAll: () => _openOffersPage(
                context,
                content.labels.exploreOffersTitle,
                viewModel.offers,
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
      child: HomeSectionReveal(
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
    try {
      final viewModel = context.read<HomeViewModel>();
      final detailDestination = viewModel.detailDestinationFor(event);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DestinationDetailView(
            destination: detailDestination,
            copy: viewModel.copy,
            event: event,
          ),
        ),
      );
    } catch (e, st) {
      debugPrint('Event detail navigation error: $e\n$st');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _openCampingDetail(BuildContext context, CampingTrip trip) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CampingDetailView(trip: trip)));
  }

  void _openVisitCard(BuildContext context) {
    Navigator.of(context).push(VisitCardView.route());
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
                  priceLabel: destination.price.isNotEmpty
                      ? destination.price
                      : null,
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
    final viewModel = context.read<HomeViewModel>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EventsListView(
          title: title,
          items: items,
          favoriteIds: viewModel.favoriteHomeCardIds,
          onItemTap: (item) => _openEventDetails(context, item),
          onFavoriteTap: viewModel.toggleHomeCardFavorite,
        ),
      ),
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
              oldPriceLabel: e.oldPriceLabel,
              priceBadge: true,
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
const double _kHomeGap = 20;

SliverToBoxAdapter _homeSection(Widget child, {double bottom = _kHomeGap}) {
  return SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: child,
    ),
  );
}
