import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/app_bar_buttons.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/core/widgets/brand_mark.dart';
import 'package:visit_app/core/widgets/region_picker_sheet.dart';
import 'package:visit_app/features/essentials/view/essentials_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/search/view/search_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/visit_card/viewmodel/visit_card_viewmodel.dart';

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
            child: AppBarLocationButton(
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
          icon: Icons.grid_view_rounded,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(
                  backgroundColor: AppColors.background,
                  leading: const BackButton(color: AppColors.primaryText),
                ),
                body: const SafeArea(child: EssentialsView()),
              ),
            ),
          ),
        ),
        const AppBarProfileButton(),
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
        child: const RegionPickerSheet(),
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
            LanguageOption(
              // Always shown in its own language, regardless of current locale.
              label: 'English',
              locale: 'en',
              onSelect: (locale) => _setLocale(context, locale),
            ),
            const SizedBox(height: 12),
            LanguageOption(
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
    final favoritesViewModel = context.read<FavoritesViewModel>();
    final visitCardViewModel = context.read<VisitCardViewModel>();
    Navigator.of(context).pop();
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
