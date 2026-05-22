import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/data/models/ticket_scan_result.dart';
import 'package:visit_app/data/services/cache_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';

class TicketService {
  TicketService._();

  static final TicketService instance = TicketService._();

  static const String _ticketsCacheKey = 'visit_mobile_tickets';

  final SupabaseService _supabaseService = SupabaseService.instance;
  final CacheService _cache = CacheService.instance;

  bool get isAuthenticated => _supabaseService.isAuthenticated;

  Future<List<Ticket>> getMyTickets() async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_tickets')
        .select()
        .order('created_at', ascending: false);

    await _cache.saveList(_ticketsCacheKey, response);
    return response
        .map((json) => Ticket.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<Ticket> getCachedTickets() {
    final cached = _cache.getList(_ticketsCacheKey);
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => Ticket.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<String> createTicketForDestination(String destinationId) async {
    final response = await _supabaseService.requireClient().rpc(
      'create_ticket_for_destination',
      params: {'p_destination_id': destinationId},
    );
    return response as String;
  }

  Future<String> refreshTicketQrToken(String ticketId) async {
    final response = await _supabaseService.requireClient().rpc(
      'refresh_ticket_qr_token',
      params: {'p_ticket_id': ticketId},
    );
    return response as String;
  }

  Future<TicketScanResult> scanTicketQr(String token) async {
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
}
