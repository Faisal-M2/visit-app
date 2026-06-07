import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/app_locale.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/core/widgets/brand_mark.dart';
import 'package:visit_app/features/account/view/account_view.dart';
import 'package:visit_app/features/ai_concierge/viewmodel/ai_concierge_viewmodel.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/favorites/view/favorites_view.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/city_about/view/city_about_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/search/view/search_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class VisitTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VisitTopAppBar({
    super.key,
    required this.brandWord,
    required this.locationName,
    this.selectedRegion,
    this.onLocationTap,
  });

  final String brandWord;
  final String locationName;
  final SharqiaRegion? selectedRegion;
  final VoidCallback? onLocationTap;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: 16,
      title: Row(
        children: [
          BrandMark(brandWord: brandWord),
          const SizedBox(width: 10),
          Flexible(
            child: _LocationButton(
              label: selectedRegion == null
                  ? locationName
                  : context.t(selectedRegion!.translationKey),
              onPressed: onLocationTap ?? () => _showRegionPicker(context),
            ),
          ),
        ],
      ),
      actions: [
        AppBarIcon(
          icon: Icons.search_rounded,
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SearchView())),
        ),
        AppBarIcon(
          icon: Icons.language_rounded,
          onPressed: () => _showLanguagePicker(context),
        ),
        AppBarIcon(
          icon: Icons.favorite_border_rounded,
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
        _ProfileButton(),
        const SizedBox(width: 8),
      ],
    );
  }

  void _showRegionPicker(BuildContext context) => showRegionPicker(context);

  /// Opens the region/city picker bottom sheet. Public so other surfaces
  /// (e.g. the desktop nav bar) can reuse the exact same picker.
  static void showRegionPicker(BuildContext context) {
    final viewModel = context.read<MainTabsViewModel>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: viewModel,
        child: const _RegionPickerSheet(),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(context.t('language.title'), style: titleStyle),
            const SizedBox(height: 20),
            _LanguageOption(
              // Always shown in its own language, regardless of current locale.
              label: 'English',
              locale: 'en',
              onSelect: (locale) => _setLocale(context, locale),
            ),
            const SizedBox(height: 12),
            _LanguageOption(
              // Always shown in its own language, regardless of current locale.
              label: 'العربية',
              locale: 'ar',
              onSelect: (locale) => _setLocale(context, locale),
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
    final aiConciergeViewModel = context.read<AiConciergeViewModel>();
    Navigator.of(context).pop();
    await context.setLocale(Locale(locale));
    await Future.wait([
      mainTabsViewModel.setLocale(locale),
      homeViewModel.setLocale(locale),
      ticketWalletViewModel.setLocale(locale),
      ticketScannerViewModel.setLocale(locale),
      aiConciergeViewModel.setLocale(locale),
    ]);
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 78;
        final borderRadius = BorderRadius.circular(18);

        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: label,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                borderRadius: borderRadius,
                child: Container(
                  height: 34,
                  width: isCompact ? 38 : null,
                  constraints: isCompact
                      ? null
                      : BoxConstraints(maxWidth: constraints.maxWidth),
                  padding: EdgeInsets.symmetric(horizontal: isCompact ? 0 : 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: isCompact
                      ? const Center(
                          child: Icon(
                            Icons.place_outlined,
                            size: 17,
                            color: AppColors.gold,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 16,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: labelStyle,
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Avatar / profile button in the top app bar.
/// Shows a gradient circle with the user's initial when signed in,
/// or a plain person icon for guests. Tapping always opens the Account screen.
class _ProfileButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (auth.isAuthenticated) {
      final initial = auth.currentUserDisplayName.substring(0, 1).toUpperCase();
      return GestureDetector(
        onTap: () => _openAccount(context),
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsetsDirectional.only(end: 4),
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
                fontSize: 13,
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
              title: Text(context.t('account.title')),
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

class _RegionPickerSheet extends StatelessWidget {
  const _RegionPickerSheet();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MainTabsViewModel>();
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        minChildSize: 0.34,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 36),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Text(context.t('regions.selectTitle'), style: titleStyle),
              const SizedBox(height: 16),
              ...SharqiaRegion.values.map(
                (region) => _RegionOption(
                  region: region,
                  isSelected: viewModel.selectedRegion == region,
                  onSelect: () {
                    context.read<MainTabsViewModel>().setRegion(region);
                    Navigator.of(context).pop();
                  },
                  onAbout: () {
                    final navigator = Navigator.of(context);
                    navigator.pop();
                    navigator.push(
                      MaterialPageRoute(
                        builder: (_) => CityAboutView(region: region),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RegionOption extends StatelessWidget {
  const _RegionOption({
    required this.region,
    required this.isSelected,
    required this.onSelect,
    required this.onAbout,
  });

  final SharqiaRegion region;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    final subtitleStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.secondaryText,
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.fuchsia.withValues(alpha: 0.12)
            : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.fuchsia : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onSelect,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.t(region.translationKey),
                            style: titleStyle,
                          ),
                          Text(
                            context.t(region.altTranslationKey),
                            style: subtitleStyle,
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.fuchsia,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          ),
          Tooltip(
            message: context.t('cityAbout.openAction'),
            child: IconButton(
              onPressed: onAbout,
              icon: const Icon(Icons.info_outline_rounded),
              color: AppColors.gold,
              iconSize: 21,
              padding: const EdgeInsetsDirectional.only(end: 10),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.locale,
    required this.onSelect,
  });

  final String label;
  final String locale;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    return GestureDetector(
      onTap: () => onSelect(locale),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(
              locale == AppLocale.arabic.languageCode
                  ? Icons.format_textdirection_r_to_l_rounded
                  : Icons.format_textdirection_l_to_r_rounded,
              color: AppColors.fuchsia,
              size: 22,
            ),
            const SizedBox(width: 14),
            Text(label, style: labelStyle),
          ],
        ),
      ),
    );
  }
}
