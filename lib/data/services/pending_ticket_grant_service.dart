import 'package:visit_app/data/models/pending_ticket_grant.dart';
import 'package:visit_app/data/services/cache_service.dart';

/// Local store for [PendingTicketGrant]s — Moyasar payments that succeeded but
/// whose ticket still needs to be issued. Backed by the shared `app_cache` Hive
/// box (no separate box needed), keyed by payment id so retries are idempotent.
///
/// Drives the payment-recovery flow: writers add a grant when ticket creation
/// fails after payment; `TicketWalletViewModel` redeems pending grants whenever
/// the wallet loads (tab open, app resume, re-auth, post-payment).
class PendingTicketGrantService {
  PendingTicketGrantService._();

  static final PendingTicketGrantService instance =
      PendingTicketGrantService._();

  /// After this many failed redemption attempts, stop auto-retrying (the record
  /// is kept for manual/support reconciliation rather than hammering forever).
  static const int maxRedeemAttempts = 8;

  static const String _key = 'visit_pending_ticket_grants';

  // Booking context for an in-flight WEB card checkout, saved when checkout opens
  // so it survives Moyasar's full-page 3-D Secure redirect (which wipes app
  // state). On return, it's promoted to a real grant keyed by the payment id.
  static const String _webContextKey = 'visit_inflight_web_checkout';

  final CacheService _cache = CacheService.instance;

  Future<void> saveInFlightContext(Map<String, dynamic> context) =>
      _cache.saveData(_webContextKey, context);

  Map<String, dynamic>? readInFlightContext() => _cache.getData(_webContextKey);

  Future<void> clearInFlightContext() => _cache.clear(_webContextKey);

  /// After a web card 3-D Secure redirect returns with the payment id+status,
  /// turn the saved in-flight context into a real [PendingTicketGrant] (which the
  /// wallet then redeems idempotently). Clears the context either way. Returns
  /// true when a grant was created (paid/authorized + context present).
  Future<bool> promoteInFlightToGrant({
    required String paymentId,
    required String status,
  }) async {
    final paid = status == 'paid' || status == 'authorized';
    final ctx = readInFlightContext();
    if (!paid || ctx == null || paymentId.isEmpty) {
      await clearInFlightContext();
      return false;
    }

    final eventId = ctx['eventId'] as String?;
    final hasEvent = eventId != null && eventId.isNotEmpty;
    await save(
      PendingTicketGrant(
        paymentId: paymentId,
        destinationId: hasEvent ? '' : (ctx['destinationId'] as String? ?? ''),
        eventId: hasEvent ? eventId : null,
        paymentStatus: status,
        amountHalalas: (ctx['amountHalalas'] as num?)?.toInt() ?? 0,
        currencyCode: ctx['currencyCode'] as String? ?? 'SAR',
        providerPayload: {
          'channel': 'web_redirect',
          'id': paymentId,
          'status': status,
        },
        title: ctx['title'] as String? ?? '',
        imageUrl: ctx['imageUrl'] as String? ?? '',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    await clearInFlightContext();
    return true;
  }

  List<PendingTicketGrant> all() {
    final raw = _cache.getList(_key) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(PendingTicketGrant.fromJson)
        .whereType<PendingTicketGrant>()
        .toList();
  }

  /// Inserts or replaces the grant with the same [PendingTicketGrant.paymentId].
  Future<void> save(PendingTicketGrant grant) async {
    final grants = all();
    final index = grants.indexWhere((g) => g.paymentId == grant.paymentId);
    if (index >= 0) {
      grants[index] = grant;
    } else {
      grants.add(grant);
    }
    await _persist(grants);
  }

  Future<void> remove(String paymentId) async {
    final grants = all()..removeWhere((g) => g.paymentId == paymentId);
    await _persist(grants);
  }

  Future<void> _persist(List<PendingTicketGrant> grants) =>
      _cache.saveList(_key, grants.map((g) => g.toJson()).toList());
}
