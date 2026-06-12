import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// SocialDivider — "or continue with" rule between the form and
// the social sign-in buttons.
// ─────────────────────────────────────────────────────────────
class SocialDivider extends StatelessWidget {
  const SocialDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            context.t('auth.orContinueWith'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SocialButtons — Google (and, on web/iOS, Apple) sign-in buttons.
// Reads [AuthViewModel] from context; [onSuccess] fires after a
// successful provider sign-in (callers pop their sheet/screen).
// ─────────────────────────────────────────────────────────────
class SocialButtons extends StatelessWidget {
  const SocialButtons({super.key, required this.onSuccess});

  final VoidCallback onSuccess;

  // Apple sign-in is only offered on web and iOS.
  bool get _showApple => kIsWeb || Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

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

// ─────────────────────────────────────────────────────────────
// _SocialButton — single outlined provider button (private; only
// used by SocialButtons).
// ─────────────────────────────────────────────────────────────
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
