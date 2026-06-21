import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/core/widgets/brand_mark.dart';
import 'package:visit_app/core/widgets/visit_top_app_bar.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/features/account/view/account_view.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/favorites/view/favorites_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/main_tabs/widgets/nav_action_button.dart';
import 'package:visit_app/features/search/view/search_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/visit_card/viewmodel/visit_card_viewmodel.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// DesktopNavBar — glassy sticky top navigation bar for desktop
// ─────────────────────────────────────────────────────────────

/// Desktop top navigation bar — matches visit-website header style.
/// Height: 72px, sticky, backdrop blur effect, nav links centered.
///
/// Used by [MainTabsView] on viewports >= 900px wide, overlaying the
/// top of the page content.
class DesktopNavBar extends StatelessWidget {
  const DesktopNavBar({
    super.key,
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
              NavActionButton(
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
              NavActionButton(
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
              NavActionButton(
                icon: Icons.search_rounded,
                tooltip: 'Search',
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SearchView())),
              ),
              NavActionButton(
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

  Future<void> _setLocale(BuildContext context, String locale) async {
    final mainTabsViewModel = context.read<MainTabsViewModel>();
    final homeViewModel = context.read<HomeViewModel>();
    final ticketWalletViewModel = context.read<TicketWalletViewModel>();
    final ticketScannerViewModel = context.read<TicketScannerViewModel>();
    final favoritesViewModel = context.read<FavoritesViewModel>();
    final visitCardViewModel = context.read<VisitCardViewModel>();
    await context.setLocale(Locale(locale));
    await Future.wait([
      mainTabsViewModel.setLocale(locale),
      homeViewModel.setLocale(locale),
      ticketWalletViewModel.setLocale(locale),
      ticketScannerViewModel.setLocale(locale),
      favoritesViewModel.setLocale(locale),
      visitCardViewModel.setLocale(locale),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────
// _DesktopCityButton — hoverable city/region chip
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _DesktopNavItem — hoverable centered nav link
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _DesktopProfileButton — avatar/sign-in button on the right
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _DesktopLanguageOption — language row in the picker sheet
// ─────────────────────────────────────────────────────────────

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
