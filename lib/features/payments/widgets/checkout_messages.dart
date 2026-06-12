import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

// ─────────────────────────────────────────────────────────────
// ApplePayUnavailableCard — note shown when Apple Pay is not configured
// ─────────────────────────────────────────────────────────────

/// Informational card shown on the Moyasar checkout view
/// (`MoyasarCheckoutView`) when the surface could show Apple Pay but the
/// Apple Pay merchant id is missing.
class ApplePayUnavailableCard extends StatelessWidget {
  const ApplePayUnavailableCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t('payment.applePay'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.t('payment.applePayUnavailable'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CheckoutMessage — tinted inline message banner (e.g. payment errors)
// ─────────────────────────────────────────────────────────────

/// Inline message banner used by the Moyasar checkout view
/// (`MoyasarCheckoutView`) to surface payment errors and status messages,
/// tinted with the given [color].
class CheckoutMessage extends StatelessWidget {
  const CheckoutMessage({
    super.key,
    required this.message,
    required this.color,
  });

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: TextStyle(color: color, height: 1.35)),
    );
  }
}
