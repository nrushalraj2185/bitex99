import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// A simple wrapper around [SharedPreferences] to mimic Hive Box API used
/// throughout the app. Each "box" is prefixed to avoid key collisions.
class _PrefBox {
  final String _prefix;
  late SharedPreferences _prefs;

  _PrefBox(this._prefix);

  Future<void> _ensurePrefs() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> put(String key, dynamic value) async {
    await _ensurePrefs();
    final fullKey = '${_prefix}_$key';
    if (value is String) {
      await _prefs.setString(fullKey, value);
    } else if (value is int) {
      await _prefs.setInt(fullKey, value);
    } else if (value is double) {
      await _prefs.setDouble(fullKey, value);
    } else if (value is bool) {
      await _prefs.setBool(fullKey, value);
    } else {
      // For complex objects (Map, List, etc.) store as JSON string.
      final jsonString = jsonEncode(value);
      await _prefs.setString(fullKey, jsonString);
    }
  }

  dynamic get(String key, {dynamic defaultValue}) {
    // Not async because SharedPreferences is already loaded synchronously after init.
    final fullKey = '${_prefix}_$key';
    if (!_prefs.containsKey(fullKey)) return defaultValue;
    final value = _prefs.get(fullKey);
    // Try to decode JSON if the value is a String that looks like JSON.
    if (value is String) {
      try {
        return jsonDecode(value);
      } catch (_) {
        return value; // Not JSON, return raw string.
      }
    }
    return value;
  }

  Future<void> delete(String key) async {
    await _ensurePrefs();
    final fullKey = '${_prefix}_$key';
    await _prefs.remove(fullKey);
  }

  Future<void> clear() async {
    await _ensurePrefs();
    final keysToRemove = _prefs.getKeys()
        .where((k) => k.startsWith('${_prefix}_'))
        .toList();
    for (final k in keysToRemove) {
      await _prefs.remove(k);
    }
  }
}

class LocalStorage {
  // Box names (used as prefixes).
  static const _authBox = 'auth';
  static const _cartBox = 'cart';
  static const _restaurantsBox = 'restaurants';
  static const _ordersBox = 'orders';
  static const _preferencesBox = 'preferences';

  // PrefBox instances.
  static final _auth = _PrefBox(_authBox);
  static final _cart = _PrefBox(_cartBox);
  static final _restaurants = _PrefBox(_restaurantsBox);
  static final _orders = _PrefBox(_ordersBox);
  static final _preferences = _PrefBox(_preferencesBox);

  // Public getters matching previous API.
  static _PrefBox get auth => _auth;
  static _PrefBox get cart => _cart;
  static _PrefBox get restaurants => _restaurants;
  static _PrefBox get orders => _orders;
  static _PrefBox get preferences => _preferences;

  /// Initialise the underlying SharedPreferences instance.
  static Future<void> init() async {
    // Force initialise all boxes.
    await Future.wait([
      SharedPreferences.getInstance(),
    ]);
    // Ensure each box has its prefs loaded.
    await Future.wait([
      _auth._ensurePrefs(),
      _cart._ensurePrefs(),
      _restaurants._ensurePrefs(),
      _orders._ensurePrefs(),
      _preferences._ensurePrefs(),
    ]);
  }

  static Future<void> clearAll() async {
    await Future.wait([
      _auth.clear(),
      _cart.clear(),
      _restaurants.clear(),
      _orders.clear(),
      _preferences.clear(),
    ]);
  }

  static Future<void> cacheUser(Map<String, dynamic> user) async {
    await _auth.put('user', user);
    if ((user['town'] ?? '').toString().isNotEmpty) {
      await _preferences.put('town', user['town']);
    }
  }

  static Map<String, dynamic>? get cachedUser {
    final value = _auth.get('user');
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }
}

/// Convenience function used in main.dart.
Future<void> openHiveBoxes() => LocalStorage.init();
