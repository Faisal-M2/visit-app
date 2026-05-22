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

  void _load() {
    final ids = _favoritesService.favoriteIds;
    final all = _contentService.getCachedDestinations();
    _favoriteDestinations = all.where((d) => ids.contains(d.id)).toList();
    notifyListeners();
  }

  bool isFavorite(String destinationId) =>
      _favoritesService.isFavorite(destinationId);

  Future<void> toggle(Destination destination) async {
    await _favoritesService.toggle(destination.id);
    _load();
  }

  /// Called from outside (e.g. after home refreshes destinations) to sync.
  void refresh() => _load();
}
