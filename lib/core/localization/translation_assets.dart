import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:visit_app/core/localization/app_locale.dart';

class TranslationAssets {
  TranslationAssets._();

  static final Map<String, Map<String, dynamic>> _cache = {};

  static Future<Map<String, dynamic>> load(String locale) async {
    final code = AppLocale.normalize(locale);
    final cached = _cache[code];
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(
      '${AppLocale.translationsPath}/$code.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _cache[code] = decoded;
    return decoded;
  }

  static Future<Map<String, String>> loadFlatCopy(String locale) async {
    final data = await load(locale);
    final copy = <String, String>{};
    _flatten(data, copy);
    return copy;
  }

  static String string(
    Map<String, dynamic> data,
    String key, {
    String fallback = '',
  }) {
    final value = valueAt(data, key);
    return value is String ? value : fallback;
  }

  static List<dynamic> list(Map<String, dynamic> data, String key) {
    final value = valueAt(data, key);
    return value is List ? value : const [];
  }

  static Object? valueAt(Map<String, dynamic> data, String key) {
    Object? cursor = data;
    for (final part in key.split('.')) {
      if (cursor is! Map) return null;
      cursor = cursor[part];
    }
    return cursor;
  }

  static void _flatten(
    Map<String, dynamic> data,
    Map<String, String> target, [
    String prefix = '',
  ]) {
    for (final entry in data.entries) {
      final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
      final value = entry.value;
      if (value is String) {
        target[key] = value;
      } else if (value is Map<String, dynamic>) {
        _flatten(value, target, key);
      }
    }
  }
}
