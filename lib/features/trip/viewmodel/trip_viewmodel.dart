import 'package:flutter/foundation.dart';

import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/trip/model/trip.dart';

/// The one source of truth for "the user's current trip".
///
/// Every trip-building surface reads and writes this:
/// - the **map** adds/removes places as the user taps them,
/// - the **Trip Builder quiz** drops in a whole suggested trip,
/// - the **AI agent** does the same.
///
/// It is self-contained — it stores the actual [MapPlace] stops, not just IDs —
/// so the quiz and AI can populate it without depending on the map's loaded
/// place list. Keeping selection here (instead of in `MapViewModel`) is what
/// lets all three entry points share one trip.
class TripViewModel extends ChangeNotifier {
  final List<MapPlace> _stops = [];
  final Set<String> _stopIds = {};

  TripSource _source = TripSource.manual;
  String? _title;
  String? _subtitle;

  // ── Read API (kept name-compatible with the old MapViewModel selection so
  //    the map widgets only change which provider they read from) ──────────
  List<MapPlace> get selectedPlaces => List.unmodifiable(_stops);
  Set<String> get selectedPlaceIds => Set.unmodifiable(_stopIds);
  int get selectedCount => _stops.length;
  bool get hasSelection => _stops.isNotEmpty;

  bool isSelected(MapPlace place) => _stopIds.contains(place.id);
  bool containsId(String id) => _stopIds.contains(id);

  double get tripBudget =>
      _stops.fold<double>(0, (sum, p) => sum + p.priceFrom);
  int get tripMinutes =>
      _stops.fold<int>(0, (sum, p) => sum + p.avgVisitMinutes);

  TripSource get source => _source;
  String? get title => _title;
  String? get subtitle => _subtitle;

  /// Snapshot of the live trip as an immutable [Trip] (for sharing/saving).
  Trip get current => Trip(
    title: _title ?? '',
    subtitle: _subtitle,
    stops: List.unmodifiable(_stops),
    source: _source,
  );

  // ── Mutations ───────────────────────────────────────────────────────────

  /// Adds the place if absent, removes it if already in the trip. Manual edits
  /// drop any quiz/AI title so the bar reflects a hand-built trip again.
  void toggleSelected(MapPlace place) {
    if (_stopIds.add(place.id)) {
      _stops.add(place);
      _markManualEdit();
    } else {
      _stopIds.remove(place.id);
      _stops.removeWhere((p) => p.id == place.id);
      if (_stops.isEmpty) _resetMeta();
    }
    notifyListeners();
  }

  void add(MapPlace place) {
    if (_stopIds.add(place.id)) {
      _stops.add(place);
      _markManualEdit();
      notifyListeners();
    }
  }

  void removeById(String id) {
    if (_stopIds.remove(id)) {
      _stops.removeWhere((p) => p.id == id);
      if (_stops.isEmpty) _resetMeta();
      notifyListeners();
    }
  }

  /// Replaces the whole trip with a suggestion from the quiz or AI agent.
  /// This is the bridge: quiz/AI results call this, then the user is taken to
  /// the map, which now shows exactly these stops.
  void applyTrip(Trip trip) {
    _stops
      ..clear()
      ..addAll(trip.stops);
    _stopIds
      ..clear()
      ..addAll(trip.stops.map((p) => p.id));
    _source = trip.source;
    _title = trip.title.isEmpty ? null : trip.title;
    _subtitle = trip.subtitle;
    notifyListeners();
  }

  /// Reorders a stop following [ReorderableListView] conventions.
  /// [_stopIds] is order-independent so it is left unchanged.
  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _stops.removeAt(oldIndex);
    _stops.insert(newIndex, item);
    notifyListeners();
  }

  void clearSelection() {
    _stops.clear();
    _stopIds.clear();
    _resetMeta();
    notifyListeners();
  }

  void _markManualEdit() {
    // A manual tap on a quiz/AI trip turns it into a user-owned trip.
    if (_source != TripSource.manual) {
      _source = TripSource.manual;
      _title = null;
      _subtitle = null;
    }
  }

  void _resetMeta() {
    _source = TripSource.manual;
    _title = null;
    _subtitle = null;
  }
}
