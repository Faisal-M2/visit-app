import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/data/models/home_content.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/home/widgets/home_content_sections.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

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

    return RefreshIndicator(
      color: AppColors.fuchsia,
      backgroundColor: AppColors.surface,
      onRefresh: viewModel.refreshData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          _homeSection(_HomeHeader(content: content), bottom: 18),
          _homeSection(
            FeaturedCarouselSection(
              items: content.featured,
              onItemTap: (item) => _openFeaturedDetails(context, item),
            ),
            bottom: 20,
          ),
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
            _homeSection(
              SharqiaSignInCard(
                cta: content.signInCta,
                greeting: _homeGreeting(context),
                onPressed: () => AuthScreen.push(context),
              ),
            ),
          _homeSection(
            SharqiaPromoBanner(
              banner: content.promoBanner,
              onPressed: () => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(
            DiscoverNavigationSection(
              title: content.labels.discoverMoreTitle,
              items: content.discoverCards,
              onItemTap: (_) => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(
            HomeCategoryButtonGrid(
              title: content.labels.categoriesTitle,
              items: content.categoryItems,
              onItemTap: (_) => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(
            EventCardListSection(
              title: content.labels.whatsNewTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.whatsNew,
              favoriteIds: viewModel.favoriteHomeCardIds,
              onViewAll: () => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: viewModel.toggleHomeCardFavorite,
            ),
          ),
          _homeSection(
            EventCardListSection(
              title: content.labels.eventsForYouTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.eventsForYou,
              favoriteIds: viewModel.favoriteHomeCardIds,
              onViewAll: () => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
              onItemTap: (item) => _openEventDetails(context, item),
              onFavoriteTap: viewModel.toggleHomeCardFavorite,
            ),
          ),
          _homeSection(
            OfferCardListSection(
              title: content.labels.exploreOffersTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.offers,
              onViewAll: () => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(
            AttractionCardListSection(
              title: content.labels.exploreAttractionsTitle,
              actionLabel: content.labels.viewAllLabel,
              items: content.attractions,
              onViewAll: () => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(
            ExperienceGridSection(
              title: content.labels.findExperienceTitle,
              items: content.experiences,
              onItemTap: (_) => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(
            VisitStoreSection(
              title: content.labels.visitStoreTitle,
              subtitle: content.storeSubtitle,
              actionLabel: content.labels.viewAllLabel,
              products: content.products,
              paymentLink: content.storePaymentLink,
              onViewAll: () => _showPreparedAction(
                context,
                content.labels.preparedActionMessage,
              ),
            ),
          ),
          _homeSection(UtilityLinksSection(items: content.utilityLinks)),
          _homeSection(
            WhatsOnSection(
              title: content.labels.whatsOnTitle,
              items: content.whatsOn,
            ),
          ),
          _homeSection(
            SocialFollowSection(
              items: content.social,
              followLabel: content.labels.followLabel,
              title: content.labels.socialTitle,
              headline: content.labels.socialHeadline,
              subtitle: content.labels.socialSubtitle,
            ),
          ),
          SliverToBoxAdapter(
            child: HomeFooterSection(
              footer: content.footer,
              selectedRating: viewModel.selectedRating,
              onRatingSelected: viewModel.selectRating,
            ),
          ),
        ],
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

  void _showPreparedAction(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
