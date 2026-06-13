/// Moyasar payment-return params appended to the callback URL.
class WebPaymentReturn {
  const WebPaymentReturn({
    required this.id,
    required this.status,
    required this.message,
  });

  final String id;
  final String status;
  final String message;
}

/// Non-web: never a payment return.
WebPaymentReturn? readWebPaymentReturn() => null;

/// Non-web: nothing to clean.
void clearWebPaymentReturnUrl() {}
