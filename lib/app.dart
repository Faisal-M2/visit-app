import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_constants.dart';
import 'package:visit_app/core/theme/app_theme.dart';
import 'package:visit_app/features/ai_concierge/viewmodel/ai_concierge_viewmodel.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/splash/view/splash_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class VisitAlUlaApp extends StatelessWidget {
  const VisitAlUlaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => MainTabsViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => FavoritesViewModel()),
        ChangeNotifierProvider(create: (_) => AiConciergeViewModel()),
        ChangeNotifierProvider(create: (_) => TicketWalletViewModel()),
        ChangeNotifierProvider(create: (_) => TicketScannerViewModel()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashView(),
      ),
    );
  }
}
