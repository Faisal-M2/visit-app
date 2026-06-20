import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/visit_text_field.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/auth/widgets/auth_banner.dart';

// ─────────────────────────────────────────────────────────────
// OtpVerificationSheet — sign-up email confirmation (6-digit code)
// ─────────────────────────────────────────────────────────────

/// Modal bottom sheet that confirms a fresh sign-up by emailing a 6-digit
/// code. Shown by [AuthFormSheet] after sign-up; pops `true` once the code
/// is verified (the user is then signed in).
class OtpVerificationSheet extends StatefulWidget {
  const OtpVerificationSheet({super.key, required this.email});

  final String email;

  @override
  State<OtpVerificationSheet> createState() => _OtpVerificationSheetState();
}

class _OtpVerificationSheetState extends State<OtpVerificationSheet> {
  final _codeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// Seconds users must wait between code requests — matches Supabase's
  /// per-email OTP cooldown so the button can't fire a request that would
  /// just be rejected for rate-limiting.
  static const _resendCooldownSeconds = 60;

  Timer? _cooldownTimer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    // Clear any stale message from the preceding sign-up step.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().switchMode(AuthMode.signUp);
    });
    // A code was just sent during sign-up, so start locked.
    _startCooldown();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _secondsLeft = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _codeCtrl.dispose();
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
            Text(
              context.t('auth.verifyTitle'),
              style: TextStyle(
                fontFamily: fontFamily,
                color: AppColors.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.t(
                'auth.verifySubtitle',
                namedArgs: {'email': widget.email},
              ),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            VisitTextField(
              controller: _codeCtrl,
              label: context.t('auth.codeLabel'),
              icon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
              fillColor: AppColors.background,
              validator: (v) => (v == null || v.trim().length < 6)
                  ? context.t('auth.codeRequired')
                  : null,
            ),
            const SizedBox(height: 16),
            if (viewModel.hasError && viewModel.errorMessage != null)
              AuthBanner(text: viewModel.errorMessage!, isError: true),
            if (viewModel.successMessage != null)
              AuthBanner(text: viewModel.successMessage!, isError: false),
            FilledButton(
              onPressed: viewModel.isLoading ? null : _verify,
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
                      context.t('auth.verifyCta'),
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: (viewModel.isLoading || _secondsLeft > 0)
                  ? null
                  : _resend,
              child: Text(
                _secondsLeft > 0
                    ? context.t(
                        'auth.resendCodeIn',
                        namedArgs: {'seconds': '$_secondsLeft'},
                      )
                    : context.t('auth.resendCode'),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verify() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final success = await context.read<AuthViewModel>().verifyOtp(
      email: widget.email,
      token: _codeCtrl.text.trim(),
    );
    if (success && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _resend() async {
    final sent = await context.read<AuthViewModel>().resendOtp(widget.email);
    if (sent && mounted) _startCooldown();
  }
}
