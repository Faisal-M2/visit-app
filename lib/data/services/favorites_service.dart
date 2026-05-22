import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Persists a set of favourite destination IDs in a dedicated Hive box.
class FavoritesService {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const String _boxName = 'favorites';
  Box<String>? _box;

  Future<void> init() async {
    try {
      _box = await Hive.openBox<String>(_boxName);
    } catch (e) {
      debugPrint('FavoritesService init error: $e');
    }
  }

  List<String> get favoriteIds {
    if (_box == null) return [];
    return _box!.values.toList();
  }

  bool isFavorite(String destinationId) {
    if (_box == null) return false;
    return _box!.containsKey(destinationId);
  }

  Future<void> add(String destinationId) async {
    await _box?.put(destinationId, destinationId);
  }

  Future<void> remove(String destinationId) async {
    await _box?.delete(destinationId);
  }

  Future<void> toggle(String destinationId) async {
    if (isFavorite(destinationId)) {
      await remove(destinationId);
    } else {
      await add(destinationId);
    }
  }
}
