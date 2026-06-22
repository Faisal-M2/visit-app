import 'package:visit_app/core/constants/fallback_urls.dart';
import 'package:visit_app/core/utils/price_tags.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/data/services/home_content_repository.dart';
import 'package:visit_app/data/services/mock_home_content_repository.dart';
import 'package:visit_app/data/services/supabase_service.dart';

/// Loads the base home content from [fallback] (the bundled JSON), then
/// overlays the "What's New" and "Events for You" lists from the Supabase
/// `mobile_events` table. If Supabase is unavailable, the table is missing,
/// or it returns no rows, the JSON content is used unchanged — so the app
/// always renders something.
class SupabaseHomeContentRepository implements HomeContentRepository {
  const SupabaseHomeContentRepository({
    this.fallback = const MockHomeContentRepository(),
    SupabaseService? supabaseService,
  }) : _supabaseService = supabaseService;

  final HomeContentRepository fallback;
  final SupabaseService? _supabaseService;

  SupabaseService get _service => _supabaseService ?? SupabaseService.instance;

  @override
  Future<HomeContent> getHomeContent({String locale = 'en'}) async {
    final base = await fallback.getHomeContent(locale: locale);

    final client = _service.client;
    if (client == null) return base;

    try {
      final response =
          await client
                  .from('mobile_events')
                  .select()
                  .eq('locale', locale)
                  .order('sort_order')
              as List;

      if (response.isEmpty) return base;

      final whatsNew = <HomeEventCard>[];
      final eventsForYou = <HomeEventCard>[];
      for (final raw in response) {
        final row = Map<String, dynamic>.from(raw as Map);
        final card = _toEventCard(row);
        if (row['show_in_whats_new'] == true) whatsNew.add(card);
        if (row['show_in_events_for_you'] == true) eventsForYou.add(card);
      }

      if (whatsNew.isEmpty && eventsForYou.isEmpty) return base;

      return base.copyWith(
        whatsNew: whatsNew.isNotEmpty ? whatsNew : null,
        eventsForYou: eventsForYou.isNotEmpty ? eventsForYou : null,
      );
    } catch (_) {
      // Table missing / network error / RLS — keep the JSON content.
      return base;
    }
  }

  HomeEventCard _toEventCard(Map<String, dynamic> row) {
    final priceFrom = (row['price_from'] as num?)?.toDouble() ?? 0;
    final tags =
        (row['tags'] as List?)?.map((e) => e.toString()).toList() ??
        const <String>[];
    return HomeEventCard(
      id: row['slug'] as String? ?? '',
      eventId: row['id'] as String? ?? '',
      bookingMode: row['booking_mode'] as String? ?? 'ticket',
      soldOut: row['sold_out'] == true,
      capacity: (row['capacity'] as num?)?.toInt(),
      externalUrl:
          (row['external_url'] as String?) ??
          FallbackUrls.getUrl(row['slug'] as String? ?? ''),
      phone: row['phone'] as String?,
      address: row['address'] as String?,
      latitude: (row['latitude'] as num?)?.toDouble(),
      longitude: (row['longitude'] as num?)?.toDouble(),
      title: row['title'] as String? ?? '',
      dateLabel: row['date_label'] as String? ?? '',
      tags: tagsForPrice(tags, priceFrom),
      description: row['description'] as String? ?? '',
      imageUrl: row['image_url'] as String? ?? '',
      subtitle: row['subtitle'] as String? ?? '',
      priceLabel: row['price_label'] as String? ?? '',
      priceFrom: priceFrom,
      currencyCode: row['currency_code'] as String? ?? 'SAR',
      bookingDestinationSlug: row['booking_destination_slug'] as String? ?? '',
      durationLabel: row['duration_label'] as String?,
      arrivalTime: row['arrival_time'] as String?,
      ageRestriction: row['age_restriction'] as String?,
      parking: row['parking'] as String?,
      logoUrl: row['logo_url'] as String?,
    );
  }
}
