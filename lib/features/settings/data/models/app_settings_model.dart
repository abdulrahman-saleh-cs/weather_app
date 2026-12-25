import 'package:weather_app/features/settings/domain/domain.dart';

class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    super.temperatureUnit,
    super.windSpeedUnit,
    super.language,
    super.useCurrentLocation,
    super.weatherAlertsEnabled,
    super.cardEffectsEnabled,
    super.soundsEnabled,
    super.soundsInBackground,
    super.hasAskedLocationOnFirstLaunch,
  });

  factory AppSettingsModel.fromEntity(AppSettings e) => AppSettingsModel(
    temperatureUnit: e.temperatureUnit,
    windSpeedUnit: e.windSpeedUnit,
    language: e.language,
    useCurrentLocation: e.useCurrentLocation,
    weatherAlertsEnabled: e.weatherAlertsEnabled,
    cardEffectsEnabled: e.cardEffectsEnabled,
    soundsEnabled: e.soundsEnabled,
    soundsInBackground: e.soundsInBackground,
    hasAskedLocationOnFirstLaunch: e.hasAskedLocationOnFirstLaunch,
  );

  /// Every field is optional: a missing or unknown value becomes its default,
  /// so an older or damaged save never loses the other choices.
  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    const defaults = AppSettings();
    return AppSettingsModel(
      temperatureUnit:
          TemperatureUnit.values.asNameMap()[json['temperatureUnit']] ??
          defaults.temperatureUnit,
      windSpeedUnit:
          WindSpeedUnit.values.asNameMap()[json['windSpeedUnit']] ??
          defaults.windSpeedUnit,
      language:
          AppLanguage.values.asNameMap()[json['language']] ?? defaults.language,
      useCurrentLocation:
          json['useCurrentLocation'] as bool? ?? defaults.useCurrentLocation,
      weatherAlertsEnabled:
          json['weatherAlertsEnabled'] as bool? ??
          defaults.weatherAlertsEnabled,
      cardEffectsEnabled:
          json['cardEffectsEnabled'] as bool? ?? defaults.cardEffectsEnabled,
      soundsEnabled: json['soundsEnabled'] as bool? ?? defaults.soundsEnabled,
      soundsInBackground:
          json['soundsInBackground'] as bool? ?? defaults.soundsInBackground,
      hasAskedLocationOnFirstLaunch:
          json['hasAskedLocationOnFirstLaunch'] as bool? ??
          defaults.hasAskedLocationOnFirstLaunch,
    );
  }

  Map<String, dynamic> toJson() => {
    'temperatureUnit': temperatureUnit.name,
    'windSpeedUnit': windSpeedUnit.name,
    'language': language.name,
    'useCurrentLocation': useCurrentLocation,
    'weatherAlertsEnabled': weatherAlertsEnabled,
    'cardEffectsEnabled': cardEffectsEnabled,
    'soundsEnabled': soundsEnabled,
    'soundsInBackground': soundsInBackground,
    'hasAskedLocationOnFirstLaunch': hasAskedLocationOnFirstLaunch,
  };
}
