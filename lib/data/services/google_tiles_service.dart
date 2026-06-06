import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Builds a Google Map Tiles API tile URL template for use with flutter_map.
///
/// Google doesn't allow hot-linking its raster tiles directly; the sanctioned
/// way to use Google basemap tiles in a third-party map library is the
/// Map Tiles API: create a session token, then request 2D tiles with it.
///
/// Requires the "Map Tiles API" to be enabled in the Cloud project. If it
/// isn't (or anything fails), this returns null and the map falls back to its
/// default basemap — so the map never breaks.
class GoogleTilesService {
  GoogleTilesService._();

  static final GoogleTilesService instance = GoogleTilesService._();

  String? _cachedTemplate;

  String get _apiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  /// Returns a `{z}/{x}/{y}` tile URL template, or null if unavailable.
  Future<String?> getTileUrlTemplate() async {
    if (_cachedTemplate != null) return _cachedTemplate;

    final key = _apiKey.trim();
    if (key.isEmpty) return null;

    try {
      final res = await http
          .post(
            Uri.parse('https://tile.googleapis.com/v1/createSession?key=$key'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'mapType': 'roadmap',
              'language': 'en-US',
              'region': 'SA',
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode != 200) {
        debugPrint(
          'Google Map Tiles disabled/unavailable (${res.statusCode}); '
          'falling back to default basemap.',
        );
        return null;
      }

      final session = (jsonDecode(res.body) as Map)['session'] as String?;
      if (session == null || session.isEmpty) return null;

      _cachedTemplate =
          'https://tile.googleapis.com/v1/2dtiles/{z}/{x}/{y}'
          '?session=$session&key=$key';
      return _cachedTemplate;
    } catch (e) {
      debugPrint('Google Map Tiles error: $e');
      return null;
    }
  }
}
