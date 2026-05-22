import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/data/models/category_item.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/discover_item.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/home/widgets/category_grid_section.dart';
import 'package:visit_app/features/home/widgets/discover_more_section.dart';
import 'package:visit_app/features/home/widgets/hero_discovery.dart';
import 'package:visit_app/features/home/widgets/promo_card.dart';
import 'package:visit_app/features/home/widgets/welcome_container.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/search/view/search_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final selectedCity = context
        .watch<MainTabsViewModel>()
        .selectedRegion
        .displayName;

    if (viewModel.hasError && viewModel.destinations.isEmpty) {
      return CustomErrorWidget(
        message: viewModel.errorMessage ?? 'Something went wrong.',
        onRetry: viewModel.loadContent,
      );
    }

    if (viewModel.isLoading && viewModel.destinations.isEmpty) {
      return const _HomeSkeleton();
    }

    return RefreshIndicator(
      color: AppColors.fuchsia,
      backgroundColor: AppColors.surface,
      onRefresh: viewModel.refreshData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Visit $selectedCity',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.copyWith(fontSize: 34),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    viewModel.text('home.hero.summary'),
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: HeroDiscovery(
              destinations: viewModel.destinations,
              onOpenDetails: (destination) =>
                  _openDetails(context, destination, viewModel.copy),
            ),
          ),
          SliverToBoxAdapter(
            child: _AuthAwareWelcome(homeViewModel: viewModel),
          ),
          if (viewModel.primaryPromotion != null)
            SliverToBoxAdapter(
              child: PromoCard(
                promotion: viewModel.primaryPromotion!,
                onCta: () => _handlePromoCta(
                  context,
                  viewModel.primaryPromotion!.ctaUrl,
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: DiscoverMoreSection(
              title: viewModel.text('section.discoverMore'),
              actionLabel: viewModel.text('action.seeAll'),
              items: viewModel.discoverItems,
              onViewAll: () => _openSearchView(context),
              onItemTap: (item) => _openDiscoverItem(context, item, viewModel),
            ),
          ),
          SliverToBoxAdapter(
            child: CategoryGridSection(
              title: viewModel.text('section.planByCategory'),
              categories: viewModel.categories,
              onCategoryTap: (category) =>
                  _openCategoryFilter(context, category, viewModel),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 112)),
        ],
      ),
    );
  }

  void _openDetails(
    BuildContext context,
    Destination destination,
    Map<String, String> copy,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            DestinationDetailView(destination: destination, copy: copy),
      ),
    );
  }

  Future<void> _handlePromoCta(BuildContext context, String? ctaUrl) async {
    if (ctaUrl == null || ctaUrl.isEmpty) return;
    final uri = Uri.tryParse(ctaUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openSearchView(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SearchView()));
  }

  void _openDiscoverItem(
    BuildContext context,
    DiscoverItem item,
    HomeViewModel viewModel,
  ) {
    final match = viewModel.destinations
        .where(
          (d) =>
              d.slug == item.slug ||
              d.title.toLowerCase() == item.title.toLowerCase(),
        )
        .firstOrNull;

    if (match != null) {
      _openDetails(context, match, viewModel.copy);
    } else {
      _openSearchView(context);
    }
  }

  void _openCategoryFilter(
    BuildContext context,
    CategoryItem category,
    HomeViewModel viewModel,
  ) {
    final filtered = viewModel.destinations
        .where(
          (d) =>
              d.slug.contains(category.slug) ||
              d.title.toLowerCase().contains(category.label.toLowerCase()),
        )
        .toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _CategoryFilterView(
          category: category,
          destinations: filtered.isNotEmpty ? filtered : viewModel.destinations,
          copy: viewModel.copy,
        ),
      ),
    );
  }
}

class _AuthAwareWelcome extends StatelessWidget {
  const _AuthAwareWelcome({required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (auth.isAuthenticated) {
      return WelcomeContainer(
        greeting: 'Hey, ${auth.currentUserDisplayName}',
        summary: homeViewModel.text('welcome.summary').isNotEmpty
            ? homeViewModel.text('welcome.summary')
            : 'Ready to explore your next destination?',
        ctaLabel: 'My Account',
        onCta: () {
          context.read<MainTabsViewModel>().openRoute('essentials');
        },
      );
    }
    return WelcomeContainer(
      greeting: homeViewModel.text('welcome.greeting').isNotEmpty
          ? homeViewModel.text('welcome.greeting')
          : 'Welcome, Traveller',
      summary: homeViewModel.text('welcome.summary').isNotEmpty
          ? homeViewModel.text('welcome.summary')
          : 'Sign in to save favourites, book tickets and unlock your personal AI concierge.',
      ctaLabel: 'Sign In',
      onCta: () => AuthScreen.push(context),
    );
  }
}

class _CategoryFilterView extends StatelessWidget {
  const _CategoryFilterView({
    required this.category,
    required this.destinations,
    required this.copy,
  });

  final CategoryItem category;
  final List<Destination> destinations;
  final Map<String, String> copy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: category.color,
                shape: BoxShape.circle,
              ),
              child: Icon(category.icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              category.label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      body: destinations.isEmpty
          ? const Center(
              child: Text(
                'No destinations found for this category.',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              itemCount: destinations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final destination = destinations[index];
                return _DestinationListTile(
                  destination: destination,
                  copy: copy,
                );
              },
            ),
    );
  }
}

class _DestinationListTile extends StatelessWidget {
  const _DestinationListTile({required this.destination, required this.copy});

  final Destination destination;
  final Map<String, String> copy;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              DestinationDetailView(destination: destination, copy: copy),
        ),
      ),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(20),
              ),
              child: SizedBox(
                width: 100,
                child: Image.network(
                  destination.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.border,
                    child: const Icon(
                      Icons.image_outlined,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      destination.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      destination.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 14),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.mutedText,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: ShimmerLoading(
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
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 292,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (_, _) => const ShimmerLoading(
                child: Skeleton(width: 274, height: 292, radius: 28),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: ShimmerLoading(
              child: Column(
                children: [
                  Skeleton(width: double.infinity, height: 92, radius: 24),
                  SizedBox(height: 24),
                  Skeleton(width: double.infinity, height: 164, radius: 28),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
