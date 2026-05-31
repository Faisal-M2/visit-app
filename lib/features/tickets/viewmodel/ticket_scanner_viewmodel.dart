import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/ticket_scan_result.dart';
import 'package:visit_app/data/services/ticket_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class TicketScannerViewModel extends BaseViewModel {
  TicketScannerViewModel({
    TicketService? ticketService,
    VisitContentService? contentService,
    String initialLocale = 'en',
  }) : _ticketService = ticketService ?? TicketService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _locale = initialLocale;

  final TicketService _ticketService;
  final VisitContentService _contentService;

  String? _lastToken;
  DateTime? _lastScanTime;
  TicketScanResult? _lastResult;
  Map<String, String> _copy = {};
  String _locale;

  TicketScanResult? get lastResult => _lastResult;
  bool get isAuthenticated => _ticketService.isAuthenticated;

  String text(String key) => _copy[key] ?? '';

  Future<void> loadCopy({String? locale}) async {
    if (locale != null) _locale = locale;
    _copy = _contentService.getCachedCopy(locale: _locale);
    notifyListeners();

    try {
      _copy = await _contentService.getCopy(locale: _locale);
      notifyListeners();
    } catch (_) {
      // The scanner can still operate without remote copy.
    }
  }

  Future<void> setLocale(String locale) => loadCopy(locale: locale);

  Future<TicketScanResult?> scanToken(String token) async {
    final sanitizedToken = token.trim();
    if (sanitizedToken.isEmpty || _isDuplicateScan(sanitizedToken)) {
      return null;
    }

    _lastToken = sanitizedToken;
    _lastScanTime = DateTime.now();
    setLoading();

    try {
      final result = await _ticketService.scanTicketQr(sanitizedToken);
      _lastResult = result;
      setSuccess();
      return result;
    } catch (_) {
      setError(_message('ticket.verificationFailed'));
      return null;
    }
  }

  String messageFor(TicketScanResult result) {
    return text('ticket.status.${result.status}').isNotEmpty
        ? text('ticket.status.${result.status}')
        : result.status.replaceAll('_', ' ');
  }

  bool _isDuplicateScan(String token) {
    if (_lastToken != token || _lastScanTime == null) return false;
    return DateTime.now().difference(_lastScanTime!) <
        const Duration(seconds: 2);
  }

  String _message(String key) {
    final value = text(key);
    return value.isNotEmpty ? value : key;
  }
}
