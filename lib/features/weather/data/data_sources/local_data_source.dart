import 'dart:convert';
import 'package:sqflite/sqflite.dart';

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
  static const _table = 'weather_snapshot';

  /// Two coordinates closer than this are the same place.
  static const _samePlace = 0.01;

  Future<Database>? _opened;

  Future<Database> _database() async {
    try {
      return await (_opened ??= _open());
    } catch (_) {
      _opened = null; // try again next time
      rethrow;
    }
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      '$dir/weather_cache.db',
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE $_table ('
        'id INTEGER PRIMARY KEY CHECK (id = 1), '
        'lat REAL NOT NULL, '
        'lon REAL NOT NULL, '
        'saved_at INTEGER NOT NULL, '
        'json TEXT NOT NULL)',
      ),
    );
  }

  @override
  Future<void> save({
    required double lat,
    required double lon,
    required Map<String, dynamic> json,
  }) async {
    final db = await _database();
    await db.insert(_table, {
      'id': 1, // one row: replaced every time
      'lat': lat,
      'lon': lon,
      'saved_at': DateTime.now().millisecondsSinceEpoch,
      'json': jsonEncode(json),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<WeatherSnapshot?> read({
    required double lat,
    required double lon,
  }) async {
    final db = await _database();
    final rows = await db.query(_table, where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    if (((row['lat'] as num) - lat).abs() > _samePlace ||
        ((row['lon'] as num) - lon).abs() > _samePlace) {
      return null;
    }
    final json = jsonDecode(row['json'] as String) as Map<String, dynamic>;
    if (!_isSameCityDay(json, DateTime.now().toUtc())) return null;
    return WeatherSnapshot(
      json: json,
      savedAt: DateTime.fromMillisecondsSinceEpoch(row['saved_at'] as int),
    );
  }

  @override
  Future<void> clear() async {
    final db = await _database();
    await db.delete(_table);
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
