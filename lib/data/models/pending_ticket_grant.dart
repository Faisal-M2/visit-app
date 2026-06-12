/// A Moyasar payment that succeeded but whose ticket has not yet been issued
/// (e.g. the verify-payment Edge Function call failed afterwards — expired
/// session, dropped network). Persisted locally so the ticket can be redeemed
/// later via an idempotent retry, instead of the user being charged with no
/// ticket. Keyed by [paymentId] (the Edge Function is idempotent on it).
class PendingTicketGrant {
  const PendingTicketGrant({
    required this.paymentId,
    required this.destinationId,
    required this.paymentStatus,
    required this.amountHalalas,
    required this.currencyCode,
    required this.providerPayload,
    required this.title,
    required this.imageUrl,
    required this.createdAt,
    this.attempts = 0,
  });

  final String paymentId;
  final String destinationId;
  final String paymentStatus;
  final int amountHalalas;
  final String currencyCode;
  final Map<String, dynamic> providerPayload;

  /// Display metadata for the wallet card once the ticket is issued.
  final String title;
  final String imageUrl;

  /// ISO-8601 timestamp of the original payment, for support/diagnostics.
  final String createdAt;

  /// How many redemption attempts have failed so far (bounds auto-retry).
  final int attempts;

  PendingTicketGrant incrementAttempt() => PendingTicketGrant(
    paymentId: paymentId,
    destinationId: destinationId,
    paymentStatus: paymentStatus,
    amountHalalas: amountHalalas,
    currencyCode: currencyCode,
    providerPayload: providerPayload,
    title: title,
    imageUrl: imageUrl,
    createdAt: createdAt,
    attempts: attempts + 1,
  );

  Map<String, dynamic> toJson() => {
    'paymentId': paymentId,
    'destinationId': destinationId,
    'paymentStatus': paymentStatus,
    'amountHalalas': amountHalalas,
    'currencyCode': currencyCode,
    'providerPayload': providerPayload,
    'title': title,
    'imageUrl': imageUrl,
    'createdAt': createdAt,
    'attempts': attempts,
  };

  static PendingTicketGrant? fromJson(Map<String, dynamic> json) {
    final paymentId = json['paymentId'];
    final destinationId = json['destinationId'];
    if (paymentId is! String ||
        paymentId.isEmpty ||
        destinationId is! String ||
        destinationId.isEmpty) {
      return null;
    }
    final payload = json['providerPayload'];
    return PendingTicketGrant(
      paymentId: paymentId,
      destinationId: destinationId,
      paymentStatus: json['paymentStatus'] as String? ?? 'paid',
      amountHalalas: (json['amountHalalas'] as num?)?.toInt() ?? 0,
      currencyCode: json['currencyCode'] as String? ?? 'SAR',
      providerPayload: payload is Map<String, dynamic>
          ? payload
          : <String, dynamic>{},
      title: json['title'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
    );
  }
}
