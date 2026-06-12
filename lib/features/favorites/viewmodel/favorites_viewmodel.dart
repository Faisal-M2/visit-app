import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/data/services/favorites_service.dart';
import 'package:visit_app/data/services/home_content_repository.dart';
import 'package:visit_app/data/services/mock_home_content_repository.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

/// Unified favourites for the app. Destinations come from the content backend;
/// events come from the bundled home content. Both persist locally via
/// [FavoritesService], so every favourite entry point (Home cards + destination
/// detail) shares one source of truth and survives restarts.
class FavoritesViewModel extends BaseViewModel {
  FavoritesViewModel({
    FavoritesService? favoritesService,
    VisitContentService? contentService,
    HomeContentRepository? homeRepository,
    String initialLocale = 'en',
  }) : _favoritesService = favoritesService ?? FavoritesService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _homeRepository = homeRepository ?? const MockHomeContentRepository(),
       _locale = initialLocale {
    _load();
  }

  final FavoritesService _favoritesService;
  final VisitContentService _contentService;
  final HomeContentRepository _homeRepository;
  String _locale;

  List<Destination> _favoriteDestinations = [];
  List<HomeEventCard> _favoriteEvents = [];

  HomeContent? _homeContentCache;
  String? _homeContentLocale;

  List<Destination> get favoriteDestinations => _favoriteDestinations;
  List<HomeEventCard> get favoriteEvents => _favoriteEvents;
  bool get isEmpty => _favoriteDestinations.isEmpty && _favoriteEvents.isEmpty;

  bool isFavoriteDestination(String id) =>
      _favoritesService.isFavorite(FavoritesService.destinationType, id);

  bool isFavoriteEvent(String id) =>
      _favoritesService.isFavorite(FavoritesService.eventType, id);

  /// Event ids currently favourited — used to render Home card heart state.
  Set<String> get favoriteEventIds =>
      _favoritesService.idsForType(FavoritesService.eventType).toSet();

  Future<void> toggleDestination(Destination destination) async {
    await _favoritesService.toggle(
      FavoritesService.destinationType,
      destination.id,
    );
    await _load();
  }

  Future<void> toggleEvent(String eventId) async {
    await _favoritesService.toggle(FavoritesService.eventType, eventId);
    await _load();
  }

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    await _load();
  }

  /// Called when the Favorites page is opened so it reflects the latest state.
  Future<void> refresh() => _load();

  Future<void> _load() async {
    await Future.wait([_loadDestinations(), _loadEvents()]);
    notifyListeners();
  }

  Future<void> _loadDestinations() async {
    final ids = _favoritesService
        .idsForType(FavoritesService.destinationType)
        .toSet();
    if (ids.isEmpty) {
      _favoriteDestinations = [];
      return;
    }

    var all = _contentService.getCachedDestinations(locale: _locale);
    final covered = ids.every((id) => all.any((d) => d.id == id));
    if (all.isEmpty || !covered) {
      try {
        all = await _contentService.getDestinations(locale: _locale);
      } catch (_) {
        // Keep whatever is cached if the network fetch fails.
      }
    }

    _favoriteDestinations = all.where((d) => ids.contains(d.id)).toList();
  }

  Future<void> _loadEvents() async {
    final ids = _favoritesService
        .idsForType(FavoritesService.eventType)
        .toSet();
    if (ids.isEmpty) {
      _favoriteEvents = [];
      return;
    }

    try {
      if (_homeContentCache == null || _homeContentLocale != _locale) {
        _homeContentCache = await _homeRepository.getHomeContent(
          locale: _locale,
        );
        _homeContentLocale = _locale;
      }
      final content = _homeContentCache!;

      // Index every event the app knows about by id, then keep the favourited
      // ones (dedup across the What's New / Events for You / related lists).
      final byId = <String, HomeEventCard>{};
      for (final event in content.whatsNew) {
        byId[event.id] = event;
      }
      for (final event in content.eventsForYou) {
        byId[event.id] = event;
      }
      for (final quickAccess in content.quickAccessItems) {
        for (final event in quickAccess.relatedEvents) {
          byId[event.id] = event;
        }
      }

      _favoriteEvents = ids
          .where(byId.containsKey)
          .map((id) => byId[id]!)
          .toList();
    } catch (_) {
      // Keep the existing list if the content can't be loaded.
    }
  }
}
