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

int _factoryCounter = 0;

/// Moyasar's `moyasar.js` credit-card form, embedded via [HtmlElementView].
///
/// The form renders the card fields and runs 3-D Secure in the browser: per
/// Moyasar's docs, on submit it calls `on_completed` (to let us persist the
/// payment) then **redirects the whole page** to the bank's 3DS page and back to
/// `callback_url?id=&status=&message=`. The booking context is saved before this
/// (when checkout opens), and the return is handled on app load so the paid
/// ticket is recovered. Only the publishable key is used; the server re-verifies
/// before any ticket is granted.
class WebCardForm extends StatefulWidget {
  const WebCardForm({
    super.key,
    required this.amountHalalas,
    required this.currencyCode,
    required this.description,
    required this.publishableApiKey,
    required this.metadata,
    required this.onCompleted,
    required this.onFailure,
  });

  final int amountHalalas;
  final String currencyCode;
  final String description;
  final String publishableApiKey;
  final Map<String, dynamic> metadata;

  /// Fired (before any 3DS redirect) once Moyasar has created the payment.
  final void Function(String paymentId, String status) onCompleted;

  /// Fired when the form reports a failure before a payment is created.
  final void Function(String message) onFailure;

  @override
  State<WebCardForm> createState() => _WebCardFormState();
}

class _WebCardFormState extends State<WebCardForm> {
  late final String _viewType;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'moyasar-card-${_factoryCounter++}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final element = web.document.createElement('div') as web.HTMLDivElement
        ..className = 'mysr-form'
        ..id = _viewType;
      element.style.setProperty('width', '100%');
      Future<void>.delayed(Duration.zero, () => _initMoyasar(element));
      return element;
    });
  }

  void _initMoyasar(web.HTMLElement element) {
    if (_initialized) return;
    _initialized = true;

    if (!web.window.has('Moyasar')) {
      widget.onFailure('Payment library failed to load.');
      return;
    }

    final config = JSObject()
      ..setProperty('element'.toJS, element)
      ..setProperty('amount'.toJS, widget.amountHalalas.toJS)
      ..setProperty('currency'.toJS, widget.currencyCode.toJS)
      ..setProperty('description'.toJS, widget.description.toJS)
      ..setProperty('publishable_api_key'.toJS, widget.publishableApiKey.toJS)
      // Moyasar appends ?id=&status=&message= here after card payment / 3DS.
      ..setProperty('callback_url'.toJS, web.window.location.origin.toJS)
      // Pin the form language so name validation isn't affected by <html lang>.
      ..setProperty('language'.toJS, 'en'.toJS)
      // Let the form fill the available width instead of the 360px default cap.
      ..setProperty('fixed_width'.toJS, false.toJS)
      ..setProperty('methods'.toJS, <JSAny>['creditcard'.toJS].toJS)
      ..setProperty('metadata'.toJS, widget.metadata.jsify() ?? JSObject())
      ..setProperty('on_completed'.toJS, _onCompleted.toJS)
      ..setProperty('on_failure'.toJS, _onFailure.toJS);

    try {
      _moyasarApi.init(config);
    } catch (error) {
      widget.onFailure('Payment form could not start: $error');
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
    return SizedBox(
      width: double.infinity,
      height: 430,
      child: HtmlElementView(viewType: _viewType),
    );
  }
}
