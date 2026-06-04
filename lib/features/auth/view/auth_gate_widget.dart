import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';

/// Drop-in widget that shows a friendly auth prompt when the user is a guest.
/// If [isAuthenticated] is true, renders [child] instead.
///
/// Usage:
/// ```dart
/// AuthGateWidget(
///   isAuthenticated: viewModel.isAuthenticated,
///   icon: Icons.favorite_rounded,
///   title: 'Save your favourites',
///   body: 'Create a free account to save destinations and access them across devices.',
///   child: FavoritesContent(),
/// )
/// ```
class AuthGateWidget extends StatelessWidget {
  const AuthGateWidget({
    super.key,
    required this.isAuthenticated,
    required this.child,
    this.icon = Icons.lock_outline_rounded,
    this.title,
    this.body,
  });

  final bool isAuthenticated;
  final Widget child;
  final IconData icon;
  final String? title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    if (isAuthenticated) return child;
    return _GuestPrompt(icon: icon, title: title, body: body);
  }
}

class _GuestPrompt extends StatelessWidget {
  const _GuestPrompt({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String? title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.fuchsia, AppColors.blue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 20),
            Text(
              title ?? context.t('auth.guestTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              body ?? context.t('auth.guestBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => AuthScreen.push(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.fuchsia,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  context.t('auth.signInCreate'),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.t('auth.freeMinute'),
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightweight inline banner (used inside list headers or card footers).
/// Shows a smaller "Sign in" prompt that blends with surrounding content.
class AuthInlineBanner extends StatelessWidget {
  const AuthInlineBanner({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AuthScreen.push(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.fuchsia.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.fuchsia,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message ?? context.t('auth.guestInline'),
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.arrow_back_ios_new_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: AppColors.fuchsia,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
