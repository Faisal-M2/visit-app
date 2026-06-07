import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';

/// Shows a modal bottom sheet with sign-in / sign-up tabs.
/// Returns `true` if the user successfully authenticated.
Future<bool?> showAuthBottomSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: const _AuthBottomSheet(),
    ),
  );
}

class _AuthBottomSheet extends StatefulWidget {
  const _AuthBottomSheet();

  @override
  State<_AuthBottomSheet> createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends State<_AuthBottomSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final vm = context.read<AuthViewModel>();
        vm.switchMode(
          _tabController.index == 0 ? AuthMode.signIn : AuthMode.signUp,
        );
        _formKey.currentState?.reset();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final bottomPadding = MediaQuery.viewInsetsOf(context).bottom;
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24 + bottomPadding),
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
            TabBar(
              controller: _tabController,
              labelColor: AppColors.fuchsia,
              unselectedLabelColor: AppColors.secondaryText,
              indicatorColor: AppColors.fuchsia,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
              tabs: [
                Tab(text: context.t('common.signIn')),
                Tab(text: context.t('common.signUp')),
              ],
            ),
            const SizedBox(height: 24),
            if (viewModel.mode == AuthMode.signUp) ...[
              _Field(
                controller: _nameController,
                label: context.t('auth.fullName'),
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 14),
            ],
            _Field(
              controller: _emailController,
              label: context.t('auth.email'),
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return context.t('auth.emailRequired');
                }
                if (!v.contains('@')) return context.t('auth.emailInvalid');
                return null;
              },
            ),
            const SizedBox(height: 14),
            _Field(
              controller: _passwordController,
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
                if (viewModel.mode == AuthMode.signUp && v.length < 6) {
                  return context.t('auth.passwordMin');
                }
                return null;
              },
            ),
            if (viewModel.mode == AuthMode.signIn) ...[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => _handleForgotPassword(viewModel),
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
            if (viewModel.hasError && viewModel.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  viewModel.errorMessage!,
                  style: const TextStyle(
                    color: AppColors.fuchsia,
                    fontSize: 13,
                  ),
                ),
              ),
            if (viewModel.successMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  viewModel.successMessage!,
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 13,
                  ),
                ),
              ),
            FilledButton(
              onPressed: viewModel.isLoading ? null : () => _submit(viewModel),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.fuchsia,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: viewModel.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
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
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(height: 14),
            _SocialDivider(),
            const SizedBox(height: 14),
            _SocialButtons(
              onSuccess: () {
                if (mounted) Navigator.of(context).pop(true);
              },
              viewModel: viewModel,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(AuthViewModel viewModel) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    bool success;
    if (viewModel.mode == AuthMode.signIn) {
      success = await viewModel.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      success = await viewModel.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        displayName: _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : null,
      );
    }
    if (success && viewModel.mode == AuthMode.signIn && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _handleForgotPassword(AuthViewModel viewModel) async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('auth.emailFirstSheet'))),
      );
      return;
    }
    await viewModel.resetPassword(email);
  }
}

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
  const _SocialButtons({required this.onSuccess, required this.viewModel});

  final VoidCallback onSuccess;
  final AuthViewModel viewModel;

  bool get _showApple => !kIsWeb && Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SocialButton(
          onPressed: viewModel.isLoading
              ? null
              : () async {
                  final success = await viewModel.signInWithGoogle();
                  if (success) onSuccess();
                },
          icon: SvgPicture.asset(
            'assets/icons/google_logo.svg',
            width: 20,
            height: 20,
          ),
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
