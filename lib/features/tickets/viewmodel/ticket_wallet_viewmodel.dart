import 'dart:async';

import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/event_capacity_status.dart';
import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/data/services/auth_service.dart';
import 'package:visit_app/data/services/payment_service.dart';
import 'package:visit_app/data/services/pending_ticket_grant_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/data/services/ticket_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class TicketWalletViewModel extends BaseViewModel {
  TicketWalletViewModel({
    AuthService? authService,
    TicketService? ticketService,
    VisitContentService? contentService,
    PaymentService? paymentService,
    PendingTicketGrantService? pendingGrants,
    String initialLocale = 'en',
  }) : _authService = authService ?? AuthService.instance,
       _ticketService = ticketService ?? TicketService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _paymentService = paymentService ?? PaymentService.instance,
       _pendingGrants = pendingGrants ?? PendingTicketGrantService.instance,
       _locale = initialLocale {
    _subscribeToAuthChanges();
    loadContent();
  }

  final AuthService _authService;
  final TicketService _ticketService;
  final VisitContentService _contentService;
  final PaymentService _paymentService;
  final PendingTicketGrantService _pendingGrants;
  StreamSubscription<dynamic>? _authSub;

  static const Duration refreshDebounce = Duration(seconds: 2);

  List<Ticket> _tickets = [];
  Map<String, String> _copy = {};
  bool _isCreating = false;
  bool _isRefreshingQr = false;
  bool _requiresReauth = false;
  bool _lastBookingSoldOut = false;
  DateTime? _lastRefreshRequest;
  String _locale;

  List<Ticket> get tickets => _tickets;
  Map<String, String> get copy => _copy;
  bool get isAuthenticated => _ticketService.isAuthenticated;
  bool get isCreating => _isCreating;
  bool get isRefreshingQr => _isRefreshingQr;

  /// True when the last booking failed because the Supabase session is dead —
  /// the view should route the user to re-authenticate.
  bool get requiresReauth => _requiresReauth;

  /// True when the last event booking failed because the event is sold out.
  bool get lastBookingSoldOut => _lastBookingSoldOut;
  String get locale => _locale;

  Future<EventCapacityStatus?> eventCapacityStatus(String eventId) {
    return _ticketService.getEventCapacityStatus(eventId);
  }

  String text(String key) => _copy[key] ?? '';

  void _subscribeToAuthChanges() {
    try {
      _authSub = _authService.authStateChanges.listen((_) {
        _lastRefreshRequest = null;
        if (_ticketService.isAuthenticated) {
          unawaited(refreshData(bypassDebounce: true));
          return;
        }

        _tickets = [];
        notifyListeners();
      });
    } catch (_) {
      // Supabase is not always initialised in tests.
    }
  }

  Future<void> loadContent({
    bool force = false,
    bool bypassDebounce = false,
  }) async {
    if (isLoading) return;

    if (force && !bypassDebounce && _lastRefreshRequest != null) {
      final elapsed = DateTime.now().difference(_lastRefreshRequest!);
      if (elapsed < refreshDebounce) return;
    }
    if (force) _lastRefreshRequest = DateTime.now();

    if (!force) {
      _loadFromCache();
    }

    if (_tickets.isEmpty) {
      setLoading();
    }

    try {
      final copy = await _contentService.getCopy(locale: _locale);
      _copy = copy;

      if (_ticketService.isAuthenticated) {
        await _redeemPendingGrants();
        _tickets = await _ticketService.getMyTickets();
      } else {
        _tickets = [];
      }

      setSuccess();
    } catch (_) {
      if (_tickets.isEmpty) {
        setError(_message('ticket.unavailable'));
      }
    }
  }

  Future<void> refreshData({bool bypassDebounce = false}) =>
      loadContent(force: true, bypassDebounce: bypassDebounce);

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    _copy = {};
    _lastRefreshRequest = null;
    notifyListeners();
    await loadContent(force: true);
  }

  Future<void> createTicket() async {
    if (_isCreating || !_ticketService.isAuthenticated) return;

    _isCreating = true;
    notifyListeners();

    try {
      final destinations = await _contentService.getDestinations(
        locale: _locale,
      );
      if (destinations.isEmpty) {
        throw StateError('No destinations are available for tickets.');
      }
      await _createTicketForDestinationId(destinations.first.id);
    } catch (_) {
      setError(_message('ticket.creationFailed'));
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<bool> createTicketForDestination(
    String destinationId, {
    String? title,
    String? imageUrl,
  }) async {
    if (_isCreating || !_ticketService.isAuthenticated) return false;

    _isCreating = true;
    _requiresReauth = false;
    notifyListeners();

    try {
      await _createTicketForDestinationId(
        destinationId,
        title: title,
        imageUrl: imageUrl,
      );
      return true;
    } on SessionExpiredException {
      _requiresReauth = true;
      setError(_message('ticket.creationFailed'));
      return false;
    } catch (_) {
      setError(_message('ticket.creationFailed'));
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<bool> createTicketForEvent(
    String eventId, {
    String? title,
    String? imageUrl,
  }) async {
    if (_isCreating || !_ticketService.isAuthenticated) return false;

    _isCreating = true;
    _requiresReauth = false;
    _lastBookingSoldOut = false;
    notifyListeners();

    try {
      await _createTicketForEventId(eventId, title: title, imageUrl: imageUrl);
      return true;
    } on SessionExpiredException {
      _requiresReauth = true;
      setError(_message('ticket.creationFailed'));
      return false;
    } catch (e) {
      if (e.toString().contains('event_sold_out')) _lastBookingSoldOut = true;
      setError(_message('ticket.creationFailed'));
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<void> refreshQrToken(Ticket ticket) async {
    if (_isRefreshingQr || !_ticketService.isAuthenticated) return;

    _isRefreshingQr = true;
    notifyListeners();

    try {
      await _ticketService.refreshTicketQrToken(ticket.id);
      _tickets = await _ticketService.getMyTickets();
      setSuccess();
    } catch (_) {
      setError(_message('ticket.qrRefreshFailed'));
    } finally {
      _isRefreshingQr = false;
      notifyListeners();
    }
  }

  Future<void> saveTicketDisplayOverride({
    required String ticketId,
    required String title,
    required String imageUrl,
  }) async {
    await _ticketService.saveTicketDisplayOverride(
      ticketId: ticketId,
      title: title,
      imageUrl: imageUrl,
    );
  }

  void _loadFromCache() {
    try {
      final cachedTickets = _ticketService.getCachedTickets();
      final cachedCopy = _contentService.getCachedCopy(locale: _locale);

      if (cachedTickets.isNotEmpty) _tickets = cachedTickets;
      if (cachedCopy.isNotEmpty) _copy = cachedCopy;

      if (_tickets.isNotEmpty || _copy.isNotEmpty) {
        notifyListeners();
      }
    } catch (_) {
      // Ignore corrupted cache and allow the network fetch to repair it.
    }
  }

  /// Redeems any paid-but-unissued tickets the checkout flow saved when ticket
  /// creation failed after a successful payment. Each redemption is idempotent
  /// on the Moyasar payment id, so retrying never double-issues. This runs on
  /// every authenticated wallet load — the natural recovery point after a
  /// tab/app resume, a re-auth, or returning from checkout.
  Future<void> _redeemPendingGrants() async {
    if (!_ticketService.isAuthenticated) return;
    for (final grant in _pendingGrants.all()) {
      if (grant.attempts >= PendingTicketGrantService.maxRedeemAttempts) {
        continue;
      }
      try {
        final isEvent = grant.eventId != null && grant.eventId!.isNotEmpty;
        final ticketId = await _paymentService.createTicketAfterMoyasarPayment(
          destinationId: isEvent ? null : grant.destinationId,
          eventId: isEvent ? grant.eventId : null,
          paymentId: grant.paymentId,
          paymentStatus: grant.paymentStatus,
          amountHalalas: grant.amountHalalas,
          currencyCode: grant.currencyCode,
          providerPayload: grant.providerPayload,
        );
        await _ticketService.saveTicketDisplayOverride(
          ticketId: ticketId,
          title: grant.title,
          imageUrl: grant.imageUrl,
        );
        await _pendingGrants.remove(grant.paymentId);
      } on SessionExpiredException {
        // Can't redeem until the user re-authenticates; keep it and stop.
        break;
      } catch (_) {
        // Transient failure — bump the attempt count and try again next load.
        await _pendingGrants.save(grant.incrementAttempt());
      }
    }
  }

  Future<void> _createTicketForDestinationId(
    String destinationId, {
    String? title,
    String? imageUrl,
  }) async {
    final ticketId = await _ticketService.createTicketForDestination(
      destinationId,
      title: title,
    );
    await _ticketService.saveTicketDisplayOverride(
      ticketId: ticketId,
      title: title ?? '',
      imageUrl: imageUrl ?? '',
    );
    _tickets = await _ticketService.getMyTickets();
    setSuccess();
  }

  Future<void> _createTicketForEventId(
    String eventId, {
    String? title,
    String? imageUrl,
  }) async {
    final ticketId = await _ticketService.createTicketForEvent(
      eventId,
      title: title,
    );
    await _ticketService.saveTicketDisplayOverride(
      ticketId: ticketId,
      title: title ?? '',
      imageUrl: imageUrl ?? '',
    );
    _tickets = await _ticketService.getMyTickets();
    setSuccess();
  }

  String _message(String key) {
    final value = text(key);
    return value.isNotEmpty ? value : key;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
