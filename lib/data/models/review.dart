/// A user-submitted review for a destination (or other entity type).
class Review {
  const Review({
    required this.id,
    required this.userId,
    required this.entityType,
    required this.entityId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String entityType;
  final String entityId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    final rawComment = json['comment'] as String?;
    final trimmed = rawComment?.trim();
    return Review(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      entityType: json['entity_type'] as String? ?? 'destination',
      entityId: json['entity_id'] as String,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}
