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
    final client = _supabaseService.requireClient();
    // Refresh a token that went stale while backgrounded *before* sending it to
    // the Edge Function — otherwise an expired JWT yields a 401 after the user
    // has already paid Moyasar (charged, but no ticket). A dead refresh token
    // surfaces as SessionExpiredException for the checkout VM to handle.
    final accessToken = await _supabaseService.ensureFreshSession();
    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('Authentication required before payment verification.');
    }

    final response = await client.functions.invoke(
      'verify-moyasar-payment',
      headers: {'Authorization': 'Bearer $accessToken'},
      body: {
        'destinationId': destinationId,
        'paymentId': paymentId,
        'paymentStatus': paymentStatus,
        'amountHalalas': amountHalalas,
        'currencyCode': currencyCode,
        'providerPayload': providerPayload,
      },
    );

    final data = response.data;
    if (data is Map && data['ticketId'] is String) {
      return data['ticketId'] as String;
    }

    throw StateError('Payment verification did not return a ticket.');
  }
}
