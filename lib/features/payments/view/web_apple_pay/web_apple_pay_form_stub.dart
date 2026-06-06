import 'package:flutter/widgets.dart';

/// Non-web fallback. Apple Pay on native platforms is handled by the Moyasar
/// `ApplePay` widget, so this renders nothing.
class WebApplePayForm extends StatelessWidget {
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
  final void Function(String paymentId, String status) onCompleted;
  final void Function(String message) onFailure;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
