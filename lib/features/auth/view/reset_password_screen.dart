import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/visit_text_field.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';

import '../../main_tabs/view/main_tabs_view.dart';
import '../utils/PasswordRules.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ResetPasswordView(
      newPasswordController: _newPasswordController,
      confirmPasswordController: _confirmPasswordController,
      formKey: _formKey,
    );
  }
}

class _ResetPasswordView extends StatelessWidget {
  const _ResetPasswordView({
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.formKey,
  });

  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: const BackButton(color: AppColors.secondaryText),
        title: Text(
          context.t('auth.resetPassword'),
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: AppColors.primaryText,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.t('auth.resetPasswordSubtitle'),
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 14,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 28),

                // ── New password ──────────────────────────────────────
                VisitTextField(
                  controller: newPasswordController,
                  label: context.t('auth.newPassword'),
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
                    final failureKey = PasswordRules.firstFailure(
                      v,
                      email: viewModel.currentUserEmail,
                    );
                    if (failureKey != null) return context.t(failureKey);
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // ── Confirm password ──────────────────────────────────
                VisitTextField(
                  controller: confirmPasswordController,
                  label: context.t('auth.confirmPassword'),
                  icon: Icons.lock_outline,
                  obscureText: viewModel.obscureConfirmedPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      viewModel.obscureConfirmedPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.secondaryText,
                      size: 20,
                    ),
                    onPressed: viewModel.toggleConfirmedPasswordVisibility,
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return context.t('auth.passwordRequired');
                    }
                    if (v != newPasswordController.text) {
                      return context.t('auth.passwordsDoNotMatch');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // ── Inline error / success ────────────────────────────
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

                // ── Submit button ─────────────────────────────────────
                FilledButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : () => _submit(context, viewModel),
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
                    context.t('auth.updatePassword'),
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, AuthViewModel viewModel) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final success = await viewModel.updatePassword(
      newPasswordController.text.trim(),
    );

    if (success && context.mounted) {
      // Navigate away — adjust route to fit your router setup
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainTabsView(),
          transitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
            (_) => false,
      );    }
  }
}