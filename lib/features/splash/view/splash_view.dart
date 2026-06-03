import 'package:flutter/material.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainTabsView()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final splashAsset = context.localeCode == 'ar'
        ? 'assets/logos/text-logo-ar.png'
        : 'assets/logos/text-logo-en.png';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Image(
          image: AssetImage(splashAsset),
          width: 260,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
