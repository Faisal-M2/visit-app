import 'package:visit_app/data/models/event_capacity_status.dart';
import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/data/models/ticket_scan_result.dart';
import 'package:visit_app/data/services/cache_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';

class TicketService {
  TicketService._();

  static final TicketService instance = TicketService._();

  static const String _ticketsCacheKey = 'visit_mobile_tickets';
  static const String _ticketDisplayOverridesKey =
      'visit_ticket_display_overrides';
  static const String _visitImagesBase =
      'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/incoming';

  final SupabaseService _supabaseService = SupabaseService.instance;
  final CacheService _cache = CacheService.instance;

  bool get isAuthenticated => _supabaseService.isAuthenticated;

  Future<List<Ticket>> getMyTickets() async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_tickets')
        .select()
        .order('created_at', ascending: false);

    final ticketsJson = response
        .map((json) => Map<String, dynamic>.from(json))
        .toList();
    _applyTicketDisplayOverrides(ticketsJson);
    _applyHomePageTicketImages(ticketsJson);
    await _hydrateMissingTicketImages(ticketsJson);

    await _cache.saveList(_ticketsCacheKey, ticketsJson);
    return ticketsJson
        .map((json) => Ticket.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<Ticket> getCachedTickets() {
    final cached = _cache.getList(_ticketsCacheKey);
    if (cached == null) return [];
    final ticketsJson = cached
        .whereType<Map>()
        .map((json) => Map<String, dynamic>.from(json))
        .toList();
    _applyTicketDisplayOverrides(ticketsJson);
    _applyHomePageTicketImages(ticketsJson);
    return ticketsJson.map((json) => Ticket.fromJson(json)).toList();
  }

  Future<void> saveTicketDisplayOverride({
    required String ticketId,
    required String title,
    required String imageUrl,
  }) async {
    if (ticketId.trim().isEmpty) return;
    if (title.trim().isEmpty && imageUrl.trim().isEmpty) return;

    final overrides = _cache.getData(_ticketDisplayOverridesKey) ?? {};
    overrides[ticketId] = {'title': title.trim(), 'image_url': imageUrl.trim()};
    await _cache.saveData(_ticketDisplayOverridesKey, overrides);
  }

  void _applyTicketDisplayOverrides(List<Map<String, dynamic>> tickets) {
    final overrides = _cache.getData(_ticketDisplayOverridesKey);
    if (overrides == null || overrides.isEmpty) return;

    for (final ticket in tickets) {
      final ticketId = ticket['id'] as String?;
      final override = overrides[ticketId];
      if (override is! Map) continue;

      final title = override['title'] as String?;
      final imageUrl = override['image_url'] as String?;
      if (title?.trim().isNotEmpty == true) {
        ticket['title'] = title!.trim();
      }
      if (imageUrl?.trim().isNotEmpty == true) {
        ticket['image_url'] = imageUrl!.trim();
      }
    }
  }

  void _applyHomePageTicketImages(List<Map<String, dynamic>> tickets) {
    for (final ticket in tickets) {
      final imageUrl = _homePageImageForTicket(ticket);
      if (imageUrl != null) {
        ticket['image_url'] = imageUrl;
      }
    }
  }

  String? _homePageImageForTicket(Map<String, dynamic> ticket) {
    final destinationId = ticket['destination_id'] as String? ?? '';
    final title = (ticket['title'] as String? ?? '').toLowerCase();

    return switch (destinationId) {
      '33333333-3333-3333-3333-333333333333' when title.contains('khobar') =>
        '$_visitImagesBase/image-23.jpeg',
      '33333333-3333-3333-3333-333333333331'
          when title.contains('ahsa') || title.contains('oasis') =>
        '$_visitImagesBase/image-03.jpeg',
      _ when title.contains('khobar') => '$_visitImagesBase/image-23.jpeg',
      _ when title.contains('ahsa') || title.contains('oasis') =>
        '$_visitImagesBase/image-03.jpeg',
      _ => null,
    };
  }

  Future<String> createTicketForDestination(
    String destinationId, {
    String? title,
  }) async {
    await _supabaseService.ensureFreshSession();
    final response = await _supabaseService.requireClient().rpc(
      'create_ticket_for_destination',
      params: {
        'p_destination_id': destinationId,
        if (title?.trim().isNotEmpty == true) 'p_title': title!.trim(),
      },
    );
    return response as String;
  }

  Future<String> createTicketForEvent(String eventId, {String? title}) async {
    await _supabaseService.ensureFreshSession();
    final response = await _supabaseService.requireClient().rpc(
      'create_ticket_for_event',
      params: {
        'p_event_id': eventId,
        if (title?.trim().isNotEmpty == true) 'p_title': title!.trim(),
      },
    );
    return response as String;
  }

  /// Live capacity for an event (for "sold out" UI). Returns null on error or
  /// for events with no capacity row.
  Future<EventCapacityStatus?> getEventCapacityStatus(String eventId) async {
    try {
      final response = await _supabaseService.requireClient().rpc(
        'event_capacity_status',
        params: {'p_event_id': eventId},
      );
      final rows = response as List<dynamic>;
      if (rows.isEmpty) return null;
      return EventCapacityStatus.fromJson(
        Map<String, dynamic>.from(rows.first),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> refreshTicketQrToken(String ticketId) async {
    await _supabaseService.ensureFreshSession();
    final response = await _supabaseService.requireClient().rpc(
      'refresh_ticket_qr_token',
      params: {'p_ticket_id': ticketId},
    );
    return response as String;
  }

  Future<TicketScanResult> scanTicketQr(String token) async {
    await _supabaseService.ensureFreshSession();
    final response = await _supabaseService.requireClient().rpc(
      'scan_ticket_qr',
      params: {'p_token': token},
    );

    final rows = response as List<dynamic>;
    if (rows.isEmpty) {
      return const TicketScanResult(
        status: 'invalid_ticket',
        ticketId: null,
        title: '',
        ownerId: null,
        scannedAt: null,
      );
    }

    return TicketScanResult.fromJson(Map<String, dynamic>.from(rows.first));
  }

  Future<void> _hydrateMissingTicketImages(
    List<Map<String, dynamic>> tickets,
  ) async {
    final destinationIds = tickets
        .where(
          (ticket) =>
              (ticket['image_url'] as String?)?.trim().isEmpty != false &&
              (ticket['destination_id'] as String?)?.trim().isNotEmpty == true,
        )
        .map((ticket) => ticket['destination_id'] as String)
        .toSet()
        .toList();

    if (destinationIds.isEmpty) return;

    final imageMap = await _getDestinationImages(destinationIds);
    if (imageMap.isEmpty) return;

    for (final ticket in tickets) {
      final currentImageUrl = ticket['image_url'] as String?;
      if (currentImageUrl?.trim().isNotEmpty == true) continue;

      final destinationId = ticket['destination_id'] as String?;
      final imageUrl = imageMap[destinationId];
      if (imageUrl != null && imageUrl.trim().isNotEmpty) {
        ticket['image_url'] = imageUrl;
      }
    }
  }

  Future<Map<String, String>> _getDestinationImages(
    List<String> destinationIds,
  ) async {
    try {
      final response = await _supabaseService
          .requireClient()
          .from('mobile_destinations')
          .select('id, image_url')
          .inFilter('id', destinationIds)
          .eq('locale', 'en');

      return {
        for (final row in response)
          if ((row['id'] as String?)?.isNotEmpty == true &&
              (row['image_url'] as String?)?.trim().isNotEmpty == true)
            row['id'] as String: row['image_url'] as String,
      };
    } catch (_) {
      return _getDestinationImagesFromMediaAssets(destinationIds);
    }
  }

  Future<Map<String, String>> _getDestinationImagesFromMediaAssets(
    List<String> destinationIds,
  ) async {
    final response = await _supabaseService
        .requireClient()
        .from('media_assets')
        .select('entity_id, url, role, sort_order')
        .eq('entity_type', 'destination')
        .inFilter('entity_id', destinationIds)
        .inFilter('role', ['hero', 'primary', 'thumbnail'])
        .order('sort_order');

    final imagesByDestination = <String, String>{};
    for (final row in response) {
      final entityId = row['entity_id'] as String?;
      final url = row['url'] as String?;
      if (entityId == null || url == null || url.trim().isEmpty) continue;

      final role = row['role'] as String? ?? '';
      if (!imagesByDestination.containsKey(entityId) || role == 'hero') {
        imagesByDestination[entityId] = url;
      }
    }

    return imagesByDestination;
  }
}
