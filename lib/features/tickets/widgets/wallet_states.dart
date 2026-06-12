import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';
import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/features/tickets/widgets/ticket_card.dart';

// ─────────────────────────────────────────────────────────────
// TicketCardsList — column of ticket cards that open the QR sheet
// ─────────────────────────────────────────────────────────────

/// Renders a [TicketCard] per ticket; tapping a card opens the QR bottom
/// sheet. Used by TicketWalletView and TicketWalletBody.
class TicketCardsList extends StatelessWidget {
  const TicketCardsList({
    super.key,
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
            child: TicketCard(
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

// ─────────────────────────────────────────────────────────────
// _showTicketQrSheet — bottom sheet rendering the ticket's QR code
// ─────────────────────────────────────────────────────────────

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
                              color: ticketStatusColor(ticket.status),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (ticket.validUntil != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '$validUntilLabel ${formatTicketDate(ticket.validUntil!)}',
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

// ─────────────────────────────────────────────────────────────
// _BrightnessBoost — max screen brightness while the QR sheet shows
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// WalletMessage — bordered informational message (e.g. empty wallet)
// ─────────────────────────────────────────────────────────────

/// Plain bordered message box shown when the wallet has no tickets.
/// Used by TicketWalletView and TicketWalletBody.
class WalletMessage extends StatelessWidget {
  const WalletMessage({super.key, required this.text});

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

// ─────────────────────────────────────────────────────────────
// TicketSkeleton — shimmer placeholder while tickets load
// ─────────────────────────────────────────────────────────────

/// Shimmer placeholder for the ticket list while content is loading.
/// Used by TicketWalletView and TicketWalletBody.
class TicketSkeleton extends StatelessWidget {
  const TicketSkeleton({super.key});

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
