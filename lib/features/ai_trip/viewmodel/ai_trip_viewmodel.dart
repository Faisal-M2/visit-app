import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/data/services/map_places_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';
import 'package:visit_app/features/trip/service/trip_matching_service.dart';

/// A single chat message exchanged between the user and the AI assistant.
class AiChatMessage {
  const AiChatMessage({required this.role, required this.text});

  /// Either `'user'` or `'assistant'`.
  final String role;
  final String text;
}

/// Drives the AI Trip Agent screen.
///
/// Holds form state (regions, budget, interests, location flag), executes
/// the Supabase Edge Function call, and falls back to the local
/// [TripMatchingService] when the backend is unavailable.
///
/// BuildContext is never referenced here — all localization-sensitive strings
/// are handled in the view layer.
class AiTripViewModel extends BaseViewModel {
  AiTripViewModel({String locale = 'en'}) : _locale = locale;

  // ── Locale ────────────────────────────────────────────────────────────────

  String _locale;

  String get locale => _locale;

  void setLocale(String locale) {
    _locale = locale;
    notifyListeners();
  }

  // ── Form state ────────────────────────────────────────────────────────────

  final Set<String> regions = {};
  BudgetTier? budget;
  final Set<TripVibe> interests = {};
  bool useMyLocation = false;

  /// Optional resolved coordinates (populated by [setUseMyLocation] if the
  /// platform provides them; currently left null — the flag is sent instead).
  double? userLat;
  double? userLng;

  // ── Chat state ────────────────────────────────────────────────────────────

  final List<AiChatMessage> messages = [];

  // ── Results ───────────────────────────────────────────────────────────────

  /// The single AI-assembled (or fallback) suggestion.
  TripSuggestion? suggestion;

  /// Whether the last result came from the local fallback matcher.
  bool usedFallback = false;

  /// Increments every time a new suggestion is produced. The view watches this
  /// to animate + play feedback when the result actually changes.
  int suggestionRevision = 0;

  // ── Public form mutators ──────────────────────────────────────────────────

  void toggleRegion(String region) {
    if (regions.contains(region)) {
      regions.remove(region);
    } else {
      regions.add(region);
    }
    notifyListeners();
  }

  void toggleInterest(TripVibe vibe) {
    if (interests.contains(vibe)) {
      interests.remove(vibe);
    } else {
      interests.add(vibe);
    }
    notifyListeners();
  }

  void setBudget(BudgetTier? tier) {
    budget = tier;
    notifyListeners();
  }

  /// Whether a location lookup is currently in flight.
  bool locating = false;

  /// Set when the last location request failed (services off / denied / error).
  String? locationError;

  /// Toggles "use my location". When turned on, this resolves the device
  /// position via `geolocator`, which triggers the OS permission prompt. On
  /// failure the toggle reverts to off and [locationError] is set.
  Future<void> setUseMyLocation(bool value) async {
    if (!value) {
      useMyLocation = false;
      userLat = null;
      userLng = null;
      locationError = null;
      notifyListeners();
      return;
    }

    useMyLocation = true;
    locating = true;
    locationError = null;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _failLocation('Location services are turned off.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _failLocation('Location permission denied.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      userLat = position.latitude;
      userLng = position.longitude;
    } catch (_) {
      _failLocation('Could not get your location.');
      return;
    } finally {
      locating = false;
      notifyListeners();
    }
  }

  void _failLocation(String message) {
    useMyLocation = false;
    userLat = null;
    userLng = null;
    locationError = message;
  }

  // ── Available regions (from cache) ────────────────────────────────────────

  List<String> availableRegions() {
    final places = MapPlacesService.instance.getCachedPlaces(locale: _locale);
    final seen = <String>{};
    final result = <String>[];
    for (final p in places) {
      if (p.region.isNotEmpty && seen.add(p.region)) {
        result.add(p.region);
      }
    }
    result.sort();
    return result;
  }

  // ── Primary actions ───────────────────────────────────────────────────────

  /// Builds an initial suggestion from the current form state.
  Future<void> suggestTrips() => _run(userMessage: null);

  /// Sends a chat message to refine the current suggestion.
  Future<void> sendMessage(String text) {
    if (text.trim().isEmpty) return Future.value();
    messages.add(AiChatMessage(role: 'user', text: text.trim()));
    notifyListeners();
    return _run(userMessage: text.trim());
  }

  // ── Core logic ────────────────────────────────────────────────────────────

  Future<void> _run({required String? userMessage}) async {
    setLoading();

    // The agent (and the fallback) resolve place IDs against the local place
    // catalogue. If it isn't cached yet (e.g. the user opened this page before
    // the map), load it from the DB first so we can always build a real card.
    var cachedPlaces = MapPlacesService.instance.getCachedPlaces(
      locale: _locale,
    );
    if (cachedPlaces.isEmpty) {
      try {
        cachedPlaces = await MapPlacesService.instance.getPlaces(
          locale: _locale,
        );
      } catch (_) {
        // Offline with no cache — fallback will simply yield nothing.
      }
    }

    // Attempt the edge function first.
    bool edgeFailed = false;
    try {
      await _callEdgeFunction(userMessage: userMessage);
    } catch (e) {
      debugPrint('AiTripViewModel: edge function failed — $e');
      edgeFailed = true;
    }

    // Fall back to local matcher if edge function failed or returned no trip.
    if (edgeFailed || (suggestion == null || suggestion!.isEmpty)) {
      _applyLocalFallback(cachedPlaces);
    }

    setSuccess();
  }

