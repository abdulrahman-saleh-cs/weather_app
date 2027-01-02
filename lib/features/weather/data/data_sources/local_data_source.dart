import 'dart:convert';
import 'package:weather_app/core/databases/cache/cache_helper.dart';

/// The last weather answer of the selected city, with the moment it was saved.
class WeatherSnapshot {
  const WeatherSnapshot({required this.json, required this.savedAt});

  /// The answer of the weather service, exactly as it came.
  final Map<String, dynamic> json;
  final DateTime savedAt;
}

/// A fallback for when the weather service cannot be reached. It keeps one
/// answer: the one of the city that was loaded last.
abstract class WeatherLocalDataSource {
  Future<void> save({
    required double lat,
    required double lon,
    required Map<String, dynamic> json,
  });

  /// The saved answer for this place, or null when there is none, when it is
  /// for another place, or when it was not saved today (in the city's day).
  Future<WeatherSnapshot?> read({required double lat, required double lon});

  Future<void> clear();
}

class WeatherLocalDataSourceImpl implements WeatherLocalDataSource {
  WeatherLocalDataSourceImpl({required this.cache});

  /// shared_preferences works on every platform of the app, web and Windows
  /// included, and one saved answer does not need a database.
  final CacheHelper cache;

  static const _key = 'weather_snapshot';

  /// Two coordinates closer than this are the same place.
  static const _samePlace = 0.01;

  @override
  Future<void> save({
    required double lat,
    required double lon,
    required Map<String, dynamic> json,
  }) async {
    // One value, replaced every time.
    await cache.saveData(
      key: _key,
      value: jsonEncode({
        'lat': lat,
        'lon': lon,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
        'json': json,
      }),
    );
  }

  @override
  Future<WeatherSnapshot?> read({
    required double lat,
    required double lon,
  }) async {
    final text = cache.getString(key: _key);
    if (text == null) return null;
    final saved = jsonDecode(text) as Map<String, dynamic>;
    if (((saved['lat'] as num) - lat).abs() > _samePlace ||
        ((saved['lon'] as num) - lon).abs() > _samePlace) {
      return null;
    }
    final json = saved['json'] as Map<String, dynamic>;
    if (!_isSameCityDay(json, DateTime.now().toUtc())) return null;
    return WeatherSnapshot(
      json: json,
      savedAt: DateTime.fromMillisecondsSinceEpoch(saved['saved_at'] as int),
    );
  }

  @override
  Future<void> clear() async {
    await cache.removeData(key: _key);
  }

  /// Old weather is wrong weather: it is only used when it was loaded on the
  /// same calendar day as it is now in the city (not on the phone).
  static bool _isSameCityDay(Map<String, dynamic> json, DateTime nowUtc) {
    final offset = (json['utc_offset_seconds'] as num?)?.toInt();
    final loadedAt = (json['current'] as Map?)?['time']?.toString();
    if (offset == null || loadedAt == null || loadedAt.length < 10) {
      return false;
    }
    final d = nowUtc.add(Duration(seconds: offset));
    String two(int n) => n.toString().padLeft(2, '0');
    final today = '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
    // "current.time" is the city's own clock, e.g. 2026-12-21T15:30.
    return loadedAt.substring(0, 10) == today;
  }
}
