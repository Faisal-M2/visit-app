import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/data/services/map_places_service.dart';

/// Holds the places shown on the interactive map. Filtering is layered on
/// top of this in a later step — for now it just loads and exposes all places.
class MapViewModel extends BaseViewModel {
  MapViewModel({MapPlacesService? placesService, String initialLocale = 'en'})
    : _placesService = placesService ?? MapPlacesService.instance,
      _locale = initialLocale {
    _bootstrap();
  }

  final MapPlacesService _placesService;
  String _locale;

  List<MapPlace> _places = [];
  List<MapPlace> get places => _places;

  bool get isEmpty => _places.isEmpty;

  // ── Filters ────────────────────────────────────────────────
  final Set<MapPlaceCategory> _selectedCategories = {};
  String? _selectedRegion;
  double? _maxBudget; // null = no cap (show everything)
  int? _maxMinutes; // null = no cap

  Set<MapPlaceCategory> get selectedCategories => _selectedCategories;
  String? get selectedRegion => _selectedRegion;

  /// Distinct regions present in the loaded data, alphabetically sorted.
  List<String> get availableRegions {
    final regions = _places.map((p) => p.region).toSet().toList()..sort();
    return regions;
  }

  /// Upper bound for the budget slider (rounded up to a tidy step).
  double get budgetCeil {
    if (_places.isEmpty) return 500;
    final maxPrice = _places.fold<double>(
      0,
      (max, p) => p.priceFrom > max ? p.priceFrom : max,
    );
    if (maxPrice <= 0) return 100;
    return (maxPrice / 50).ceil() * 50;
  }

  /// Upper bound for the visit-time slider in minutes.
  int get minutesCeil {
    if (_places.isEmpty) return 240;
    final maxMinutes = _places.fold<int>(
      0,
      (max, p) => p.avgVisitMinutes > max ? p.avgVisitMinutes : max,
    );
    if (maxMinutes <= 0) return 60;
    return ((maxMinutes / 30).ceil() * 30);
  }

  /// Current cap values, defaulting to the ceiling (= no restriction).
  double get maxBudget => (_maxBudget ?? budgetCeil).clamp(0, budgetCeil);
  int get maxMinutes => (_maxMinutes ?? minutesCeil).clamp(0, minutesCeil);

  bool get hasActiveFilters =>
      _selectedCategories.isNotEmpty ||
      _selectedRegion != null ||
      _maxBudget != null ||
      _maxMinutes != null;

  int get activeFilterCount {
    var count = 0;
    if (_selectedCategories.isNotEmpty) count++;
    if (_selectedRegion != null) count++;
    if (_maxBudget != null) count++;
    if (_maxMinutes != null) count++;
    return count;
  }

  /// Places matching every active filter.
  List<MapPlace> get filteredPlaces {
    return _places.where((place) {
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(place.category)) {
        return false;
      }
      if (_selectedRegion != null && place.region != _selectedRegion) {
        return false;
      }
      if (_maxBudget != null && place.priceFrom > _maxBudget!) return false;
      if (_maxMinutes != null && place.avgVisitMinutes > _maxMinutes!) {
        return false;
      }
      return true;
    }).toList();
  }

  // ── Trip selection ─────────────────────────────────────────
  // The places the user has picked for their trip. The budget/time estimate
  // is computed from these, not from every filtered result.
  final Set<String> _selectedPlaceIds = {};

  Set<String> get selectedPlaceIds => _selectedPlaceIds;

  bool isSelected(MapPlace place) => _selectedPlaceIds.contains(place.id);

  /// Selected places, pulled from the full set so the trip survives filtering.
  List<MapPlace> get selectedPlaces =>
      _places.where((p) => _selectedPlaceIds.contains(p.id)).toList();

  int get selectedCount => _selectedPlaceIds.length;
  bool get hasSelection => _selectedPlaceIds.isNotEmpty;

  /// Estimated budget/time for the selected trip.
  double get tripBudget =>
      selectedPlaces.fold<double>(0, (sum, p) => sum + p.priceFrom);

  int get tripMinutes =>
      selectedPlaces.fold<int>(0, (sum, p) => sum + p.avgVisitMinutes);

  void toggleSelected(MapPlace place) {
    if (!_selectedPlaceIds.add(place.id)) {
      _selectedPlaceIds.remove(place.id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedPlaceIds.clear();
    notifyListeners();
  }

  void toggleCategory(MapPlaceCategory category) {
    if (!_selectedCategories.add(category)) {
      _selectedCategories.remove(category);
    }
    notifyListeners();
  }

  void setRegion(String? region) {
    _selectedRegion = region;
    notifyListeners();
  }

  void setMaxBudget(double? value) {
    // Treat "at the ceiling" as no cap so the slider's top means "any".
    _maxBudget = (value == null || value >= budgetCeil) ? null : value;
    notifyListeners();
  }

  void setMaxMinutes(int? value) {
    _maxMinutes = (value == null || value >= minutesCeil) ? null : value;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategories.clear();
    _selectedRegion = null;
    _maxBudget = null;
    _maxMinutes = null;
    notifyListeners();
  }

  void _bootstrap() {
    // Show cached places instantly, then refresh from the network.
    final cached = _placesService.getCachedPlaces(locale: _locale);
    if (cached.isNotEmpty) {
      _places = cached;
      setSuccess();
    }
    loadPlaces();
  }

  Future<void> loadPlaces() async {
    if (_places.isEmpty) setLoading();
    try {
      final places = await _placesService.getPlaces(locale: _locale);
      _places = places;
      setSuccess();
    } catch (e) {
      if (_places.isEmpty) {
        setError(e.toString());
      } else {
        // Keep showing cached data on a refresh failure.
        setSuccess();
      }
    }
  }

  // ── User location ──────────────────────────────────────────
  LatLng? _userLocation;
  LatLng? get userLocation => _userLocation;

  bool _locating = false;
  bool get isLocating => _locating;

  String? _locationError;
  String? get locationError => _locationError;

  /// Requests permission (if needed) and resolves the user's position.
  /// Returns the location on success, or null with [locationError] set.
  Future<LatLng?> locateUser() async {
    if (_locating) return _userLocation;
    _locating = true;
    _locationError = null;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationError = 'Location services are turned off.';
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationError = 'Location permission denied.';
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _userLocation = LatLng(position.latitude, position.longitude);
      return _userLocation;
    } catch (e) {
      _locationError = 'Could not get your location.';
      return null;
    } finally {
      _locating = false;
      notifyListeners();
    }
  }

  Future<void> setLocale(String locale) async {
    if (locale == _locale) return;
    _locale = locale;
    _places = _placesService.getCachedPlaces(locale: _locale);
    await loadPlaces();
  }

  Future<void> refresh() => loadPlaces();
}
