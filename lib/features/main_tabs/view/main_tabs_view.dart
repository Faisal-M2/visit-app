import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/app_bottom_navigation_bar.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/core/widgets/visit_top_app_bar.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/essentials/view/essentials_view.dart';
import 'package:visit_app/features/favorites/view/favorites_view.dart';
import 'package:visit_app/features/home/view/home_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/placeholder/view/placeholder_view.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_role_view.dart';
import 'package:visit_app/features/tickets/view/ticket_wallet_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class MainTabsView extends StatefulWidget {
  const MainTabsView({super.key});

  @override
  State<MainTabsView> createState() => _MainTabsViewState();
}

class _MainTabsViewState extends State<MainTabsView>
    with WidgetsBindingObserver {
  static const Duration _backgroundRefreshThreshold = Duration(minutes: 5);
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt = DateTime.now();
      return;
    }

    if (state == AppLifecycleState.resumed && _backgroundedAt != null) {
      final elapsed = DateTime.now().difference(_backgroundedAt!);
      _backgroundedAt = null;

      if (elapsed >= _backgroundRefreshThreshold && mounted) {
        context.read<MainTabsViewModel>().refreshData();
        context.read<HomeViewModel>().refreshData();
        context.read<TicketWalletViewModel>().refreshData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MainTabsViewModel>();
    final authViewModel = context.watch<AuthViewModel>();

    if (viewModel.hasError && viewModel.navigationItems.isEmpty) {
      return Scaffold(
        body: CustomErrorWidget(
          message: viewModel.errorMessage?.isNotEmpty == true
              ? viewModel.errorMessage!
              : context.t('errors.generic'),
          onRetry: viewModel.loadContent,
        ),
      );
    }

    if (viewModel.isLoading && viewModel.navigationItems.isEmpty) {
      return const Scaffold(
        appBar: VisitTopAppBar(brandWord: '', locationName: ''),
        body: _MainTabsSkeleton(),
        bottomNavigationBar: _BottomNavSkeleton(),
      );
    }

    if (authViewModel.isTicketScanner) {
      return Scaffold(
        appBar: VisitTopAppBar(
          brandWord: viewModel.text('brand.word'),
          locationName: viewModel.text('location.default'),
          selectedRegion: viewModel.selectedRegion,
        ),
        body: const SafeArea(child: TicketScannerRoleView()),
      );
    }

    return Scaffold(
      extendBody: true,
      appBar: VisitTopAppBar(
        brandWord: viewModel.text('brand.word'),
        locationName: viewModel.text('location.default'),
        selectedRegion: viewModel.selectedRegion,
      ),
      body: PageView(
        controller: viewModel.pageController,
        onPageChanged: viewModel.onPageChanged,
        children: _buildPages(
          _buildNavItems(context, viewModel, authViewModel),
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: viewModel.currentIndex,
        items: _buildNavItems(context, viewModel, authViewModel),
        onTap: viewModel.onTabTap,
      ),
    );
  }

  static const _hiddenRouteKeys = {
    'map',
    'ai_concierge',
    'ai-concierge',
    'concierge',
  };

  NavigationItem _profileItem(BuildContext context) => NavigationItem(
    icon: Icons.person_outline_rounded,
    routeKey: 'profile',
    label: context.t('nav.profile'),
    title: context.t('nav.profile'),
    subtitle: '',
  );

  NavigationItem _ticketsItem(BuildContext context) => NavigationItem(
    icon: Icons.confirmation_number_outlined,
    routeKey: 'tickets',
    label: context.t('nav.tickets'),
    title: context.t('nav.ticketsTitle'),
    subtitle: '',
  );

  NavigationItem _scannerItem(BuildContext context) => NavigationItem(
    icon: Icons.qr_code_scanner_rounded,
    routeKey: 'scanner',
    label: context.t('nav.scanner'),
    title: context.t('nav.scanner'),
    subtitle: '',
  );

  /// Build nav items in display order. The list is reversed so Home appears on the left.
  List<NavigationItem> _buildNavItems(
    BuildContext context,
    MainTabsViewModel viewModel,
    AuthViewModel authViewModel,
  ) {
    if (authViewModel.isTicketScanner) {
      return [_scannerItem(context)];
    }

    final filtered = viewModel.navigationItems
        .where(
          (item) => !_hiddenRouteKeys.contains(item.routeKey.toLowerCase()),
        )
        .toList();
    final reversed = filtered.reversed.toList();
    final alreadyHasTickets = reversed.any((item) {
      final key = item.routeKey.toLowerCase();
      return key == 'tickets' ||
          key == 'ticket' ||
          key == 'booking' ||
          key == 'my_tickets' ||
          key == 'my-tickets';
    });
    if (!alreadyHasTickets) reversed.add(_ticketsItem(context));

    final alreadyHasProfile = reversed.any(
      (item) =>
          item.routeKey.toLowerCase() == 'profile' ||
          item.routeKey.toLowerCase() == 'essentials' ||
          item.routeKey.toLowerCase() == 'account',
    );
    if (!alreadyHasProfile) reversed.add(_profileItem(context));
    return reversed;
  }

  /// Build one page per nav item in the same order as the server returned them.
  List<Widget> _buildPages(List<NavigationItem> items) {
    return items.map((item) {
      final key = item.routeKey.toLowerCase();
      return switch (key) {
        'home' => const HomeView(),
        'favorites' || 'favourites' => const FavoritesView(),
        'scanner' => const TicketScannerRoleView(),
        'tickets' ||
        'ticket' ||
        'booking' ||
        'my_tickets' ||
        'my-tickets' => const SafeArea(child: TicketWalletView()),
        'essentials' ||
        'profile' ||
        'account' => const SafeArea(child: EssentialsView()),
        _ => _NavPlaceholder(routeKey: item.routeKey),
      };
    }).toList();
  }
}

class _NavPlaceholder extends StatelessWidget {
  const _NavPlaceholder({required this.routeKey});

  final String routeKey;

  @override
  Widget build(BuildContext context) {
    final item = context
        .watch<MainTabsViewModel>()
        .navigationItems
        .where((navItem) => navItem.routeKey == routeKey)
        .firstOrNull;

    return PlaceholderView(
      icon: item?.icon ?? Icons.widgets_outlined,
      title: item?.title ?? '',
      subtitle: item?.subtitle ?? '',
    );
  }
}

class _MainTabsSkeleton extends StatelessWidget {
  const _MainTabsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(width: 190, height: 36, radius: 12),
                  SizedBox(height: 12),
                  Skeleton(width: double.infinity, height: 18, radius: 8),
                  SizedBox(height: 28),
                  Skeleton(width: double.infinity, height: 292, radius: 28),
                  SizedBox(height: 18),
                  Skeleton(width: double.infinity, height: 92, radius: 24),
                  SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavSkeleton extends StatelessWidget {
  const _BottomNavSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: ShimmerLoading(
          child: Skeleton(width: double.infinity, height: 70, radius: 26),
        ),
      ),
    );
  }
}
