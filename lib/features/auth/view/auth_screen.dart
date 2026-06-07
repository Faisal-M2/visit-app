import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/features/auth/view/welcome_dialog.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';

/// Full-screen authentication landing page.
/// Pass [onGuestContinue] if the caller allows guest browsing.
/// Pass [isRequired] = true to hide the "Continue as Guest" option.
class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    this.onGuestContinue,
    this.isRequired = false,
    this.headline,
    this.subheadline,
  });

  final VoidCallback? onGuestContinue;
  final bool isRequired;
  final String? headline;
  final String? subheadline;

  static Future<bool?> push(
    BuildContext context, {
    String? headline,
    String? subheadline,
    bool isRequired = false,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          headline: headline,
          subheadline: subheadline,
          isRequired: isRequired,
        ),
      ),
    );
  }

  void _close(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
      return;
    }
    onGuestContinue?.call();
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
        child: const _AuthFormSheet(),
      ),
    );
    if (result == true) {
      if (!context.mounted) return;
      final mainTabs = context.read<MainTabsViewModel>();
      // Celebrate the fresh sign-in over the auth screen, then close it.
      await WelcomeDialog.show(context);
      // Pop the auth screen AND any pages it was opened over (e.g. the pushed
      // Account page) back to the main tabs, then land on Home. Home is the
      // first tab (the nav is reversed so Home sits at index 0).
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
          // Background image
          Image.asset(
            'images/auth_background.jpeg',
            fit: BoxFit.cover,
          ),
          // Uniform dark scrim
          const ColoredBox(color: Color(0x66000000)),
          // Gradient overlay — heavier at bottom for button readability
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
                // Close button
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => _close(context),
                    ),
                  ),
                ),
                const Spacer(),
                // Logo
                Image.asset(
                  'assets/logos/Logo.png',
                  height: 90,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
                const Spacer(),
                // Buttons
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
                      if (!isRequired) ...[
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

// ---------------------------------------------------------------------------
// Form bottom sheet
// ---------------------------------------------------------------------------

class _AuthFormSheet extends StatefulWidget {
  const _AuthFormSheet();

  @override
  State<_AuthFormSheet> createState() => _AuthFormSheetState();
}

class _AuthFormSheetState extends State<_AuthFormSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _companyNameCtrl = TextEditingController();
  final _permitNumberCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// Selected account type for sign-up. Defaults to a normal user.
  String _accountType = 'user';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().switchMode(AuthMode.signIn);
    });
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<AuthViewModel>().switchMode(
          _tabController.index == 0 ? AuthMode.signIn : AuthMode.signUp,
        );
        _formKey.currentState?.reset();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _companyNameCtrl.dispose();
    _permitNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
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
            // Tabs
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.secondaryText,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
                tabs: [
                  Tab(text: context.t('common.signIn')),
                  Tab(text: context.t('common.createAccount')),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey(viewModel.mode),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (viewModel.mode == AuthMode.signUp) ...[
                    _Field(
                      controller: _nameCtrl,
                      label: context.t('auth.fullName'),
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 14),
                    _AccountTypeSelector(
                      value: _accountType,
                      onChanged: (v) => setState(() => _accountType = v),
                    ),
                    const SizedBox(height: 14),
                    if (_accountType == 'company') ...[
                      _Field(
                        controller: _companyNameCtrl,
                        label: context.t('auth.companyName'),
                        icon: Icons.apartment_rounded,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? context.t('auth.companyNameRequired')
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_accountType == 'tour_guide') ...[
                      _Field(
                        controller: _permitNumberCtrl,
                        label: context.t('auth.permitNumber'),
                        icon: Icons.badge_outlined,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? context.t('auth.permitNumberRequired')
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                  _Field(
                    controller: _emailCtrl,
                    label: context.t('auth.email'),
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return context.t('auth.emailRequired');
                      if (!v.contains('@')) return context.t('auth.emailInvalid');
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _Field(
                    controller: _passwordCtrl,
                    label: context.t('auth.password'),
                    icon: Icons.lock_outline,
                    obscureText: viewModel.obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        viewModel.obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      onPressed: viewModel.togglePasswordVisibility,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return context.t('auth.passwordRequired');
                      if (viewModel.mode == AuthMode.signUp && v.length < 6) {
                        return context.t('auth.passwordMinShort');
                      }
                      return null;
                    },
                  ),
                  if (viewModel.mode == AuthMode.signIn)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: _handleForgotPassword,
                        child: Text(
                          context.t('auth.forgotPassword'),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 14),
                ],
              ),
            ),
            if (viewModel.hasError && viewModel.errorMessage != null)
              _Banner(text: viewModel.errorMessage!, isError: true),
            if (viewModel.successMessage != null)
              _Banner(text: viewModel.successMessage!, isError: false),
            const SizedBox(height: 4),
            FilledButton(
              onPressed: viewModel.isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.fuchsia,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: viewModel.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      viewModel.mode == AuthMode.signIn
                          ? context.t('common.signIn')
                          : context.t('common.createAccount'),
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            // Social sign-in divider & buttons
            _SocialDivider(),
            const SizedBox(height: 14),
            _SocialButtons(
              onSuccess: () {
                if (mounted) Navigator.of(context).pop(true);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.mode == AuthMode.signIn) {
      final success = await viewModel.signIn(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (success && mounted) Navigator.of(context).pop(true);
    } else {
      final success = await viewModel.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        displayName: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : null,
        accountType: _accountType,
        companyName: _accountType == 'company' && _companyNameCtrl.text.trim().isNotEmpty
            ? _companyNameCtrl.text.trim()
            : null,
        permitNumber: _accountType == 'tour_guide' && _permitNumberCtrl.text.trim().isNotEmpty
            ? _permitNumberCtrl.text.trim()
            : null,
      );
      if (success && mounted) {
        _tabController.animateTo(0);
        viewModel.switchMode(AuthMode.signIn);
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('auth.emailFirst'))),
      );
      return;
    }
    await context.read<AuthViewModel>().resetPassword(email);
  }
}

