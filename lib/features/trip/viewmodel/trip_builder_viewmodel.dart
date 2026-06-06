import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/services/map_places_service.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';
import 'package:visit_app/features/trip/service/trip_matching_service.dart';

/// Drives the Trip Builder quiz wizard: holds the answers, tracks the current
/// step, and (on finish) runs the matcher to produce suggestions. Transient —
/// created per quiz run, not a global provider.
class TripBuilderViewModel extends BaseViewModel {
  TripBuilderViewModel({
    MapPlacesService? placesService,
    TripMatchingService matcher = const TripMatchingService(),
    String locale = 'en',
  }) : _placesService = placesService ?? MapPlacesService.instance,
       _matcher = matcher,
       _locale = locale;

  final MapPlacesService _placesService;
  final TripMatchingService _matcher;
  final String _locale;

  final QuizAnswers answers = QuizAnswers();

  static const List<QuizStep> steps = QuizStep.values;

  int _index = 0;
  int get index => _index;
  QuizStep get step => steps[_index];

  int get stepCount => steps.length;
  double get progress => (_index + 1) / steps.length;
  bool get isFirstStep => _index == 0;
  bool get isLastStep => _index == steps.length - 1;

  /// Whether the current step has enough input to advance.
  bool get canProceed => answers.isStepComplete(step);

  /// Whether all required quiz fields are filled (companions, ≥1 vibe,
  /// budget, duration, timing). Regions is optional.
  bool get isComplete =>
      answers.companions != null &&
      answers.vibes.isNotEmpty &&
      answers.budget != null &&
      answers.duration != null &&
      answers.timing != null;

  List<TripSuggestion> _suggestions = const [];
  List<TripSuggestion> get suggestions => _suggestions;
  bool get hasSuggestions => _suggestions.isNotEmpty;

  /// Advances to the next step. Returns true if it moved; false if already on
  /// the last step (the view then triggers [generate]).
  bool next() {
    if (!canProceed || isLastStep) return false;
    _index++;
    notifyListeners();
    return true;
  }

  void back() {
    if (isFirstStep) return;
    _index--;
    notifyListeners();
  }

  /// Lets the view jump the wizard to a specific step (e.g. tapping the back
  /// arrow on the results screen returns to the last question).
  void goTo(QuizStep target) {
    _index = steps.indexOf(target);
    notifyListeners();
  }

  // ── Answer mutations (notify so the step UI reflects the choice) ─────────
  void setCompanions(TripCompanions c) {
    answers.companions = c;
    notifyListeners();
  }

  void toggleVibe(TripVibe v) {
    answers.toggleVibe(v);
    notifyListeners();
  }

  void toggleRegion(String r) {
    answers.toggleRegion(r);
    notifyListeners();
  }

  void setBudget(BudgetTier b) {
    answers.budget = b;
    notifyListeners();
  }

  void setDuration(TripDuration d) {
    answers.duration = d;
    notifyListeners();
  }

  void setTiming(TripTiming t) {
    answers.timing = t;
    notifyListeners();
  }

  /// Runs the matcher against the cached catalogue and exposes suggestions.
  /// Cache-first keeps the reveal instant; we refresh from network only if the
  /// cache is empty (cold start).
  Future<void> generate() async {
    setLoading();
    try {
      var places = _placesService.getCachedPlaces(locale: _locale);
      if (places.isEmpty) {
        places = await _placesService.getPlaces(locale: _locale);
      }
      _suggestions = _matcher.suggest(answers, places);
      setSuccess();
    } catch (e) {
      setError(e.toString());
    }
  }

  /// Region names present in the catalogue, for the region step chips.
  List<String> availableRegions() {
    final places = _placesService.getCachedPlaces(locale: _locale);
    final regions =
        places.map((p) => p.region).where((r) => r.isNotEmpty).toSet().toList()
          ..sort();
    return regions;
  }
}
