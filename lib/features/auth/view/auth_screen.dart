import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/features/auth/view/welcome_dialog.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/auth/widgets/auth_form_sheet.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';

/// Full-screen authentication landing page.
/// Pass [onGuestContinue] if the caller allows guest browsing.
/// Pass [isRequired] = true to hide the "Continue as Guest" option.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.onGuestContinue,
    this.isRequired = false,
    this.headline,
    this.subheadline,
    this.autoOpenForm = false,
  });

  final VoidCallback? onGuestContinue;
  final bool isRequired;
  final String? headline;
  final String? subheadline;

  /// If true, immediately opens AuthFormSheet on first frame — used when
  /// navigating here from the password-reset flow, so the user lands
  /// straight on the sign-in form instead of the landing page.
  final bool autoOpenForm;

  static Future<bool?> push(
    BuildContext context, {
    String? headline,
    String? subheadline,
    bool isRequired = false,
    bool autoOpenForm = false,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          headline: headline,
          subheadline: subheadline,
          isRequired: isRequired,
          autoOpenForm: autoOpenForm,
        ),
      ),
    );
  }

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoOpenForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openForm(context);
      });
    }
  }

  void _close(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
      return;
    }
    widget.onGuestContinue?.call();
  }

  Future<void> _openForm(BuildContext context) async {
    final authViewModel = context.read<AuthViewModel>();
    final navigator = Navigator.of(context);
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: authViewModel,
        child: const AuthFormSheet(),
      ),
    );
    if (result == true) {
      if (!context.mounted) return;
      final mainTabs = context.read<MainTabsViewModel>();
      await WelcomeDialog.show(context);
      navigator.popUntil((route) => route.isFirst);
      mainTabs.onTabTap(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('images/auth_background.jpeg', fit: BoxFit.cover),
          const ColoredBox(color: Color(0x66000000)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.35, 0.65, 1.0],
                colors: [
                  Color(0x55000000),
                  Color(0x22000000),
                  Color(0xBB000000),
                  Color(0xF2000000),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
                    child: IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => _close(context),
                    ),
                  ),
                ),
                const Spacer(),
                Image.asset(
                  'assets/logos/Logo.png',
                  height: 90,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        onPressed: () => _openForm(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.fuchsia,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          context.t('auth.signInCreate'),
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!widget.isRequired) ...[
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => _close(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 17),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            context.t('auth.continueAsGuest'),
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        context.t('auth.businessHint'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.t('auth.legal'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
