import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/home/home_content.dart';

/// Partner / sponsor logos shown in the footer bar. Add more URLs here.
const List<String> _sponsorLogos = [
  'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/SPONSORS/sharqia-Devolpment.png',
];

class HomeFooterSection extends StatelessWidget {
  const HomeFooterSection({
    super.key,
    required this.footer,
    required this.selectedRating,
    required this.onRatingSelected,
    required this.onAddBusiness,
  });

  final HomeFooterContent footer;
  final String? selectedRating;
  final ValueChanged<String> onRatingSelected;
  final VoidCallback onAddBusiness;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            footer.poweredBy,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 64,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: _sponsorLogos.isEmpty
                ? Center(
                    child: Text(
                      footer.partnerLogosLabel,
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        for (final url in _sponsorLogos)
                          Expanded(
                            child: NetworkImageFill(
                              url: url,
                              fit: BoxFit.contain,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onAddBusiness,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          footer.addBusinessTitle,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                footer.addBusinessSubtitle,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Directionality.of(context) == TextDirection.rtl
                                  ? Icons.arrow_back_ios_new_rounded
                                  : Icons.arrow_forward_ios_rounded,
                              color: AppColors.secondaryText,
                              size: 13,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Brand floral ornament in a navy tile.
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.fuchsia,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SvgPicture.asset(
                      'assets/images/patterns/path6.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  footer.ratingTitle,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  footer.ratingSubtitle,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(5, (index) {
                    final starValue = (index + 1).toString();
                    final filled =
                        selectedRating != null &&
                        int.tryParse(selectedRating!) != null &&
                        index < int.parse(selectedRating!);
                    return GestureDetector(
                      onTap: () => onRatingSelected(starValue),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: filled ? AppColors.gold : AppColors.mutedText,
                          size: 36,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            footer.copyright,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            footer.appVersion,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            footer.privacyPolicy,
            style: const TextStyle(color: AppColors.fuchsia, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
