import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/custom_error_widget.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/features/auth/view/auth_gate_widget.dart';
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
                _WalletHeader(viewModel: viewModel),
                const SizedBox(height: 22),
                if (viewModel.isLoading && viewModel.tickets.isEmpty)
                  const _TicketSkeleton()
                else if (!viewModel.isAuthenticated)
                  AuthGateWidget(
                    isAuthenticated: false,
                    icon: Icons.confirmation_number_outlined,
                    title: context.t('ticket.guestTitle'),
                    body: context.t('ticket.guestBody'),
                    child: const SizedBox.shrink(),
                  )
                else if (viewModel.tickets.isEmpty)
                  _WalletMessage(text: viewModel.text('ticket.empty'))
                else
                  _TicketCardsList(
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
          const _TicketSkeleton()
        else if (!viewModel.isAuthenticated)
          AuthGateWidget(
            isAuthenticated: false,
            icon: Icons.confirmation_number_outlined,
            title: context.t('ticket.guestTitle'),
            body: context.t('ticket.guestBody'),
            child: const SizedBox.shrink(),
          )
        else if (viewModel.tickets.isEmpty)
          _WalletMessage(text: viewModel.text('ticket.empty'))
        else
          _TicketCardsList(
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

class _TicketCardsList extends StatelessWidget {
  const _TicketCardsList({
    required this.tickets,
    required this.refreshLabel,
    required this.validUntilLabel,
    required this.onRefresh,
  });

  final List<Ticket> tickets;
  final String refreshLabel;
  final String validUntilLabel;
  final ValueChanged<Ticket> onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final ticket in tickets)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _TicketCard(
              ticket: ticket,
              validUntilLabel: validUntilLabel,
              onTap: () => _showTicketQrSheet(
                context,
                ticket: ticket,
                refreshLabel: refreshLabel,
                validUntilLabel: validUntilLabel,
                onRefresh: () => onRefresh(ticket),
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
    required this.validUntilLabel,
    required this.onTap,
  });

  final Ticket ticket;
  final String validUntilLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: SizedBox(
                width: double.infinity,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ticket.imageUrl.isNotEmpty
                          ? NetworkImageFill(url: ticket.imageUrl)
                          : const ColoredBox(color: AppColors.elevatedSurface),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x00000000),
                              Color(0x11000000),
                              Color(0xAA000000),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: Directionality.of(context) == TextDirection.rtl
                            ? null
                            : 12,
                        right: Directionality.of(context) == TextDirection.rtl
                            ? 12
                            : null,
                        bottom: 12,
                        child: _TicketStatusBadge(
                          label: context.t('ticket.status.${ticket.status}'),
                          color: _statusColor(ticket.status),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          ticket.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.confirmation_number_outlined,
                        color: AppColors.fuchsia,
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: AppColors.border.withValues(alpha: 0.7)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        color: AppColors.mutedText,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ticket.validUntil != null
                              ? '$validUntilLabel ${_formatDate(ticket.validUntil!)}'
                              : context.t('ticket.ready'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.fuchsia.withValues(
                          alpha: 0.92,
                        ),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                      label: Text(
                        context.t('ticket.showQr'),
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketStatusBadge extends StatelessWidget {
  const _TicketStatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ),
    );
  }
}

void _showTicketQrSheet(
  BuildContext context, {
  required Ticket ticket,
  required String refreshLabel,
  required String validUntilLabel,
  required VoidCallback onRefresh,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return _BrightnessBoost(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppColors.primaryText,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.t('ticket.status.${ticket.status}'),
                            style: TextStyle(
                              color: _statusColor(ticket.status),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (ticket.validUntil != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '$validUntilLabel ${_formatDate(ticket.validUntil!)}',
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.primaryText,
                      tooltip: context.t('common.close'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 236,
                    height: 236,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // Fuchsia frame around a high-contrast black-on-white QR so
                      // scanners read it reliably (white-on-colour does not scan).
                      color: AppColors.fuchsia,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          QrImageView(
                            data: ticket.qrToken,
                            backgroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            version: QrVersions.auto,
                            errorCorrectionLevel: QrErrorCorrectLevel.H,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.black,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black,
                            ),
                          ),
                          // Logo badge in the middle of the QR.
                          Container(
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(11),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              'assets/logos/512-visitlogo-transparent.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      onRefresh();
                      Navigator.of(sheetContext).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.fuchsia,
                      side: const BorderSide(color: AppColors.fuchsia),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(refreshLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Forces the screen to maximum brightness while its [child] is on screen
/// (the ticket QR sheet) so scanners can read the code, then restores the
/// previous brightness when the sheet is dismissed.
class _BrightnessBoost extends StatefulWidget {
  const _BrightnessBoost({required this.child});

  final Widget child;

  @override
  State<_BrightnessBoost> createState() => _BrightnessBoostState();
}

class _BrightnessBoostState extends State<_BrightnessBoost> {
  @override
  void initState() {
    super.initState();
    _boost();
  }

  Future<void> _boost() async {
    try {
      await ScreenBrightness().setApplicationScreenBrightness(1.0);
    } catch (_) {
      // Best-effort — some platforms/devices don't allow brightness control.
    }
  }

  @override
  void dispose() {
    // Restore the previous (system) brightness when the QR sheet closes.
    ScreenBrightness().resetApplicationScreenBrightness().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
        text.isNotEmpty ? text : context.t('ticket.empty'),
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
