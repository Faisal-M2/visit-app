import 'package:flutter/foundation.dart';
import 'package:moyasar/moyasar.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/data/services/payment_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class PaymentCheckoutViewModel extends BaseViewModel {
  PaymentCheckoutViewModel({
    required PaymentCheckoutArgs args,
    required TicketWalletViewModel ticketWalletViewModel,
    String initialLocale = 'en',
    PaymentService? paymentService,
    VisitContentService? contentService,
  }) : _args = args,
       _ticketWalletViewModel = ticketWalletViewModel,
       _paymentService = paymentService ?? PaymentService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _locale = initialLocale {
    loadCopy();
  }

  final PaymentCheckoutArgs _args;
  final TicketWalletViewModel _ticketWalletViewModel;
  final PaymentService _paymentService;
  final VisitContentService _contentService;

  Map<String, String> _copy = {};
  final String _locale;
  bool _isSubmitting = false;
  String? _successMessage;

  bool get isSubmitting => _isSubmitting;
  String? get successMessage => _successMessage;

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
      setLoading();
      final ticketId = await _paymentService.createTicketAfterMoyasarPayment(
        destinationId: _args.destination.id,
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
    } catch (_) {
      setError(_message('ticket.creationFailed'));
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

    try {
      setLoading();
      final ticketId = await _paymentService.createTicketAfterMoyasarPayment(
        destinationId: _args.destination.id,
        paymentId: paymentId,
        paymentStatus: status,
        amountHalalas: _args.amountHalalas,
        currencyCode: _args.currencyCode,
        providerPayload: {
          'id': paymentId,
          'status': status,
          'channel': 'web_apple_pay',
        },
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
    } catch (_) {
      setError(_message('ticket.creationFailed'));
      return false;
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
