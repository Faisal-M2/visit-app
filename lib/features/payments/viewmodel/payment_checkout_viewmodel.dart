import 'package:flutter/foundation.dart';
import 'package:moyasar/moyasar.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/data/models/pending_ticket_grant.dart';
import 'package:visit_app/data/services/payment_service.dart';
import 'package:visit_app/data/services/pending_ticket_grant_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class PaymentCheckoutViewModel extends BaseViewModel {
  PaymentCheckoutViewModel({
    required PaymentCheckoutArgs args,
    required TicketWalletViewModel ticketWalletViewModel,
    String initialLocale = 'en',
    PaymentService? paymentService,
    VisitContentService? contentService,
    PendingTicketGrantService? pendingGrants,
  }) : _args = args,
       _ticketWalletViewModel = ticketWalletViewModel,
       _paymentService = paymentService ?? PaymentService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _pendingGrants = pendingGrants ?? PendingTicketGrantService.instance,
       _locale = initialLocale {
    loadCopy();
    // On web, card 3-D Secure redirects the page away (wiping app state). Persist
    // the booking context now so the paid ticket can be recovered on return.
    if (kIsWeb) _saveInFlightWebContext();
  }

  void _saveInFlightWebContext() {
    _pendingGrants.saveInFlightContext({
      'eventId': _eventId,
      'destinationId': _eventId == null ? _args.destination.id : '',
      'amountHalalas': _args.amountHalalas,
      'currencyCode': _args.currencyCode,
      'title': _args.destination.title,
      'imageUrl': _args.destination.imageUrl,
    });
  }

  /// Clears the saved web checkout context after an in-page success (Apple Pay /
  /// non-3DS), so a later redirect-return doesn't re-issue.
  Future<void> clearInFlightWebContext() =>
      _pendingGrants.clearInFlightContext();

  final PaymentCheckoutArgs _args;
  final TicketWalletViewModel _ticketWalletViewModel;
  final PaymentService _paymentService;
  final VisitContentService _contentService;
  final PendingTicketGrantService _pendingGrants;

  Map<String, String> _copy = {};
  final String _locale;
  bool _isSubmitting = false;
  String? _successMessage;
  bool _requiresReauth = false;
  bool _ticketPending = false;

  bool get isSubmitting => _isSubmitting;
  String? get successMessage => _successMessage;

  /// True when the last failure was a dead Supabase session — the view should
  /// route the user to re-authenticate rather than just showing an error.
  bool get requiresReauth => _requiresReauth;

  /// True when the Moyasar payment succeeded but the ticket could not be issued
  /// yet — it was saved as a pending grant and will be redeemed when the wallet
  /// next loads. The view should reassure the user and send them to My Tickets.
  bool get ticketPending => _ticketPending;

  /// Non-empty event id when this checkout books an event (else null → the
  /// destination path is used, unchanged).
  String? get _eventId {
    final id = _args.eventId;
    return (id != null && id.isNotEmpty) ? id : null;
  }

  String text(String key) {
    final value = _copy[key]?.trim();
    if (value != null && value.isNotEmpty) return value;
    return '';
  }

  Future<void> loadCopy() async {
    _copy = _contentService.getCachedCopy(locale: _locale);
    notifyListeners();

    try {
      _copy = await _contentService.getCopy(locale: _locale);
      notifyListeners();
    } catch (_) {
      // Checkout still works with local fallback labels.
    }
  }

  void setSubmitting(bool value) {
    if (_isSubmitting == value) return;
    _isSubmitting = value;
    notifyListeners();
  }

  Future<bool> handlePaymentResult(dynamic result) async {
    _logPaymentResult(result);

    if (result is! PaymentResponse) {
      setError(_extractMessage(result));
      return false;
    }

    if (result.status != PaymentStatus.paid &&
        result.status != PaymentStatus.authorized) {
      if (result.status == PaymentStatus.failed) {
        setError(_buildFailureMessage(result));
      } else {
        setError('${_message('payment.status')}: ${result.status.name}');
      }
      return false;
    }

    try {
      _requiresReauth = false;
      _ticketPending = false;
      setLoading();
      final ticketId = await _paymentService.createTicketAfterMoyasarPayment(
        destinationId: _eventId == null ? _args.destination.id : null,
        eventId: _eventId,
        paymentId: result.id,
        paymentStatus: result.status.name,
        amountHalalas: _args.amountHalalas,
        currencyCode: _args.currencyCode,
        providerPayload: result.toJson(),
      );
      await _ticketWalletViewModel.saveTicketDisplayOverride(
        ticketId: ticketId,
        title: _args.destination.title,
        imageUrl: _args.destination.imageUrl,
      );
      await _ticketWalletViewModel.refreshData(bypassDebounce: true);
      _successMessage = _message('payment.success');
      setSuccess();
      return true;
    } on SessionExpiredException {
      // Payment went through but the session is dead. Persist it so it redeems
      // after the user signs back in, then prompt re-auth. No raw message here:
      // the View localizes it (the VM has no easy_localization context).
      await _savePendingGrant(result.id, result.status.name, result.toJson());
      _requiresReauth = true;
      setError();
      return false;
    } catch (_) {
      // Payment went through but ticket creation failed (network / Edge
      // Function). Persist it for idempotent redemption on the next wallet load
      // so a paid ticket is never lost.
      await _savePendingGrant(result.id, result.status.name, result.toJson());
      _ticketPending = true;
      setError();
      return false;
    }
  }

  /// Handles the result of the web Apple Pay form (Moyasar's `moyasar.js`),
  /// which reports a raw payment id + status rather than a [PaymentResponse].
  ///
  /// The ticket is only granted after the server re-verifies the payment with
  /// the secret key, exactly like the native and card flows.
  Future<bool> handleWebPaymentResult({
    required String paymentId,
    required String status,
  }) async {
    if (paymentId.isEmpty) {
      setError(_message('payment.failed'));
      return false;
    }

    if (status != PaymentStatus.paid.name &&
        status != PaymentStatus.authorized.name) {
      setError('${_message('payment.status')}: $status');
      return false;
    }

    final providerPayload = <String, dynamic>{
      'id': paymentId,
      'status': status,
      'channel': 'web_apple_pay',
    };

    try {
      _requiresReauth = false;
      _ticketPending = false;
      setLoading();
      final ticketId = await _paymentService.createTicketAfterMoyasarPayment(
        destinationId: _eventId == null ? _args.destination.id : null,
        eventId: _eventId,
        paymentId: paymentId,
        paymentStatus: status,
        amountHalalas: _args.amountHalalas,
        currencyCode: _args.currencyCode,
        providerPayload: providerPayload,
      );
      await _ticketWalletViewModel.saveTicketDisplayOverride(
        ticketId: ticketId,
        title: _args.destination.title,
        imageUrl: _args.destination.imageUrl,
      );
      await _ticketWalletViewModel.refreshData(bypassDebounce: true);
      _successMessage = _message('payment.success');
      setSuccess();
      return true;
    } on SessionExpiredException {
      // No raw message here — the View localizes and shows the re-auth prompt
      // (the VM has no easy_localization context). Setting a message would leak
      // the raw "errors.sessionExpired" key into the error banner.
      await _savePendingGrant(paymentId, status, providerPayload);
      _requiresReauth = true;
      setError();
      return false;
    } catch (_) {
      await _savePendingGrant(paymentId, status, providerPayload);
      _ticketPending = true;
      setError();
      return false;
    }
  }

  /// Persists a paid-but-unissued ticket so [TicketWalletViewModel] can redeem
  /// it later (idempotent on payment id). Best-effort — a storage failure must
  /// not mask the payment outcome already being shown to the user.
  Future<void> _savePendingGrant(
    String paymentId,
    String status,
    Map<String, dynamic> providerPayload,
  ) async {
    if (paymentId.isEmpty) return;
    try {
      await _pendingGrants.save(
        PendingTicketGrant(
          paymentId: paymentId,
          destinationId: _eventId == null ? _args.destination.id : '',
          eventId: _eventId,
          paymentStatus: status,
          amountHalalas: _args.amountHalalas,
          currencyCode: _args.currencyCode,
          providerPayload: providerPayload,
          title: _args.destination.title,
          imageUrl: _args.destination.imageUrl,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    } catch (_) {
      // Ignore — nothing more we can do client-side here.
    }
  }

  /// Surfaces a failure reported by the web Apple Pay form before any payment
  /// was created.
  void handleWebPaymentFailure(String message) {
    final trimmed = message.trim();
    setError(trimmed.isNotEmpty ? trimmed : _message('payment.failed'));
  }

  String _extractMessage(dynamic result) {
    // Only ever surface real String messages — never an object's toString
    // (which would show "Instance of 'Response'" etc. to the user).
    try {
      final dynamic sourceMessage = result?.source?.message;
      if (sourceMessage is String && sourceMessage.trim().isNotEmpty) {
        return sourceMessage.trim();
      }
    } catch (_) {}

    try {
      final dynamic message = result?.message;
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    } catch (_) {}

    return _message('payment.failed');
  }

  String? _extractReferenceNumber(PaymentResponse result) {
    try {
      final dynamic referenceNumber = result.source?.referenceNumber;
      final value = referenceNumber?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    } catch (_) {}
    return null;
  }

  String _buildFailureMessage(PaymentResponse result) {
    final baseMessage = _extractMessage(result);
    final referenceNumber = _extractReferenceNumber(result);
    final details = <String>[
      if (referenceNumber != null)
        _message(
          'payment.reference',
        ).replaceAll('{reference}', referenceNumber),
      _message('payment.paymentId').replaceAll('{id}', result.id),
    ];
    return '$baseMessage (${details.join(' | ')})';
  }

  String _message(String key) {
    final value = text(key);
    return value.isNotEmpty ? value : key;
  }

  void _logPaymentResult(dynamic result) {
    if (!kDebugMode) return;
    if (result is PaymentResponse) {
      debugPrint('Moyasar payment result: ${result.toJson()}');
      return;
    }
    debugPrint('Moyasar payment error: $result');
  }
}
