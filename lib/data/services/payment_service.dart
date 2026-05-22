import 'package:visit_app/data/services/supabase_service.dart';

class PaymentService {
  PaymentService._();

  static final PaymentService instance = PaymentService._();

  final SupabaseService _supabaseService = SupabaseService.instance;

  Future<String> createTicketAfterMoyasarPayment({
    required String destinationId,
    required String paymentId,
    required String paymentStatus,
    required int amountHalalas,
    required String currencyCode,
    required Map<String, dynamic> providerPayload,
  }) async {
    final response = await _supabaseService.requireClient().rpc(
      'create_ticket_after_moyasar_payment',
      params: {
        'p_destination_id': destinationId,
        'p_payment_id': paymentId,
        'p_payment_status': paymentStatus,
        'p_amount_halalas': amountHalalas,
        'p_currency_code': currencyCode,
        'p_provider_payload': providerPayload,
      },
    );

    return response as String;
  }
}
