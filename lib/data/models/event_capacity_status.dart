/// Ticket capacity snapshot for an event, from the `event_capacity_status` RPC.
/// `capacity`/`remaining` are null when the event has unlimited capacity.
class EventCapacityStatus {
  const EventCapacityStatus({
    this.capacity,
    required this.sold,
    this.remaining,
    required this.soldOut,
  });

  final int? capacity;
  final int sold;
  final int? remaining;
  final bool soldOut;

  factory EventCapacityStatus.fromJson(Map<String, dynamic> json) {
    return EventCapacityStatus(
      capacity: (json['capacity'] as num?)?.toInt(),
      sold: (json['sold'] as num?)?.toInt() ?? 0,
      remaining: (json['remaining'] as num?)?.toInt(),
      soldOut: json['sold_out'] == true,
    );
  }
}
