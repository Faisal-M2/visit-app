class TicketScanResult {
  const TicketScanResult({
    required this.status,
    required this.ticketId,
    required this.title,
    required this.ownerId,
    required this.scannedAt,
  });

  final String status;
  final String? ticketId;
  final String title;
  final String? ownerId;
  final DateTime? scannedAt;

  bool get isRedeemed => status == 'ticket_redeemed';

  factory TicketScanResult.fromJson(Map<String, dynamic> json) {
    return TicketScanResult(
      status: json['status'] as String? ?? 'invalid_ticket',
      ticketId: json['ticket_id'] as String?,
      title: json['ticket_title'] as String? ?? '',
      ownerId: json['ticket_owner'] as String?,
      scannedAt: _parseDate(json['scanned_at']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
