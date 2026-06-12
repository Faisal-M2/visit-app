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

  final CacheService _cache = CacheService.instance;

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
