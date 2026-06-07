import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/core/widgets/app_bottom_navigation_bar.dart';
import 'package:visit_app/core/widgets/brand_mark.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/core/widgets/visit_top_app_bar.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/features/account/view/account_view.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/essentials/view/essentials_view.dart';
import 'package:visit_app/features/ai_trip/view/ai_trip_view.dart';
import 'package:visit_app/features/favorites/view/favorites_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/home/view/home_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/map/view/map_view.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/placeholder/view/placeholder_view.dart';
import 'package:visit_app/features/search/view/search_view.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_role_view.dart';
import 'package:visit_app/features/tickets/view/ticket_wallet_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/trip/widgets/my_trip_fab.dart';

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
              child: _DesktopNavBar(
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
        ],
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: viewModel.currentIndex,
        items: navItems,
        onTap: viewModel.onTabTap,
      ),
    );
  }

  // Favorites moved to the top app bar, so it is hidden from the bottom nav.
  static const _hiddenRouteKeys = {
    'ai_concierge',
    'ai-concierge',
    'concierge',
    'favorites',
    'favourites',
  };

  NavigationItem _aiTripItem(BuildContext context) => NavigationItem(
    icon: Icons.auto_awesome_rounded,
    routeKey: 'ai_trip',
    label: context.t('nav.aiTrip'),
    title: context.t('nav.aiTrip'),
    subtitle: '',
  );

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

/// Desktop top navigation bar — matches visit-website header style.
/// Height: 72px, sticky, backdrop blur effect, nav links centered.
class _DesktopNavBar extends StatelessWidget {
  const _DesktopNavBar({
    required this.brandWord,
    required this.locationName,
    this.selectedRegion,
    required this.navItems,
    required this.currentIndex,
    required this.onTap,
  });

  final String brandWord;
  final String locationName;
  final SharqiaRegion? selectedRegion;
  final List<NavigationItem> navItems;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.55),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            ),
          ),
          child: Row(
            children: [
              // Left: Logo + city picker button
              BrandMark(brandWord: brandWord),
              const SizedBox(width: 12),
              Builder(
                builder: (ctx) {
                  final label = selectedRegion != null
                      ? ctx.t(selectedRegion!.translationKey)
                      : locationName;
                  return _DesktopCityButton(label: label);
                },
              ),
              const SizedBox(width: 48),
              // Center: Navigation links
              ...List.generate(navItems.length, (index) {
                final item = navItems[index];
                final isActive = currentIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _DesktopNavItem(
                    label: item.label,
                    icon: item.icon,
                    isActive: isActive,
                    onTap: () => onTap(index),
                  ),
                );
              }),
              const Spacer(),
              // Right: Action buttons
              _NavActionButton(
                icon: Icons.favorite_border_rounded,
                tooltip: 'Favorites',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      backgroundColor: AppColors.background,
                      appBar: AppBar(
                        backgroundColor: AppColors.background,
                        leading: const BackButton(color: AppColors.primaryText),
                      ),
                      body: const SafeArea(child: FavoritesView()),
                    ),
                  ),
                ),
              ),
              _NavActionButton(
                icon: Icons.confirmation_number_outlined,
                tooltip: 'Tickets',
                onPressed: () {
                  final ticketIndex = navItems.indexWhere(
                    (item) =>
                        item.routeKey.toLowerCase() == 'tickets' ||
                        item.routeKey.toLowerCase() == 'ticket',
                  );
                  if (ticketIndex >= 0) onTap(ticketIndex);
                },
              ),
              _NavActionButton(
                icon: Icons.search_rounded,
                tooltip: 'Search',
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SearchView())),
              ),
              _NavActionButton(
                icon: Icons.language_rounded,
                tooltip: 'Language',
                onPressed: () => _showLanguagePicker(context),
              ),
              const SizedBox(width: 8),
              _DesktopProfileButton(),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Language / اللغة',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            _DesktopLanguageOption(
              flag: '🇬🇧',
              label: 'English',
              onTap: () {
                Navigator.of(context).pop();
                _setLocale(context, 'en');
              },
            ),
            const SizedBox(height: 12),
            _DesktopLanguageOption(
              flag: '🇸🇦',
              label: 'العربية',
              onTap: () {
                Navigator.of(context).pop();
                _setLocale(context, 'ar');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _setLocale(BuildContext context, String locale) {
    context.read<MainTabsViewModel>().setLocale(locale);
    context.read<HomeViewModel>().setLocale(locale);
    context.read<TicketWalletViewModel>().setLocale(locale);
  }
}

/// City/region chip in the desktop nav bar. Tapping opens the same region
/// picker used on mobile, so the city can be changed from desktop too.
class _DesktopCityButton extends StatefulWidget {
  const _DesktopCityButton({required this.label});

  final String label;

  @override
  State<_DesktopCityButton> createState() => _DesktopCityButtonState();
}

class _DesktopCityButtonState extends State<_DesktopCityButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => VisitTopAppBar.showRegionPicker(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: _hovered ? 0.20 : 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: _hovered ? 0.45 : 0.0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.place_outlined, size: 15, color: AppColors.gold),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopNavItem extends StatefulWidget {
  const _DesktopNavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_DesktopNavItem> createState() => _DesktopNavItemState();
}

class _DesktopNavItemState extends State<_DesktopNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = widget.isActive || _hovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.fuchsia.withValues(alpha: 0.14)
                : _hovered
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: isHighlighted
                  ? AppColors.fuchsia
                  : AppColors.secondaryText,
              fontSize: 14,
              fontWeight: widget.isActive ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavActionButton extends StatefulWidget {
  const _NavActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_NavActionButton> createState() => _NavActionButtonState();
}

class _NavActionButtonState extends State<_NavActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 38,
            height: 38,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: _hovered
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Icon(
              widget.icon,
              size: 20,
              color: _hovered ? AppColors.primaryText : AppColors.secondaryText,
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopProfileButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (auth.isAuthenticated) {
      final initial = auth.currentUserDisplayName.substring(0, 1).toUpperCase();
      return GestureDetector(
        onTap: () => _openAccount(context),
        child: Container(
          width: 34,
          height: 34,
          margin: const EdgeInsets.only(left: 8),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.fuchsia, AppColors.blue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      );
    }

    return AppBarIcon(
      icon: Icons.person_outline_rounded,
      onPressed: () => _openAccount(context),
    );
  }

  void _openAccount(BuildContext context) {
    final auth = context.read<AuthViewModel>();
    if (auth.isAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('Account'),
              backgroundColor: AppColors.background,
              leading: const BackButton(),
            ),
            body: const AccountView(),
          ),
        ),
      );
    } else {
      AuthScreen.push(context);
    }
  }
}

class _DesktopLanguageOption extends StatelessWidget {
  const _DesktopLanguageOption({
    required this.flag,
    required this.label,
    required this.onTap,
  });

  final String flag;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
