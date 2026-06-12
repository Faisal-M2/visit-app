import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

/// Title and summary text at the top of the ticket wallet.
/// Used by TicketWalletView.
class WalletHeader extends StatelessWidget {
  const WalletHeader({super.key, required this.viewModel});

  final TicketWalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          viewModel.text('ticket.walletTitle').isNotEmpty
              ? viewModel.text('ticket.walletTitle')
              : context.t('ticket.walletTitle'),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppColors.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          viewModel.text('ticket.walletSummary'),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.secondaryText,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
