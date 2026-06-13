import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';

/// Full-screen confirmation shown after a successful payment, replacing the
/// checkout screen. Gives a clear, user-paced success message + a single CTA to
/// the wallet — instead of a snackbar fired mid-navigation. The ticket was
/// already issued + the wallet refreshed before this screen appears, so the CTA
/// is instant.
class PaymentSuccessView extends StatelessWidget {
  const PaymentSuccessView({super.key, required this.title});

  /// The event/destination name to confirm what was booked.
  final String title;

  static const Color _success = Color(0xFF19A974);

  void _viewTicket(BuildContext context) {
    final mainTabs = context.read<MainTabsViewModel>();
    Navigator.of(context).popUntil((route) => route.isFirst);
    mainTabs.openRoute('tickets');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.7, end: 1),
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutBack,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: _success.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: _success,
                      size: 68,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  context.t('payment.successTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.t('payment.successBody'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                if (title.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _viewTicket(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      context.t('payment.viewTicket'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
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
}
