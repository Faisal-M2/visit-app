import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/review.dart';
import 'package:visit_app/data/services/review_service.dart';

/// Loads and submits reviews for a single destination. Scoped per destination
/// detail screen via a [ChangeNotifierProvider].
class ReviewsViewModel extends BaseViewModel {
  ReviewsViewModel({required String destinationId, ReviewService? service})
    : _destinationId = destinationId,
      _service = service ?? ReviewService.instance {
    _load();
  }

  final String _destinationId;
  final ReviewService _service;

  List<Review> _reviews = [];
  bool _isSubmitting = false;

  List<Review> get reviews => _reviews;
  bool get isSubmitting => _isSubmitting;

  /// Average of all ratings, or 0 when there are no reviews.
  double get averageRating {
    if (_reviews.isEmpty) return 0;
    final total = _reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / _reviews.length;
  }

  Future<void> _load() async {
    setLoading();
    try {
      _reviews = await _service.getReviews(_destinationId);
      setSuccess();
    } catch (e) {
      setError(e.toString());
    }
  }

  /// Manually refresh the reviews list.
  Future<void> refresh() => _load();

  /// Submits a review then reloads the list. Returns true on success.
  Future<bool> submit({required int rating, String? comment}) async {
    if (rating < 1 || _isSubmitting) return false;
    _isSubmitting = true;
    notifyListeners();
    try {
      await _service.submitReview(
        destinationId: _destinationId,
        rating: rating,
        comment: comment,
      );
      _reviews = await _service.getReviews(_destinationId);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
