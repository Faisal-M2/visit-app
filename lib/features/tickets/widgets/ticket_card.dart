import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/ticket.dart';

// ─────────────────────────────────────────────────────────────
// TicketCard — single ticket card with image, status, and QR button
// ─────────────────────────────────────────────────────────────

/// A wallet card for one [Ticket]: cover image with status badge, title,
/// validity row, and a "show QR" button. Used by the ticket cards list in
/// the ticket wallet (TicketWalletView / TicketWalletBody).
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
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
                          color: ticketStatusColor(ticket.status),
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
                              ? '$validUntilLabel ${formatTicketDate(ticket.validUntil!)}'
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

// ─────────────────────────────────────────────────────────────
// _TicketStatusBadge — pill badge showing the ticket status
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// Shared ticket helpers — status colour and date formatting
// ─────────────────────────────────────────────────────────────

/// Accent colour for a ticket status string (also used by the QR sheet).
Color ticketStatusColor(String status) {
  return switch (status) {
    'active' => AppColors.blue,
    'redeemed' => AppColors.gold,
    'cancelled' || 'expired' => AppColors.fuchsia,
    _ => AppColors.secondaryText,
  };
}

/// Formats a ticket validity date as dd/MM/yyyy in local time.
String formatTicketDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString();
  return '$day/$month/$year';
}
