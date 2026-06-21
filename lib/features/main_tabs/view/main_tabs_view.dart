import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/app_bottom_navigation_bar.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/core/widgets/visit_top_app_bar.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/data/services/deep_link_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/ai_trip/view/ai_trip_view.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/auth/view/reset_password_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/essentials/view/essentials_view.dart';
import 'package:visit_app/features/favorites/view/favorites_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/home/view/home_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/data/services/pending_ticket_grant_service.dart';
import 'package:visit_app/data/services/web_payment_return.dart';
import 'package:visit_app/features/payments/view/payment_processing_view.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/main_tabs/widgets/desktop_nav_bar.dart';
import 'package:visit_app/features/map/view/map_view.dart';
import 'package:visit_app/features/placeholder/view/placeholder_view.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_role_view.dart';
import 'package:visit_app/features/tickets/view/ticket_wallet_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/trip/widgets/my_trip_fab.dart';

// ─────────────────────────────────────────────────────────────
// MainTabsView — root tabbed shell (mobile bottom nav / desktop top nav)
// ─────────────────────────────────────────────────────────────

class MainTabsView extends StatefulWidget {
  const MainTabsView({super.key});

  @override
  State<MainTabsView> createState() => _MainTabsViewState();
}

class _MainTabsViewState extends State<MainTabsView>
    with WidgetsBindingObserver {
  static const Duration _backgroundRefreshThreshold = Duration(minutes: 5);
  static const double _desktopBreakpoint = 900;
  DateTime? _backgroundedAt;

  /// Subscription to AuthViewModel's password-recovery nav intent.
  /// Lets this View react to "recovery link was tapped" purely by
  /// reading ViewModel state and calling Navigator — no Supabase
  /// calls here, per the MVVM boundary rule.
  StreamSubscription<AuthNavEvent>? _authNavSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Open an event detail directly when launched via a `?event=<slug>` deep
    // link (web). Runs once after the first frame so providers are available.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handlePaymentReturn();
      _handleInitialDeepLink();
      _listenForAuthNavigation();
    });
  }

  /// After a web card payment, Moyasar redirects back with `?id=&status=`.
  /// Promote the saved checkout context into a pending grant and open My Tickets,
  /// where the existing recovery redeems it idempotently. No-op on native / when
  /// there's no payment return in the URL.
  Future<void> _handlePaymentReturn() async {
    final ret = readWebPaymentReturn();
    if (ret == null) return;
    clearWebPaymentReturnUrl();
    // Capture the title before promote (which clears the context) for the thanks.
    final title =
        PendingTicketGrantService.instance.readInFlightContext()?['title']
            as String? ??
        '';
    final created = await PendingTicketGrantService.instance
        .promoteInFlightToGrant(paymentId: ret.id, status: ret.status);
    if (!mounted) return;
    if (created) {
      // Show "Completing your payment…" → issue the ticket → thanks screen.
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PaymentProcessingView(title: title)),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t('payment.failed'))));
    }
  }

  /// Resolves the launch deep link (if any) and pushes the matching event's
  /// detail page on top of the tab shell. No-op when there is no link or the
  /// slug does not resolve to a destination.
  Future<void> _handleInitialDeepLink() async {
    final slug = DeepLinkService.instance.consumeInitialEventSlug();
    if (slug == null || !mounted) return;
    final locale = context.localeCode;
    final destination = await VisitContentService.instance.getDestinationBySlug(
      slug: slug,
      locale: locale,
    );
    if (destination == null || !mounted) return;
    final copy = VisitContentService.instance.getCachedCopy(locale: locale);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            DestinationDetailView(destination: destination, copy: copy),
      ),
    );
  }

  /// Listens for password-recovery navigation intents from AuthViewModel
  /// and pushes the reset-password screen. Two paths feed into the same
  /// navigation call:
  ///  1. consumePendingNavEvent() — catches an event that fired *before*
  ///     this listener existed (e.g. during SplashView's ~3s animation,
  ///     right after a cold launch from the reset-password deep link).
  ///  2. navigationStream — catches an event that fires *after* this
  ///     listener is attached (e.g. app already running in the
  ///     background/foreground when the link is tapped).
  /// Kept here (not in the ViewModel) because navigation is a View
  /// concern under this app's MVVM rules — the ViewModel only emits an
  /// intent, it never calls Navigator itself.
  void _listenForAuthNavigation() {
    final authViewModel = context.read<AuthViewModel>();

    final pending = authViewModel.consumePendingNavEvent();
    if (pending == AuthNavEvent.passwordRecovery) {
      _navigateToResetPassword();
    }

    _authNavSub = authViewModel.navigationStream.listen((event) {
      if (event == AuthNavEvent.passwordRecovery) {
        _navigateToResetPassword();
      }
    });
  }

  /// Pushes ResetPasswordScreen using the same PageRouteBuilder +
  /// FadeTransition style SplashView uses for its own navigation, so
  /// the transition feels consistent with the rest of the app.
  void _navigateToResetPassword() {
    if (!mounted) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ResetPasswordScreen(),
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _authNavSub?.cancel();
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

      // Renew a session that may have expired while backgrounded on every
      // resume (the per-call service guard is the real safety net on web, where
      // this lifecycle event is unreliable; this just keeps mobile snappy).
      if (mounted) context.read<MainTabsViewModel>().refreshSession();

      if (elapsed >= _backgroundRefreshThreshold && mounted) {
        context.read<MainTabsViewModel>().refreshData();
        context.read<HomeViewModel>().refreshData();
        context.read<TicketWalletViewModel>().refreshData();
      }
    }
  }

  bool _isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= _desktopBreakpoint;

  /// The trip FAB is hidden on tabs that have their own bottom UI: the map
  /// (trip estimate bar) and the AI Trip page (chat input).
  bool _hideTripFab(List<NavigationItem> navItems, int currentIndex) {
    if (currentIndex < 0 || currentIndex >= navItems.length) return false;
    final key = navItems[currentIndex].routeKey.toLowerCase();
    return key == 'map' || key == 'ai_trip';
  }

  /// Reloads favorites whenever the Favorites tab becomes active, so the list
  /// reflects changes made on other screens (and a now-warm destination cache).
  void _refreshFavoritesIfNeeded(List<NavigationItem> navItems, int index) {
    if (index < 0 || index >= navItems.length) return;
    final key = navItems[index].routeKey.toLowerCase();
    if (key == 'favorites' || key == 'favourites') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<FavoritesViewModel>().refresh();
      });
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

    final navItems = _buildNavItems(context, viewModel, authViewModel);
    final isDesktop = _isDesktop(context);

    final hideTripFab = _hideTripFab(navItems, viewModel.currentIndex);

    if (isDesktop) {
      return Scaffold(
        body: Stack(
          children: [
            // Content fills the viewport; the glassy nav overlays its top.
            Positioned.fill(
              child: PageView(
                controller: viewModel.pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) {
                  viewModel.onPageChanged(i);
                  _refreshFavoritesIfNeeded(navItems, i);
                },
                children: _buildPages(navItems, desktopTopInset: 72),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: DesktopNavBar(
                brandWord: viewModel.text('brand.word'),
                locationName: viewModel.text('location.default'),
                selectedRegion: viewModel.selectedRegion,
                navItems: navItems,
                currentIndex: viewModel.currentIndex,
                onTap: viewModel.onTabTap,
              ),
            ),
            if (!hideTripFab)
              PositionedDirectional(
                end: 24,
                bottom: 24,
                child: SafeArea(child: const MyTripFab()),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: VisitTopAppBar(
        brandWord: viewModel.text('brand.word'),
        locationName: viewModel.text('location.default'),
        selectedRegion: viewModel.selectedRegion,
      ),
      body: Stack(
        children: [
          PageView(
            controller: viewModel.pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (i) {
              viewModel.onPageChanged(i);
              _refreshFavoritesIfNeeded(navItems, i);
            },
            children: _buildPages(navItems),
          ),
          if (!hideTripFab)
            PositionedDirectional(
              end: 16,
              bottom: 16,
              child: SafeArea(child: const MyTripFab()),
            ),
          if (kDebugMode)
            PositionedDirectional(
              start: 16,
              bottom: 16,
              child: SafeArea(
                child: FloatingActionButton(
                  heroTag: 'debugRecovery',
                  backgroundColor: Colors.deepOrange,
                  onPressed: () => context
                      .read<AuthViewModel>()
                      .debugTriggerPasswordRecovery(),
                  child: const Icon(Icons.bug_report),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: viewModel.currentIndex,
        items: navItems,
        onTap: viewModel.onTabTap,
      ),
    );
  }

  // Essentials moved to the top app bar, so it is hidden from the bottom nav;
  // Favorites takes its place (shown from the feed instead of being hidden).
  static const _hiddenRouteKeys = {
    'ai_concierge',
    'ai-concierge',
    'concierge',
    'essentials',
    'profile',
    'account',
  };

  NavigationItem _aiTripItem(BuildContext context) => NavigationItem(
    icon: Icons.auto_awesome_rounded,
    routeKey: 'ai_trip',
    label: context.t('nav.aiTrip'),
    title: context.t('nav.aiTrip'),
    subtitle: '',
  );

  NavigationItem _favoritesItem(BuildContext context) => NavigationItem(
    icon: Icons.favorite_border_rounded,
    routeKey: 'favorites',
    label: context.t('nav.favorites'),
    title: context.t('favorites.title'),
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
    // AI Trip Builder lives in the bottom nav (replacing the old Favorites tab).
    if (!reversed.any((item) => item.routeKey.toLowerCase() == 'ai_trip')) {
      reversed.add(_aiTripItem(context));
    }
    final alreadyHasTickets = reversed.any((item) {
      final key = item.routeKey.toLowerCase();
      return key == 'tickets' ||
          key == 'ticket' ||
          key == 'booking' ||
          key == 'my_tickets' ||
          key == 'my-tickets';
    });
    if (!alreadyHasTickets) reversed.add(_ticketsItem(context));

    // Ensure Favorites is present even if the feed had no Essentials slot.
    final alreadyHasFavorites = reversed.any((item) {
      final key = item.routeKey.toLowerCase();
      return key == 'favorites' || key == 'favourites';
    });
    if (!alreadyHasFavorites) reversed.add(_favoritesItem(context));

    // Swap the Map and Favorites tabs so Favorites sits where Map was.
    final mapIndex = reversed.indexWhere(
      (item) => item.routeKey.toLowerCase() == 'map',
    );
    final favIndex = reversed.indexWhere((item) {
      final key = item.routeKey.toLowerCase();
      return key == 'favorites' || key == 'favourites';
    });
    if (mapIndex != -1 && favIndex != -1) {
      final mapItem = reversed[mapIndex];
      reversed[mapIndex] = reversed[favIndex];
      reversed[favIndex] = mapItem;
    }
    return reversed;
  }

  /// Build one page per nav item in the same order as the server returned them.
  ///
  /// On desktop the glassy nav overlays the content, so every page except the
  /// full-bleed home hero is padded down by [desktopTopInset] to clear it.
  List<Widget> _buildPages(
    List<NavigationItem> items, {
    double desktopTopInset = 0,
  }) {
    return items.map((item) {
      final key = item.routeKey.toLowerCase();
      final page = switch (key) {
        'home' => const HomeView(),
        'map' => const MapView(),
        'ai_trip' => const AiTripView(showBackButton: false),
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
      if (desktopTopInset > 0 && key != 'home') {
        return Padding(
          padding: EdgeInsets.only(top: desktopTopInset),
          child: page,
        );
      }
      return page;
    }).toList();
  }
}

// ─────────────────────────────────────────────────────────────
// _NavPlaceholder — fallback page for unknown route keys
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _MainTabsSkeleton — shimmer placeholder while content loads
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _BottomNavSkeleton — shimmer placeholder for the bottom nav bar
// ─────────────────────────────────────────────────────────────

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
