import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:weather_app/features/settings/domain/domain.dart';
import 'package:weather_app/core/databases/cache/cache_helper.dart';
import 'package:weather_app/core/sky/sky.dart';
import 'package:weather_app/features/weather/data/data_sources/data_sources.dart';
import '../models/models.dart';

abstract class SettingsLocalDataSource {
  AppSettingsModel getSettings();
  Future<void> saveSettings(AppSettingsModel settings);
  DateTime? getLastUpdated();
  Future<void> saveLastUpdated(DateTime time);

  /// Removes what the app saved about the weather. Cities, notifications and
  /// settings are not touched.
  Future<void> clearCachedData();
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final CacheHelper cache;

  /// The saved copy of the last weather (a database, not part of [cache]).
  final WeatherLocalDataSource weatherCopy;

  SettingsLocalDataSourceImpl({required this.cache, required this.weatherCopy});

  static const _settingsKey = 'app_settings';
  static const _lastUpdatedKey = 'weather_last_updated';

  /// The weather the phone remembers: when it was loaded and the sky it had.
  static const _weatherKeys = [_lastUpdatedKey, SkyCubit.cacheKey];

  @override
  AppSettingsModel getSettings() {
    final raw = cache.getString(key: _settingsKey);
    // Nothing chosen yet (first launch): follow the phone's language.
    if (raw == null) return AppSettingsModel(language: _systemLanguage());
    return AppSettingsModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Arabic for an Arabic phone, English for every other language.
  static AppLanguage _systemLanguage() =>
      PlatformDispatcher.instance.locale.languageCode == 'ar'
      ? AppLanguage.arabic
      : AppLanguage.english;

  @override
  Future<void> saveSettings(AppSettingsModel settings) async {
    await cache.saveData(key: _settingsKey, value: jsonEncode(settings.toJson()));
  }

  @override
  DateTime? getLastUpdated() {
    final raw = cache.getString(key: _lastUpdatedKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveLastUpdated(DateTime time) async {
    await cache.saveData(key: _lastUpdatedKey, value: time.toIso8601String());
  }

  @override
  Future<void> clearCachedData() async {
    for (final key in _weatherKeys) {
      await cache.removeData(key: key);
    }
    try {
      await weatherCopy.clear();
    } catch (_) {}
  }
}