  Future<void> _callEdgeFunction({required String? userMessage}) async {
    final client = SupabaseService.instance.client;
    if (client == null) {
      throw StateError('Supabase client not initialized');
    }

    final historyPayload = messages
        .map((m) => {'role': m.role, 'text': m.text})
        .toList();

    final body = <String, dynamic>{
      'locale': _locale,
      'form': {
        if (regions.isNotEmpty) 'regions': regions.toList(),
        if (budget != null) 'budgetTier': budget!.name,
        if (interests.isNotEmpty)
          'interests': interests.map((v) => v.name).toList(),
        if (userLat != null) 'userLat': userLat,
        if (userLng != null) 'userLng': userLng,
      },
      if (userMessage != null) 'message': userMessage,
      if (historyPayload.isNotEmpty) 'history': historyPayload,
    };

    final response = await client.functions.invoke('ai-trip-agent', body: body);

    final data = response.data;
    if (data == null) throw StateError('Empty response from ai-trip-agent');

    // `functions.invoke` may hand back the JSON body already decoded (Map) or,
    // depending on the SDK/content-type, as a raw String — handle both.
    final decoded = data is String ? jsonDecode(data) : data;
    final Map<String, dynamic> responseMap = Map<String, dynamic>.from(
      decoded as Map,
    );

    // Surface a server-side error payload instead of silently falling back.
    if (responseMap['error'] != null && responseMap['trip'] == null) {
      throw StateError('ai-trip-agent error: ${responseMap['error']}');
    }

    final reply = responseMap['reply'] as String? ?? '';
    final trip = responseMap['trip'];
    if (trip == null) throw StateError('No trip in response');

    final tripMap = Map<String, dynamic>.from(trip as Map);
    final stopIds =
        (tripMap['stopIds'] as List?)?.whereType<String>().toList() ?? [];

    if (stopIds.length < 2) {
      // Not enough stops — let fallback handle it.
      if (reply.isNotEmpty) {
        messages.add(AiChatMessage(role: 'assistant', text: reply));
      }
      throw StateError('Too few stops in AI response (${stopIds.length})');
    }

    // Resolve stop IDs to MapPlace objects.
    final allPlaces = MapPlacesService.instance.getCachedPlaces(
      locale: _locale,
    );
    final placeById = {for (final p in allPlaces) p.id: p};
    final resolved = stopIds
        .map((id) => placeById[id])
        .whereType<MapPlace>()
        .toList();

    if (resolved.length < 2) {
      if (reply.isNotEmpty) {
        messages.add(AiChatMessage(role: 'assistant', text: reply));
      }
      throw StateError(
        'Too few resolved places (${resolved.length} of ${stopIds.length})',
      );
    }

    final dominantRegion = _dominantRegion(resolved);
    final dominantVibe = interests.isEmpty ? null : interests.first;
    final aiTitle = tripMap['title'] as String? ?? '';
    final aiSubtitle = tripMap['subtitle'] as String? ?? '';

    suggestion = _AiTripSuggestion(
      stops: resolved,
      region: dominantRegion,
      vibe: dominantVibe,
      aiTitle: aiTitle.isEmpty ? null : aiTitle,
      aiSubtitle: aiSubtitle.isEmpty ? null : aiSubtitle,
    );
    usedFallback = false;
    suggestionRevision++;

    if (reply.isNotEmpty) {
      messages.add(AiChatMessage(role: 'assistant', text: reply));
    }
  }

  void _applyLocalFallback(List<MapPlace> cachedPlaces) {
    final answers = QuizAnswers()
      ..regions.addAll(regions)
      ..vibes.addAll(interests);
    answers.budget = budget;
    answers.duration = TripDuration.halfDay;
    answers.timing = TripTiming.anytime;

    final results = const TripMatchingService().suggest(answers, cachedPlaces);
    if (results.isNotEmpty) {
      suggestion = results.first;
      suggestionRevision++;
    }
    usedFallback = true;

    final fallbackReply = _locale == 'ar'
        ? 'هذي بعض الرحلات اللي رتبتها لك.'
        : 'Here are some trips I put together for you.';
    messages.add(AiChatMessage(role: 'assistant', text: fallbackReply));
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  String? _dominantRegion(List<MapPlace> stops) {
    if (stops.isEmpty) return null;
    final counts = <String, int>{};
    for (final p in stops) {
      counts[p.region] = (counts[p.region] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}

/// A [TripSuggestion] subtype that carries the AI-provided title/subtitle so
/// the view can prefer them over the generic localized fallback pattern.
class _AiTripSuggestion extends TripSuggestion {
  const _AiTripSuggestion({
    required super.stops,
    super.region,
    super.vibe,
    this.aiTitle,
    this.aiSubtitle,
  }) : super(kind: TripVariantKind.bestMatch);

  final String? aiTitle;
  final String? aiSubtitle;
}

/// Exposes the AI-specific title/subtitle when available.
extension AiTripSuggestionX on TripSuggestion {
  String? get aiTitle =>
      this is _AiTripSuggestion ? (this as _AiTripSuggestion).aiTitle : null;

  String? get aiSubtitle =>
      this is _AiTripSuggestion ? (this as _AiTripSuggestion).aiSubtitle : null;
}
