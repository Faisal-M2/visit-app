import 'package:visit_app/data/models/destination.dart';

class PaymentCheckoutArgs {
  const PaymentCheckoutArgs({
    required this.destination,
    required this.amountHalalas,
    required this.description,
    required this.currencyCode,
    required this.metadata,
  });

  final Destination destination;
  final int amountHalalas;
  final String description;
  final String currencyCode;
  final Map<String, dynamic> metadata;
}
