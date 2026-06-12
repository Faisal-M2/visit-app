import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

class PriceBadge extends StatelessWidget {
  const PriceBadge({
    super.key,
    required this.priceLabel,
    required this.oldPriceLabel,
  });

  final String priceLabel;
  final String oldPriceLabel;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final startingFrom = context.t('home.startingFrom');
    final price = priceLabel.replaceFirst(
      RegExp(
        r'^\s*(Starting from|' + RegExp.escape(startingFrom) + r')\s+',
        caseSensitive: false,
      ),
      '',
    );

    return ClipPath(
      clipper: _PriceBadgeClipper(isRtl: isRtl),
      child: Container(
        width: 96,
        height: 46,
        color: AppColors.fuchsia,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              startingFrom,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 7,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              price,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            if (oldPriceLabel.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                oldPriceLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriceBadgeClipper extends CustomClipper<Path> {
  const _PriceBadgeClipper({required bool isRtl}) : _isRtl = isRtl;

  final bool? _isRtl;
  bool get isRtl => _isRtl ?? false;

  @override
  Path getClip(Size size) {
    const curveDepth = 24.0;

    if (isRtl) {
      final curveStartX = size.width - curveDepth;
      return Path()
        ..moveTo(0, 0)
        ..lineTo(curveStartX, 0)
        ..quadraticBezierTo(
          size.width - 3,
          size.height * 0.28,
          size.width,
          size.height * 0.50,
        )
        ..quadraticBezierTo(
          size.width - 3,
          size.height * 0.72,
          curveStartX,
          size.height,
        )
        ..lineTo(0, size.height)
        ..close();
    }

    return Path()
      ..moveTo(curveDepth, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(curveDepth, size.height)
      ..quadraticBezierTo(3, size.height * 0.72, 0, size.height * 0.50)
      ..quadraticBezierTo(3, size.height * 0.28, curveDepth, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _PriceBadgeClipper oldClipper) =>
      oldClipper.isRtl != isRtl;
}

class HomeBadge extends StatelessWidget {
  const HomeBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class DateRangeBadge extends StatelessWidget {
  const DateRangeBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final dateTo = context.t('home.dateTo');
    final dates = _parseDateRange(label, dateTo);
    if (dates == null) return HomeBadge(label: label);

    return ClipPath(
      clipper: _DateRangeBadgeClipper(isRtl: isRtl),
      child: Container(
        width: 124,
        height: 44,
        color: AppColors.fuchsia,
        padding: EdgeInsetsDirectional.only(
          start: isRtl ? 0 : 2,
          end: isRtl ? 24 : 18,
        ),
        child: Row(
          children: [
            Expanded(
              child: _DateTile(
                day: dates.startDay,
                month: dates.startMonth,
                textAlign: isRtl ? TextAlign.right : TextAlign.center,
              ),
            ),
            SizedBox(
              width: 22,
              child: Text(
                dateTo,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
            ),
            Expanded(
              child: _DateTile(
                day: dates.endDay,
                month: dates.endMonth,
                textAlign: isRtl ? TextAlign.right : TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _DateRange? _parseDateRange(String value, String localizedSeparator) {
    final match = RegExp(
      r'^\s*(\d{1,2})\s+(.+?)\s+(?:to|' +
          RegExp.escape(localizedSeparator) +
          r')\s+(\d{1,2})\s+(.+?)\s*$',
      caseSensitive: false,
    ).firstMatch(value);
    if (match == null) return null;

    return _DateRange(
      startDay: match.group(1)!,
      startMonth: match.group(2)!,
      endDay: match.group(3)!,
      endMonth: match.group(4)!,
    );
  }
}

class _DateRangeBadgeClipper extends CustomClipper<Path> {
  const _DateRangeBadgeClipper({required bool isRtl}) : _isRtl = isRtl;

  final bool? _isRtl;
  bool get isRtl => _isRtl ?? false;

  @override
  Path getClip(Size size) {
    const curveDepth = 24.0;

    if (isRtl) {
      return Path()
        ..moveTo(size.width, 0)
        ..lineTo(curveDepth, 0)
        ..quadraticBezierTo(
          curveDepth - 3,
          size.height * 0.58,
          0,
          size.height * 0.72,
        )
        ..lineTo(0, size.height)
        ..lineTo(size.width, size.height)
        ..close();
    }

    final curveStartX = size.width - curveDepth;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(curveStartX, 0)
      ..quadraticBezierTo(
        curveStartX + 3,
        size.height * 0.58,
        size.width,
        size.height * 0.72,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _DateRangeBadgeClipper oldClipper) =>
      oldClipper.isRtl != isRtl;
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.day,
    required this.month,
    required this.textAlign,
  });

  final String day;
  final String month;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            maxLines: 1,
            textAlign: textAlign,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            month,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 7,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateRange {
  const _DateRange({
    required this.startDay,
    required this.startMonth,
    required this.endDay,
    required this.endMonth,
  });

  final String startDay;
  final String startMonth;
  final String endDay;
  final String endMonth;
}

class HomeTag extends StatelessWidget {
  const HomeTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.fuchsia.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.fuchsia,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
