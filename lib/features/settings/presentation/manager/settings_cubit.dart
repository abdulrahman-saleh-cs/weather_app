import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/settings/domain/domain.dart';
import 'settings_state.dart';

/// The user's choices, for the whole app. One instance lives for the whole run
/// (the language changes the app itself), and it starts with the saved values
/// already in place, so nothing flashes on launch.
class SettingsCubit extends Cubit<SettingsState> {
  final SaveSettings _saveSettings;
  final SaveLastUpdated _saveLastUpdated;
  final ClearCachedData _clearCachedData;
  final GetAppVersion _getAppVersion;

  SettingsCubit({
    required GetSettings getSettings,
    required SaveSettings saveSettings,
    required GetLastUpdated getLastUpdated,
    required SaveLastUpdated saveLastUpdated,
    required ClearCachedData clearCachedData,
    required GetAppVersion getAppVersion,
  }) : _saveSettings = saveSettings,
       _saveLastUpdated = saveLastUpdated,
       _clearCachedData = clearCachedData,
       _getAppVersion = getAppVersion,
       super(
         SettingsState(
           settings: getSettings().getOrElse(() => const AppSettings()),
           lastUpdated: getLastUpdated().getOrElse(() => null),
         ),
       );

  void setTemperatureUnit(TemperatureUnit unit) =>
      _update(state.settings.copyWith(temperatureUnit: unit));

  void setWindSpeedUnit(WindSpeedUnit unit) =>
      _update(state.settings.copyWith(windSpeedUnit: unit));

  void setLanguage(AppLanguage language) =>
      _update(state.settings.copyWith(language: language));

  void setUseCurrentLocation(bool value) =>
      _update(state.settings.copyWith(useCurrentLocation: value));

  void setWeatherAlerts(bool value) =>
      _update(state.settings.copyWith(weatherAlertsEnabled: value));

  /// Shows the new choice straight away, then saves it. If saving fails the
  /// choice still works until the app is closed.
  Future<void> _update(AppSettings next) async {
    if (next == state.settings) return;
    emit(state.copyWith(settings: next));
    await _saveSettings(next);
  }

  /// The weather was loaded at [time]. Calling it again with the same time
  /// does nothing (no rebuild, no write).
  Future<void> markUpdated(DateTime time) async {
    if (time == state.lastUpdated) return;
    emit(state.copyWith(lastUpdated: time));
    await _saveLastUpdated(time);
  }

  /// Removes the weather saved on the phone. Cities, notifications and
  /// settings stay.
  Future<void> clearCache() async {
    await _clearCachedData();
    if (isClosed) return;
    emit(state.copyWith(clearLastUpdated: true));
  }

  /// Reads the version from `pubspec.yaml`. Keeps [SettingsState.fallbackVersion]
  /// if it cannot be read.
  Future<void> loadAppVersion() async {
    final result = await _getAppVersion();
    if (isClosed) return;
    result.fold(
      (_) {},
      (version) => emit(state.copyWith(appVersion: version)),
    );
  }
}
