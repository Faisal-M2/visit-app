/// Public entry point for the web-only Apple Pay form.
///
/// Apple Pay on the web is served through Moyasar's maintained payment form
/// (`moyasar.js`), embedded via an `HtmlElementView`. On non-web platforms the
/// stub is exported instead and renders nothing, so the native Moyasar
/// `ApplePay` widget keeps handling iOS.
library;

export 'web_apple_pay_form_stub.dart'
    if (dart.library.js_interop) 'web_apple_pay_form_web.dart';
