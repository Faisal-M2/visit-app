import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/features/auth/view/auth_gate_widget.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/tickets/widgets/wallet_header.dart';
import 'package:visit_app/features/tickets/widgets/wallet_states.dart';

class TicketWalletView extends StatefulWidget {
  const TicketWalletView({super.key});

  @override
  State<TicketWalletView> createState() => _TicketWalletViewState();
}

class _TicketWalletViewState extends State<TicketWalletView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<TicketWalletViewModel>().refreshData(bypassDebounce: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TicketWalletViewModel>();

    if (viewModel.hasError && viewModel.tickets.isEmpty) {
      return CustomErrorWidget(
        message: viewModel.errorMessage?.isNotEmpty == true
            ? viewModel.errorMessage!
            : context.t('ticket.unavailable'),
        onRetry: viewModel.loadContent,
      );
    }

    return RefreshIndicator(
      color: AppColors.fuchsia,
      backgroundColor: AppColors.surface,
      onRefresh: viewModel.refreshData,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                WalletHeader(viewModel: viewModel),
                const SizedBox(height: 22),
                if (viewModel.isLoading && viewModel.tickets.isEmpty)
                  const TicketSkeleton()
                else if (!viewModel.isAuthenticated)
                  AuthGateWidget(
                    isAuthenticated: false,
                    icon: Icons.confirmation_number_outlined,
                    title: context.t('ticket.guestTitle'),
                    body: context.t('ticket.guestBody'),
                    child: const SizedBox.shrink(),
                  )
                else if (viewModel.tickets.isEmpty)
                  WalletMessage(text: viewModel.text('ticket.empty'))
                else
                  TicketCardsList(
                    tickets: viewModel.tickets,
                    refreshLabel: viewModel.text('ticket.refreshQr').isNotEmpty
                        ? viewModel.text('ticket.refreshQr')
                        : context.t('ticket.refreshQr'),
                    validUntilLabel:
                        viewModel.text('ticket.validUntil').isNotEmpty
                        ? viewModel.text('ticket.validUntil')
                        : context.t('ticket.validUntil'),
                    onRefresh: viewModel.refreshQrToken,
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Embeddable ticket section — actions + ticket cards, no own scroll view.
/// Suitable for nesting inside another scroll view (e.g. the Profile page).
class TicketWalletBody extends StatefulWidget {
  const TicketWalletBody({super.key});

  @override
  State<TicketWalletBody> createState() => _TicketWalletBodyState();
}

class _TicketWalletBodyState extends State<TicketWalletBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(context.read<TicketWalletViewModel>().loadContent);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TicketWalletViewModel>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (viewModel.isLoading && viewModel.tickets.isEmpty)
          const TicketSkeleton()
        else if (!viewModel.isAuthenticated)
          AuthGateWidget(
            isAuthenticated: false,
            icon: Icons.confirmation_number_outlined,
            title: context.t('ticket.guestTitle'),
            body: context.t('ticket.guestBody'),
            child: const SizedBox.shrink(),
          )
        else if (viewModel.tickets.isEmpty)
          WalletMessage(text: viewModel.text('ticket.empty'))
        else
          TicketCardsList(
            tickets: viewModel.tickets,
            refreshLabel: viewModel.text('ticket.refreshQr').isNotEmpty
                ? viewModel.text('ticket.refreshQr')
                : context.t('ticket.refreshQr'),
            validUntilLabel: viewModel.text('ticket.validUntil').isNotEmpty
                ? viewModel.text('ticket.validUntil')
                : context.t('ticket.validUntil'),
            onRefresh: viewModel.refreshQrToken,
          ),
      ],
    );
  }
}
