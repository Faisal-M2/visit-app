import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

class BookingStickyBar extends StatelessWidget {
  const BookingStickyBar({
    super.key,
    required this.price,
    required this.fromLabel,
    required this.bookNowLabel,
    required this.onBookNow,
    this.isBooking = false,
    this.loading = false,
    this.soldOut = false,
    this.soldOutLabel = 'Sold out',
  });

  final String price;
  final String fromLabel;
  final String bookNowLabel;
  final VoidCallback onBookNow;
  final bool isBooking;

  /// True while availability is still being resolved — shows a spinner so the
  /// label doesn't flip from "Book now" to "Sold out" after the screen opens.
  final bool loading;

  /// When true the action is disabled and shows [soldOutLabel] (grayed out).
  final bool soldOut;
  final String soldOutLabel;

  @override
  Widget build(BuildContext context) {
    final showSpinner = isBooking || loading;
    final disabled = showSpinner || soldOut;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        decoration: BoxDecoration(
          color: AppColors.elevatedSurface.withValues(alpha: 0.96),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fromLabel,
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    price,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: disabled ? null : onBookNow,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: soldOut
                    ? AppColors.border
                    : AppColors.blue.withValues(alpha: 0.6),
                disabledForegroundColor: AppColors.secondaryText,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: showSpinner
                    ? const SizedBox(
                        key: ValueKey('booking'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        soldOut ? soldOutLabel : bookNowLabel,
                        key: const ValueKey('bookNow'),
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
    );
  }
}
