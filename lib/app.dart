import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/theme/app_theme.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/map/viewmodel/map_viewmodel.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';
import 'package:visit_app/features/ai_trip/viewmodel/ai_trip_viewmodel.dart';
import 'package:visit_app/features/splash/view/splash_view.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/visit_card/viewmodel/visit_card_viewmodel.dart';
import 'package:visit_app/features/gamification/viewmodel/gamification_viewmodel.dart';
import 'package:visit_app/features/gamification/widgets/gamification_global_listener.dart';

final GlobalKey<NavigatorState> globalNavigatorKey =
    GlobalKey<NavigatorState>();

class VisitSharqiaApp extends StatelessWidget {
  const VisitSharqiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => GamificationViewModel()),
        ChangeNotifierProvider(
          create: (_) => MainTabsViewModel(initialLocale: locale),
        ),
        ChangeNotifierProxyProvider<MainTabsViewModel, HomeViewModel>(
          create: (_) => HomeViewModel(initialLocale: locale),
          update: (_, mainTabs, home) {
            home!.updateRegion(mainTabs.selectedRegion);
            return home;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesViewModel(initialLocale: locale),
        ),
        ChangeNotifierProvider(
          create: (_) => MapViewModel(initialLocale: locale),
        ),
        // Shared trip — written by the map, the Trip Builder quiz, and the AI
        // agent; read by the map's trip bar/itinerary. One source of truth.
        ChangeNotifierProvider(create: (_) => TripViewModel()),
        // Global so the AI chat + suggestion survive navigating away and back.
        ChangeNotifierProvider(create: (_) => AiTripViewModel(locale: locale)),
        ChangeNotifierProvider(
          create: (_) => TicketWalletViewModel(initialLocale: locale),
        ),
        ChangeNotifierProvider(
          create: (_) => TicketScannerViewModel(initialLocale: locale),
        ),
        ChangeNotifierProvider(create: (_) => VisitCardViewModel()),
      ],
      child: MaterialApp(
        navigatorKey: globalNavigatorKey,
        onGenerateTitle: (context) => context.tr('app.name'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme(localeCode: locale),
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        builder: (context, child) {
          if (child == null) return const SizedBox.shrink();
          final mediaQuery = MediaQuery.of(context);
          return GamificationGlobalListener(
            navigatorKey: globalNavigatorKey,
            child: MediaQuery(
              data: mediaQuery.copyWith(textScaler: AppTypography.textScaler),
              child: child,
            ),
          );
        },
        home: const SplashView(),
      ),
    );
  }
}
