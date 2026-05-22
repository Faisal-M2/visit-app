class Ticket {
  const Ticket({
    required this.id,
    required this.destinationId,
    required this.title,
    required this.qrToken,
    required this.status,
    required this.validFrom,
    required this.validUntil,
    required this.redeemedAt,
    required this.createdAt,
    required this.imageUrl,
  });

  final String id;
  final String? destinationId;
  final String title;
  final String qrToken;
  final String status;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final DateTime? redeemedAt;
  final DateTime? createdAt;
  final String imageUrl;

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] as String? ?? '',
      destinationId: json['destination_id'] as String?,
      title: json['title'] as String? ?? '',
      qrToken: json['qr_token'] as String? ?? '',
      status: json['status'] as String? ?? '',
      validFrom: _parseDate(json['valid_from']),
      validUntil: _parseDate(json['valid_until']),
      redeemedAt: _parseDate(json['redeemed_at']),
      createdAt: _parseDate(json['created_at']),
      imageUrl: json['image_url'] as String? ?? '',
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
