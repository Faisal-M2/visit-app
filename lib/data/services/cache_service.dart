import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Local JSON cache using the same pattern as RoboNexus.
class CacheService {
  CacheService._();

  static final CacheService instance = CacheService._();

  static const String _boxName = 'app_cache';
  Box<String>? _box;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    try {
      await Hive.initFlutter();
      _box = await Hive.openBox<String>(_boxName);
      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing CacheService: $e');
      _isInitialized = false;
    }
  }

  Future<void> saveData(String key, Map<String, dynamic> data) async {
    if (!_isInitialized || _box == null) return;
    await _box!.put(key, jsonEncode(data));
  }

  Future<void> saveList(String key, List<dynamic> list) async {
    if (!_isInitialized || _box == null) return;
    await _box!.put(key, jsonEncode(list));
  }

  Map<String, dynamic>? getData(String key) {
    if (!_isInitialized || _box == null) return null;
    final jsonString = _box!.get(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  List<dynamic>? getList(String key) {
    if (!_isInitialized || _box == null) return null;
    final jsonString = _box!.get(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as List<dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear(String key) async {
    if (!_isInitialized || _box == null) return;
    await _box!.delete(key);
  }

  Future<void> clearAll() async {
    if (!_isInitialized || _box == null) return;
    await _box!.clear();
  }
}
