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
    PaymentService? paymentService,
    VisitContentService? contentService,
  }) : _args = args,
       _ticketWalletViewModel = ticketWalletViewModel,
       _paymentService = paymentService ?? PaymentService.instance,
       _contentService = contentService ?? VisitContentService.instance {
    loadCopy();
  }

  final PaymentCheckoutArgs _args;
  final TicketWalletViewModel _ticketWalletViewModel;
  final PaymentService _paymentService;
  final VisitContentService _contentService;

  Map<String, String> _copy = {};
  bool _isSubmitting = false;
  String? _successMessage;

  bool get isSubmitting => _isSubmitting;
  String? get successMessage => _successMessage;

  String text(String key) {
    final value = _copy[key]?.trim();
    if (value != null && value.isNotEmpty) return value;
    return _fallbackCopy[key] ?? '';
  }

  Future<void> loadCopy() async {
    _copy = _contentService.getCachedCopy();
    notifyListeners();

    try {
      _copy = await _contentService.getCopy();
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

  String _extractMessage(dynamic result) {
    try {
      final dynamic sourceMessage = result?.source?.message;
      if (sourceMessage != null && sourceMessage.toString().trim().isNotEmpty) {
        return sourceMessage.toString();
      }
    } catch (_) {}

    try {
      final dynamic message = result?.message;
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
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
      if (referenceNumber != null) 'Ref: $referenceNumber',
      'Payment ID: ${result.id}',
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

  static const Map<String, String> _fallbackCopy = {
    'payment.checkoutTitle': 'Checkout',
    'payment.secureTitle': 'Pay securely with Moyasar',
    'payment.amount': 'Amount',
    'payment.cardDetails': 'Card details',
    'payment.nameOnCard': 'Name on card',
    'payment.cardNumber': 'Card number',
    'payment.expiry': 'MM/YY',
    'payment.cvc': 'CVC',
    'payment.pay': 'Pay',
    'payment.keyMissing': 'Moyasar publishable key is not configured.',
    'payment.success': 'Payment completed successfully.',
    'payment.failed': 'Payment failed. Please try again.',
    'payment.status': 'Payment status',
    'payment.nameRequired': 'Name on card is required.',
    'payment.nameInvalid': 'Enter a valid name.',
    'payment.cardRequired': 'Card number is required.',
    'payment.cardInvalid': 'Enter a valid card number.',
    'payment.expiryInvalid': 'Use MM/YY format.',
    'payment.expiryDateInvalid': 'Enter a valid expiry date.',
    'payment.cardExpired': 'Card is expired.',
    'payment.cvcRequired': 'CVC is required.',
    'payment.cvcInvalid': 'Enter a valid CVC.',
    'ticket.creationFailed': 'Ticket could not be created. Please try again.',
  };
}
