import 'package:flutter/widgets.dart';

/// Non-web fallback — native platforms use the Moyasar card widget instead.
class WebCardForm extends StatelessWidget {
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
  final void Function(String paymentId, String status) onCompleted;
  final void Function(String message) onFailure;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
