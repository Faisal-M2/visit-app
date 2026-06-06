import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/services/favorites_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class FavoritesViewModel extends BaseViewModel {
  FavoritesViewModel({
    FavoritesService? favoritesService,
    VisitContentService? contentService,
  }) : _favoritesService = favoritesService ?? FavoritesService.instance,
       _contentService = contentService ?? VisitContentService.instance {
    _load();
  }

  final FavoritesService _favoritesService;
  final VisitContentService _contentService;

  List<Destination> _favoriteDestinations = [];

  List<Destination> get favoriteDestinations => _favoriteDestinations;
  bool get isEmpty => _favoriteDestinations.isEmpty;

  Future<void> _load() async {
    final ids = _favoritesService.favoriteIds.toSet();
    if (ids.isEmpty) {
      _favoriteDestinations = [];
      notifyListeners();
      return;
    }

    var all = _contentService.getCachedDestinations();
    // If the cache is cold or doesn't cover every favorited id (e.g. favorited
    // from a page whose destination wasn't cached yet), fetch from the backend
    // so the favorites list is always complete.
    final covered = ids.every((id) => all.any((d) => d.id == id));
    if (all.isEmpty || !covered) {
      try {
        all = await _contentService.getDestinations();
      } catch (_) {
        // Keep whatever is cached if the network fetch fails.
      }
    }

    _favoriteDestinations = all.where((d) => ids.contains(d.id)).toList();
    notifyListeners();
  }

  bool isFavorite(String destinationId) =>
      _favoritesService.isFavorite(destinationId);

  Future<void> toggle(Destination destination) async {
    await _favoritesService.toggle(destination.id);
    await _load();
  }

  /// Called when the Favorites tab is opened (and after home refreshes
  /// destinations) so the list always reflects the latest favorites.
  Future<void> refresh() => _load();
}
