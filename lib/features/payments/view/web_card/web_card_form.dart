/// Public entry point for the web-only Moyasar credit-card form.
///
/// On web, card payments (including 3-D Secure) must go through Moyasar's
/// `moyasar.js` form — the native `webview_flutter` 3DS flow has no web
/// implementation and banks block 3DS inside iframes. This is separate from the
/// Apple Pay web form so that flow stays untouched. The stub renders nothing on
/// native platforms (the native Moyasar card form handles those).
library;

export 'web_card_form_stub.dart'
    if (dart.library.js_interop) 'web_card_form_web.dart';
