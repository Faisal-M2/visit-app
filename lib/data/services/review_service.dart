import 'package:visit_app/data/models/review.dart';
import 'package:visit_app/data/services/supabase_service.dart';

/// Handles reading and writing destination reviews in Supabase.
class ReviewService {
  ReviewService._();

  static final ReviewService instance = ReviewService._();

  final SupabaseService _supabaseService = SupabaseService.instance;

  static const String _entityType = 'destination';

  /// Inserts a review for the signed-in user against the given destination.
  ///
  /// RLS requires `user_id = auth.uid()`, so the current user id is included
  /// in the payload.
  Future<void> submitReview({
    required String destinationId,
    required int rating,
    String? comment,
  }) async {
    final client = _supabaseService.requireClient();
    final trimmed = comment?.trim();
    await client.from('reviews').insert({
      'entity_type': _entityType,
      'entity_id': destinationId,
      'rating': rating,
      'comment': (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      'user_id': client.auth.currentUser?.id,
    });
  }

  /// Returns the reviews for a destination, newest first.
  Future<List<Review>> getReviews(String destinationId) async {
    final client = _supabaseService.requireClient();
    final rows = await client
        .from('reviews')
        .select()
        .eq('entity_type', _entityType)
        .eq('entity_id', destinationId)
        .order('created_at', ascending: false);

    return (rows as List)
        .whereType<Map>()
        .map((row) => Review.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }
}
