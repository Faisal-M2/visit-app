import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/payments/view/payment_success_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

/// Shown when the user returns from a web card 3-D Secure redirect. It issues
/// the ticket (redeems the pending grant saved before the redirect) and then
/// shows the success/"thanks" screen — instead of silently dropping the user on
/// My Tickets with no confirmation while it loads in the background.
class PaymentProcessingView extends StatefulWidget {
  const PaymentProcessingView({super.key, required this.title});

  /// Event/destination name for the thanks message.
  final String title;

  @override
  State<PaymentProcessingView> createState() => _PaymentProcessingViewState();
}

class _PaymentProcessingViewState extends State<PaymentProcessingView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _process());
  }

  Future<void> _process() async {
    // Redeems the pending grant (idempotent verify) and loads the wallet.
    try {
      await context.read<TicketWalletViewModel>().refreshData(
        bypassDebounce: true,
      );
    } catch (_) {
      // The grant persists and will redeem on the next wallet load regardless.
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PaymentSuccessView(title: widget.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.fuchsia),
            const SizedBox(height: 20),
            Text(
              context.t('payment.processing'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
