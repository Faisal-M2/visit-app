import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';

/// Full-screen authentication page.
/// Pass [onGuestContinue] if the caller allows guest browsing.
/// Pass [isRequired] = true to hide the "Continue as Guest" option.
class AuthScreen extends StatefulWidget {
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

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Reset the global VM to a clean sign-in state each time this screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthViewModel>().switchMode(AuthMode.signIn);
      }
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use the global AuthViewModel so sign-in state is shared app-wide.
    final viewModel = context.watch<AuthViewModel>();
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Decorative gradient top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.fuchsia.withValues(alpha: 0.28),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Close / back button
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _close,
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      24,
                      0,
                      24,
                      24 + bottom,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          // Icon
                          Center(
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.fuchsia, AppColors.blue],
                                ),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(
                                Icons.travel_explore_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            widget.headline ?? context.t('auth.welcomeBack'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.subheadline ??
                                context.t('auth.defaultSubheadline'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 28),
                          // Tab bar
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: TabBar(
                              controller: _tabController,
                              labelColor: Colors.white,
                              unselectedLabelColor: AppColors.secondaryText,
                              indicator: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.fuchsia,
                                    Color(0xFFB0156E),
                                  ],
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
                          const SizedBox(height: 24),
                          if (viewModel.mode == AuthMode.signUp) ...[
                            _AuthField(
                              controller: _nameCtrl,
                              label: context.t('auth.fullName'),
                              icon: Icons.person_outline,
                            ),
                            const SizedBox(height: 14),
                          ],
                          _AuthField(
                            controller: _emailCtrl,
                            label: context.t('auth.email'),
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return context.t('auth.emailRequired');
                              }
                              if (!v.contains('@')) {
                                return context.t('auth.emailInvalid');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _AuthField(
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
                              if (v == null || v.isEmpty) {
                                return context.t('auth.passwordRequired');
                              }
                              if (viewModel.mode == AuthMode.signUp &&
                                  v.length < 6) {
                                return context.t('auth.passwordMinShort');
                              }
                              return null;
                            },
                          ),
                          if (viewModel.mode == AuthMode.signIn) ...[
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                onPressed: () =>
                                    _handleForgotPassword(context, viewModel),
                                child: Text(
                                  context.t('auth.forgotPassword'),
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ] else
                            const SizedBox(height: 14),
                          // Error / success banner
                          if (viewModel.hasError &&
                              viewModel.errorMessage != null)
                            _MessageBanner(
                              text: viewModel.errorMessage!,
                              isError: true,
                            ),
                          if (viewModel.successMessage != null)
                            _MessageBanner(
                              text: viewModel.successMessage!,
                              isError: false,
                            ),
                          const SizedBox(height: 4),
                          // Primary action
                          FilledButton(
                            onPressed: viewModel.isLoading
                                ? null
                                : () => _submit(context, viewModel),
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
                          // Guest mode
                          if (!widget.isRequired) ...[
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(color: AppColors.border),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    context.t('common.or'),
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(color: AppColors.border),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: () {
                                if (widget.onGuestContinue != null) {
                                  widget.onGuestContinue!();
                                } else {
                                  Navigator.of(context).pop(false);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.secondaryText,
                                side: const BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 17,
                                ),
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
                          const SizedBox(height: 24),
                          // Legal
                          Text(
                            context.t('auth.legal'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, AuthViewModel viewModel) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final navigator = Navigator.of(context);
    bool success;
    if (viewModel.mode == AuthMode.signIn) {
      success = await viewModel.signIn(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (success && mounted) navigator.pop(true);
    } else {
      success = await viewModel.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        displayName: _nameCtrl.text.trim().isNotEmpty
            ? _nameCtrl.text.trim()
            : null,
      );
      // After sign-up show success; auto-switch to sign in after email verify
      if (success && mounted) {
        _tabController.animateTo(0);
        viewModel.switchMode(AuthMode.signIn);
      }
    }
  }

  void _close() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
      return;
    }
    widget.onGuestContinue?.call();
  }

  Future<void> _handleForgotPassword(
    BuildContext context,
    AuthViewModel viewModel,
  ) async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t('auth.emailFirst'))));
      return;
    }
    await viewModel.resetPassword(email);
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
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
        fillColor: AppColors.surface,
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

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.text, required this.isError});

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
