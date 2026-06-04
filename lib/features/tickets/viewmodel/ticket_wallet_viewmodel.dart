import 'dart:async';

import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/ticket.dart';
import 'package:visit_app/data/services/auth_service.dart';
import 'package:visit_app/data/services/ticket_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class TicketWalletViewModel extends BaseViewModel {
  TicketWalletViewModel({
    AuthService? authService,
    TicketService? ticketService,
    VisitContentService? contentService,
    String initialLocale = 'en',
  }) : _authService = authService ?? AuthService.instance,
       _ticketService = ticketService ?? TicketService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _locale = initialLocale {
    _subscribeToAuthChanges();
    loadContent();
  }

  final AuthService _authService;
  final TicketService _ticketService;
  final VisitContentService _contentService;
  StreamSubscription<dynamic>? _authSub;

  static const Duration refreshDebounce = Duration(seconds: 2);

  List<Ticket> _tickets = [];
  Map<String, String> _copy = {};
  bool _isCreating = false;
  bool _isRefreshingQr = false;
  DateTime? _lastRefreshRequest;
  String _locale;

  List<Ticket> get tickets => _tickets;
  Map<String, String> get copy => _copy;
  bool get isAuthenticated => _ticketService.isAuthenticated;
  bool get isCreating => _isCreating;
  bool get isRefreshingQr => _isRefreshingQr;
  String get locale => _locale;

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
    notifyListeners();

    try {
      await _createTicketForDestinationId(
        destinationId,
        title: title,
        imageUrl: imageUrl,
      );
      return true;
    } catch (_) {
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
