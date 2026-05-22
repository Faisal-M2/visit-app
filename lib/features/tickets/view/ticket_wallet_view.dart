import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/features/auth/view/auth_gate_widget.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class TicketWalletView extends StatefulWidget {
  const TicketWalletView({super.key});

  @override
  State<TicketWalletView> createState() => _TicketWalletViewState();
}

class _TicketWalletViewState extends State<TicketWalletView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(context.read<TicketWalletViewModel>().loadContent);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TicketWalletViewModel>();

    if (viewModel.hasError && viewModel.tickets.isEmpty) {
      return CustomErrorWidget(
        message:
            viewModel.errorMessage ??
            _fallbackText(viewModel.text('ticket.unavailable')),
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
                _WalletHeader(viewModel: viewModel),
                const SizedBox(height: 18),
                _WalletActions(viewModel: viewModel),
                const SizedBox(height: 22),
                if (viewModel.isLoading && viewModel.tickets.isEmpty)
                  const _TicketSkeleton()
                else if (!viewModel.isAuthenticated)
                  AuthGateWidget(
                    isAuthenticated: false,
                    icon: Icons.confirmation_number_outlined,
                    title: 'Your tickets live here',
                    body:
                        'Sign in to view your booked tickets, access QR codes, and manage your visits.',
                    child: const SizedBox.shrink(),
                  )
                else if (viewModel.tickets.isEmpty)
                  _WalletMessage(text: viewModel.text('ticket.empty'))
                else
                  ...viewModel.tickets.map(
                    (ticket) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _TicketCard(
                        ticket: ticket,
                        refreshLabel:
                            viewModel.text('ticket.refreshQr').isNotEmpty
                            ? viewModel.text('ticket.refreshQr')
                            : 'Refresh QR',
                        validUntilLabel:
                            viewModel.text('ticket.validUntil').isNotEmpty
                            ? viewModel.text('ticket.validUntil')
                            : 'Valid until',
                        onRefresh: () => viewModel.refreshQrToken(ticket),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _fallbackText(String value) =>
      value.isNotEmpty ? value : 'ticket.unavailable';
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
        _WalletActions(viewModel: viewModel),
        const SizedBox(height: 22),
        if (viewModel.isLoading && viewModel.tickets.isEmpty)
          const _TicketSkeleton()
        else if (!viewModel.isAuthenticated)
          AuthGateWidget(
            isAuthenticated: false,
            icon: Icons.confirmation_number_outlined,
            title: 'Your tickets live here',
            body:
                'Sign in to view your booked tickets, access QR codes, and manage your visits.',
            child: const SizedBox.shrink(),
          )
        else if (viewModel.tickets.isEmpty)
          _WalletMessage(text: viewModel.text('ticket.empty'))
        else
          ...viewModel.tickets.map(
            (ticket) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _TicketCard(
                ticket: ticket,
                refreshLabel: viewModel.text('ticket.refreshQr').isNotEmpty
                    ? viewModel.text('ticket.refreshQr')
                    : 'Refresh QR',
                validUntilLabel: viewModel.text('ticket.validUntil').isNotEmpty
                    ? viewModel.text('ticket.validUntil')
                    : 'Valid until',
                onRefresh: () => viewModel.refreshQrToken(ticket),
              ),
            ),
          ),
      ],
    );
  }
}

class _WalletHeader extends StatelessWidget {
  const _WalletHeader({required this.viewModel});

  final TicketWalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          viewModel.text('ticket.walletTitle').isNotEmpty
              ? viewModel.text('ticket.walletTitle')
              : 'Tickets',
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

class _WalletActions extends StatelessWidget {
  const _WalletActions({required this.viewModel});

  final TicketWalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed:
                viewModel.isAuthenticated &&
                    !viewModel.isCreating &&
                    viewModel.state != ViewState.loading
                ? viewModel.createTicket
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.fuchsia,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.border,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            icon: viewModel.isCreating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add_circle_outline, size: 20),
            label: Text(
              viewModel.text('ticket.createDemo').isNotEmpty
                  ? viewModel.text('ticket.createDemo')
                  : 'Create ticket',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: viewModel.isAuthenticated
                ? () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TicketScannerView(),
                    ),
                  )
                : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.blue,
              side: const BorderSide(color: AppColors.blue),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
            label: Text(
              viewModel.text('ticket.scan').isNotEmpty
                  ? viewModel.text('ticket.scan')
                  : 'Scan ticket',
            ),
          ),
        ),
      ],
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.refreshLabel,
    required this.validUntilLabel,
    required this.onRefresh,
  });

  final Ticket ticket;
  final String refreshLabel;
  final String validUntilLabel;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 138,
            width: double.infinity,
            child: ticket.imageUrl.isNotEmpty
                ? NetworkImageFill(url: ticket.imageUrl)
                : const ColoredBox(color: AppColors.elevatedSurface),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.primaryText,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ticket.status.toUpperCase(),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: _statusColor(ticket.status),
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      if (ticket.validUntil != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          '$validUntilLabel ${_formatDate(ticket.validUntil!)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextButton.icon(
                        onPressed: onRefresh,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.fuchsia,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(refreshLabel),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 118,
                  height: 118,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: QrImageView(
                    data: ticket.qrToken,
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    version: QrVersions.auto,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'active' => AppColors.blue,
      'redeemed' => AppColors.gold,
      'cancelled' || 'expired' => AppColors.fuchsia,
      _ => AppColors.secondaryText,
    };
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    return '$day/$month/$year';
  }
}

class _WalletMessage extends StatelessWidget {
  const _WalletMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text.isNotEmpty ? text : 'No tickets are available.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.secondaryText,
          height: 1.45,
        ),
      ),
    );
  }
}

class _TicketSkeleton extends StatelessWidget {
  const _TicketSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading(
      child: Column(
        children: [
          Skeleton(width: double.infinity, height: 310, radius: 8),
          SizedBox(height: 16),
          Skeleton(width: double.infinity, height: 310, radius: 8),
        ],
      ),
    );
  }
}
