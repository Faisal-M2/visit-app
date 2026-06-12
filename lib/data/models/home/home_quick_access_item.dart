import 'package:visit_app/data/models/home/home_event_card.dart';

/// A circular quick-access shortcut on Home, with the related events shown
/// when it's tapped.
class HomeQuickAccessItem {
  const HomeQuickAccessItem({
    required this.id,
    required this.label,
    required this.imageUrl,
    required this.relatedTitle,
    required this.relatedSummary,
    required this.relatedEvents,
  });

  final String id;
  final String label;
  final String imageUrl;
  final String relatedTitle;
  final String relatedSummary;
  final List<HomeEventCard> relatedEvents;
}
