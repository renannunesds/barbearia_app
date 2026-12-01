import 'package:shared_preferences/shared_preferences.dart';

class _CacheEntry<T> {
  final T data;
  final DateTime expiresAt;

  _CacheEntry(this.data, this.expiresAt);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  final Map<String, _CacheEntry<dynamic>> _storage = {};

  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  void set<T>(String key, T data, {Duration ttl = const Duration(minutes: 5)}) {
    _storage[key] = _CacheEntry<T>(data, DateTime.now().add(ttl));
  }

  T? get<T>(String key) {
    final entry = _storage[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _storage.remove(key);
      return null;
    }
    return entry.data as T?;
  }

  void invalidate(String key) => _storage.remove(key);

  void clear() => _storage.clear();
}