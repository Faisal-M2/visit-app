import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Binding to the global `Moyasar` object provided by `moyasar.js`
/// (loaded via the CDN tags in `web/index.html`).
@JS('Moyasar')
external _MoyasarApi get _moyasarApi;

extension type _MoyasarApi._(JSObject _) implements JSObject {
  external void init(JSObject config);
}

/// Monotonic id so every mounted form gets a unique platform-view type.
int _factoryCounter = 0;

/// Renders Apple Pay on the web through Moyasar's maintained payment form.
///
/// The form is a real DOM widget embedded via [HtmlElementView]; its Apple Pay
/// button is a genuine DOM button, which satisfies Apple's "must start from a
/// user gesture" rule that breaks hand-rolled Flutter-drawn buttons.
///
/// Only the publishable key is used here. The payment is still re-verified
/// server-side (Supabase Edge Function with the secret key) before any ticket
/// is granted, so this adds no new trust in the client.
class WebApplePayForm extends StatefulWidget {
  const WebApplePayForm({
    super.key,
    required this.amountHalalas,
    required this.currencyCode,
    required this.description,
    required this.publishableApiKey,
    required this.merchantLabel,
    required this.country,
    required this.validateMerchantUrl,
    required this.metadata,
    required this.onCompleted,
    required this.onFailure,
  });

  final int amountHalalas;
  final String currencyCode;
  final String description;
  final String publishableApiKey;
  final String merchantLabel;
  final String country;
  final String validateMerchantUrl;
  final Map<String, dynamic> metadata;

  /// Fired when Moyasar has created the payment. `status` is Moyasar's payment
  /// status (`paid`, `authorized`, `failed`, ...).
  final void Function(String paymentId, String status) onCompleted;

  /// Fired when the form reports a failure before a payment is created.
  final void Function(String message) onFailure;

  @override
  State<WebApplePayForm> createState() => _WebApplePayFormState();
}

class _WebApplePayFormState extends State<WebApplePayForm> {
  late final String _viewType;
  bool _applePayAvailable = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'moyasar-applepay-${_factoryCounter++}';
    _applePayAvailable = _deviceSupportsApplePay();
    if (!_applePayAvailable) return;

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final element = web.document.createElement('div') as web.HTMLDivElement
        ..className = 'mysr-form'
        ..id = _viewType;
      element.style.setProperty('width', '100%');
      // Defer until Flutter has attached the element to the document, so the
      // form (and Apple Pay session) initialises against a live node.
      Future<void>.delayed(Duration.zero, () => _initMoyasar(element));
      return element;
    });
  }

  /// Synchronous, cheap check for whether the browser/device can offer Apple
  /// Pay at all. Avoids leaving an empty gap on Chrome/Android.
  bool _deviceSupportsApplePay() {
    try {
      final session = web.window.getProperty('ApplePaySession'.toJS);
      if (session == null) return false;
      final canMake = (session as JSObject).callMethod('canMakePayments'.toJS);
      return (canMake as JSBoolean?)?.toDart ?? false;
    } catch (_) {
      return false;
    }
  }

  void _initMoyasar(web.HTMLElement element) {
    if (_initialized) return;
    _initialized = true;

    if (!web.window.has('Moyasar')) {
      widget.onFailure(
        'Apple Pay is unavailable: payment library failed to load.',
      );
      return;
    }

    final applePay = JSObject()
      ..setProperty('country'.toJS, widget.country.toJS)
      ..setProperty('label'.toJS, widget.merchantLabel.toJS)
      ..setProperty(
        'validate_merchant_url'.toJS,
        widget.validateMerchantUrl.toJS,
      );

    final config = JSObject()
      ..setProperty('element'.toJS, element)
      ..setProperty('amount'.toJS, widget.amountHalalas.toJS)
      ..setProperty('currency'.toJS, widget.currencyCode.toJS)
      ..setProperty('description'.toJS, widget.description.toJS)
      ..setProperty('publishable_api_key'.toJS, widget.publishableApiKey.toJS)
      ..setProperty('callback_url'.toJS, web.window.location.origin.toJS)
      ..setProperty('methods'.toJS, <JSAny>['applepay'.toJS].toJS)
      ..setProperty('apple_pay'.toJS, applePay)
      ..setProperty('metadata'.toJS, widget.metadata.jsify() ?? JSObject())
      ..setProperty('on_completed'.toJS, _onCompleted.toJS)
      ..setProperty('on_failure'.toJS, _onFailure.toJS);

    try {
      _moyasarApi.init(config);
    } catch (error) {
      widget.onFailure('Apple Pay could not start: $error');
    }
  }

  void _onCompleted(JSObject payment) {
    widget.onCompleted(
      _readString(payment, 'id'),
      _readString(payment, 'status'),
    );
  }

  void _onFailure(JSAny message) {
    widget.onFailure(_describeFailure(message));
  }

  /// Extracts a readable reason from whatever moyasar.js hands to `on_failure`
  /// (a string, an Error-like object, or an opaque JS object) — never leaking a
  /// raw `Instance of 'Response'`-style toString to the user.
  String _describeFailure(JSAny? message) {
    final dynamic value = message?.dartify();
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is Map) {
      for (final key in const ['message', 'error', 'description', 'type']) {
        final candidate = value[key];
        if (candidate is String && candidate.trim().isNotEmpty) {
          return candidate.trim();
        }
      }
    }
    return 'Payment failed. Please try again.';
  }

  String _readString(JSObject obj, String key) {
    final value = obj.getProperty(key.toJS);
    if (value == null) return '';
    return value.dartify()?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (!_applePayAvailable) return const SizedBox.shrink();
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: HtmlElementView(viewType: _viewType),
    );
  }
}
