import 'package:web/web.dart' as web;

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

/// Reads `?id=&status=&message=` from the current web URL, if present.
WebPaymentReturn? readWebPaymentReturn() {
  final params = Uri.base.queryParameters;
  final id = params['id'];
  final status = params['status'];
  if (id == null || id.isEmpty || status == null || status.isEmpty) return null;
  return WebPaymentReturn(
    id: id,
    status: status,
    message: params['message'] ?? '',
  );
}

/// Strips the payment-return query params from the URL without reloading, so a
/// refresh doesn't re-trigger handling.
void clearWebPaymentReturnUrl() {
  final clean = '${web.window.location.origin}${web.window.location.pathname}';
  web.window.history.replaceState(null, '', clean);
}
