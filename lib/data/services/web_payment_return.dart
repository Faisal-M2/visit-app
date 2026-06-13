/// Reads (and clears) the Moyasar payment-return parameters that `moyasar.js`
/// appends to `callback_url` after a web card payment / 3-D Secure redirect:
/// `?id=...&status=...&message=...`. No-op on non-web platforms.
library;

export 'web_payment_return_stub.dart'
    if (dart.library.js_interop) 'web_payment_return_web.dart';
