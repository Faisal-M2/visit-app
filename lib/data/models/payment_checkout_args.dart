import 'package:visit_app/data/models/destination.dart';

class PaymentCheckoutArgs {
  const PaymentCheckoutArgs({
    required this.destination,
    required this.amountHalalas,
    required this.description,
    required this.currencyCode,
    required this.metadata,
    this.eventId,
  });

  final Destination destination;
  final int amountHalalas;
  final String description;
  final String currencyCode;
  final Map<String, dynamic> metadata;

  /// When set, the ticket is booked against this event (not the destination).
  /// `destination` is then only display context (title/image).
  final String? eventId;
}
