import 'package:equatable/equatable.dart';

/// Temperatures come from the weather service in Celsius.
enum TemperatureUnit {
  celsius('°C'),
  fahrenheit('°F');

  const TemperatureUnit(this.label);

  /// Text shown on the settings control.
  final String label;

  /// A temperature in Celsius, rounded, in this unit.
  int fromCelsius(num celsius) => switch (this) {
    TemperatureUnit.celsius => celsius.round(),
    TemperatureUnit.fahrenheit => (celsius * 9 / 5 + 32).round(),
  };
}

/// Wind speeds come from the weather service in km/h.
enum WindSpeedUnit {
  kmh('km/h'),
  mph('mph');

  const WindSpeedUnit(this.label);

  /// Text shown next to a wind speed and on the settings control.
  final String label;

  /// A wind speed in km/h, rounded, in this unit.
  int fromKmh(num kmh) => switch (this) {
    WindSpeedUnit.kmh => kmh.round(),
    WindSpeedUnit.mph => (kmh * 0.621371).round(),
  };
}

enum AppLanguage {
  english('English', 'en'),
  arabic('العربية', 'ar');

  const AppLanguage(this.label, this.languageCode);

  /// The language written in itself, as shown on the settings control.
  final String label;

  /// The language code of the app's locale: `'en'` or `'ar'`.
  final String languageCode;

  /// Arabic switches the whole app to right-to-left.
  bool get isRtl => this == AppLanguage.arabic;
}

/// What the user chose on the settings screen.
class AppSettings extends Equatable {
  const AppSettings({
    this.temperatureUnit = TemperatureUnit.celsius,
    this.windSpeedUnit = WindSpeedUnit.kmh,
    this.language = AppLanguage.english,
    this.useCurrentLocation = false,
    this.weatherAlertsEnabled = true,
    this.cardEffectsEnabled = true,
    this.soundsEnabled = false,
    this.soundsInBackground = false,
    this.hasAskedLocationOnFirstLaunch = false,
  });

  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windSpeedUnit;
  final AppLanguage language;

  /// The weather of the phone's position instead of the selected city. Only
  /// ever `true` after the position was read once with permission.
  final bool useCurrentLocation;

  /// The location permission is asked on its own once, at the very first
  /// launch. After that it is only asked when the user turns the switch on.
  final bool hasAskedLocationOnFirstLaunch;

  /// Saved only for now. Push notifications come later; while this is off the
  /// bell on the home screen does nothing and shows no number.
  final bool weatherAlertsEnabled;

  /// Weather landing on the glass cards.
  final bool cardEffectsEnabled;

  /// Weather sounds, off until the user asks for them.
  final bool soundsEnabled;

  /// Keep the weather sounds playing after leaving the app.
  final bool soundsInBackground;

  AppSettings copyWith({
    TemperatureUnit? temperatureUnit,
    WindSpeedUnit? windSpeedUnit,
    AppLanguage? language,
    bool? useCurrentLocation,
    bool? weatherAlertsEnabled,
    bool? cardEffectsEnabled,
    bool? soundsEnabled,
    bool? soundsInBackground,
    bool? hasAskedLocationOnFirstLaunch,
  }) => AppSettings(
    temperatureUnit: temperatureUnit ?? this.temperatureUnit,
    windSpeedUnit: windSpeedUnit ?? this.windSpeedUnit,
    language: language ?? this.language,
    useCurrentLocation: useCurrentLocation ?? this.useCurrentLocation,
    weatherAlertsEnabled: weatherAlertsEnabled ?? this.weatherAlertsEnabled,
    cardEffectsEnabled: cardEffectsEnabled ?? this.cardEffectsEnabled,
    soundsEnabled: soundsEnabled ?? this.soundsEnabled,
    soundsInBackground: soundsInBackground ?? this.soundsInBackground,
    hasAskedLocationOnFirstLaunch:
        hasAskedLocationOnFirstLaunch ?? this.hasAskedLocationOnFirstLaunch,
  );

  @override
  List<Object?> get props => [
    temperatureUnit,
    windSpeedUnit,
    language,
    useCurrentLocation,
    weatherAlertsEnabled,
    cardEffectsEnabled,
    soundsEnabled,
    soundsInBackground,
    hasAskedLocationOnFirstLaunch,
  ];
}
