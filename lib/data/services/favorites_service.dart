import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Persists favourited items in a Hive box. Keys are composite
/// `"<type>::<id>"` so multiple entity types (destinations, events, …) can be
/// favourited side by side. Mirrors the `favorites(entity_type, entity_id)`
/// shape in Supabase for a future server sync.
class FavoritesService {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const String destinationType = 'destination';
  static const String eventType = 'event';

  static const String _boxName = 'favorites';
  static const String _sep = '::';

  Box<String>? _box;

  Future<void> init() async {
    try {
      _box = await Hive.openBox<String>(_boxName);
      await _migrateLegacyKeys();
    } catch (e) {
      debugPrint('FavoritesService init error: $e');
    }
  }

  /// Earlier versions stored bare destination ids (no `type::` prefix).
  /// Upgrade them in place so existing favourites are preserved.
  Future<void> _migrateLegacyKeys() async {
    final box = _box;
    if (box == null) return;
    final legacy = box.keys
        .cast<String>()
        .where((k) => !k.contains(_sep))
        .toList();
    for (final id in legacy) {
      await box.delete(id);
      await add(destinationType, id);
    }
  }

  String _key(String type, String id) => '$type$_sep$id';

  bool isFavorite(String type, String id) =>
      _box?.containsKey(_key(type, id)) ?? false;

  Future<void> add(String type, String id) async {
    final key = _key(type, id);
    await _box?.put(key, key);
  }

  Future<void> remove(String type, String id) async {
    await _box?.delete(_key(type, id));
  }

  Future<void> toggle(String type, String id) async {
    if (isFavorite(type, id)) {
      await remove(type, id);
    } else {
      await add(type, id);
    }
  }

  /// Ids favourited for [type].
  List<String> idsForType(String type) {
    final box = _box;
    if (box == null) return [];
    final prefix = '$type$_sep';
    return box.keys
        .cast<String>()
        .where((k) => k.startsWith(prefix))
        .map((k) => k.substring(prefix.length))
        .toList();
  }
}