// ---------------------------------------------------------------------------
// Shared form widgets
// ---------------------------------------------------------------------------

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(color: AppColors.primaryText),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        prefixIcon: Icon(icon, color: AppColors.secondaryText, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.fuchsia),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.fuchsia),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.fuchsia),
        ),
      ),
    );
  }
}

/// Segmented selector for the sign-up account type (user / company / guide).
class _AccountTypeSelector extends StatelessWidget {
  const _AccountTypeSelector({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <(String, IconData, String)>[
      ('user', Icons.person_outline, context.t('auth.accountTypeUser')),
      ('company', Icons.apartment_rounded, context.t('auth.accountTypeCompany')),
      ('tour_guide', Icons.badge_outlined, context.t('auth.accountTypeTourGuide')),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            context.t('auth.accountType'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _AccountTypeChip(
                  icon: options[i].$2,
                  label: options[i].$3,
                  selected: value == options[i].$1,
                  onTap: () => onChanged(options[i].$1),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _AccountTypeChip extends StatelessWidget {
  const _AccountTypeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
                )
              : null,
          color: selected ? null : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : AppColors.secondaryText,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.secondaryText,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isError
            ? AppColors.fuchsia.withValues(alpha: 0.12)
            : Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError
              ? AppColors.fuchsia.withValues(alpha: 0.4)
              : Colors.green.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            color: isError ? AppColors.fuchsia : Colors.greenAccent,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isError ? AppColors.fuchsia : Colors.greenAccent,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Social sign-in widgets
// ---------------------------------------------------------------------------

class _SocialDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            context.t('auth.orContinueWith'),
            style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}

class _SocialButtons extends StatelessWidget {
  const _SocialButtons({required this.onSuccess});

  final VoidCallback onSuccess;

  bool get _showApple => kIsWeb || Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Google button
        _SocialButton(
          onPressed: viewModel.isLoading
              ? null
              : () async {
                  final success = await viewModel.signInWithGoogle();
                  if (success) onSuccess();
                },
          icon: _googleIcon,
          label: context.t('auth.continueWithGoogle'),
        ),
        if (_showApple) ...[
          const SizedBox(height: 10),
          _SocialButton(
            onPressed: viewModel.isLoading
                ? null
                : () async {
                    final success = await viewModel.signInWithApple();
                    if (success) onSuccess();
                  },
            icon: const Icon(Icons.apple, color: Colors.white, size: 22),
            label: context.t('auth.continueWithApple'),
          ),
        ],
      ],
    );
  }

  Widget get _googleIcon => SvgPicture.asset(
        'assets/icons/google_logo.svg',
        width: 20,
        height: 20,
      );
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryText,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Paints the Google "G" logo using the official brand colors.
