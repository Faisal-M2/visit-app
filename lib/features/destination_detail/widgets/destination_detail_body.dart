import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/features/destination_detail/widgets/action_pill_row.dart';
import 'package:visit_app/features/destination_detail/widgets/destination_add_to_trip_pill.dart';
import 'package:visit_app/features/destination_detail/widgets/destination_info_section.dart';
import 'package:visit_app/features/reviews/viewmodel/reviews_viewmodel.dart';
import 'package:visit_app/features/reviews/widgets/reviews_section.dart';

/// Scrollable content sliver below the hero header: action pills,
/// add-to-trip pill, description, info section, and reviews.
class DestinationDetailBody extends StatelessWidget {
  const DestinationDetailBody({
    super.key,
    required this.destinationId,
    required this.description,
    required this.gettingThereLabel,
    required this.visitWebsiteLabel,
    required this.onGettingThere,
    required this.onVisitWebsite,
    required this.inTrip,
    required this.onToggleTrip,
    required this.infoItems,
    required this.onInfoAction,
  });

  final String destinationId;
  final String description;
  final String gettingThereLabel;
  final String visitWebsiteLabel;
  final VoidCallback onGettingThere;
  final VoidCallback onVisitWebsite;
  final bool inTrip;
  final VoidCallback onToggleTrip;
  final List<DestinationInfoItem> infoItems;
  final void Function(DestinationInfoItem item) onInfoAction;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 132),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ActionPillRow(
              gettingThereLabel: gettingThereLabel,
              visitWebsiteLabel: visitWebsiteLabel,
              onGettingThere: onGettingThere,
              onVisitWebsite: onVisitWebsite,
            ),
            const SizedBox(height: 10),
            DestinationAddToTripPill(inTrip: inTrip, onTap: onToggleTrip),
            const SizedBox(height: 16),
            Text(
              description,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 28),
            DestinationInfoSection(items: infoItems, onAction: onInfoAction),
            const SizedBox(height: 28),
            ChangeNotifierProvider<ReviewsViewModel>(
              create: (_) => ReviewsViewModel(destinationId: destinationId),
              child: const ReviewsSection(),
            ),
          ],
        ),
      ),
    );
  }
}
