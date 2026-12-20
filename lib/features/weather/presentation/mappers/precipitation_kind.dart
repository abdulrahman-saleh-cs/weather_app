import 'package:flutter/material.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'package:weather_app/l10n/app_localizations.dart';

/// What the "chance" tile on the home screen is talking about.
///
/// The number from the weather service covers ALL precipitation (rain, snow,
/// hail ...), so the tile has to name the right one: "Rain 100%" next to a
/// snowflake day is wrong.
enum PrecipitationKind { rain, storm, snow, sleet, hail }

extension PrecipitationKindUi on PrecipitationKind {
  /// The number is the chance of ANY precipitation, not the chance of the
  /// weather the icon shows. Nobody can say "100% chance of thunder", so storm
  /// and hail days keep "Rain chance" and let the icon tell the rest. Snow and
  /// sleet are safe to name: on those days the precipitation is snow or sleet.
  String localized(AppLocalizations l) => switch (this) {
    PrecipitationKind.rain ||
    PrecipitationKind.storm ||
    PrecipitationKind.hail => l.rainChance,
    PrecipitationKind.snow => l.snowChance,
    PrecipitationKind.sleet => l.sleetChance,
  };

  IconData get icon => switch (this) {
    PrecipitationKind.rain => Icons.umbrella_rounded,
    PrecipitationKind.storm => Icons.bolt_rounded,
    PrecipitationKind.snow || PrecipitationKind.sleet => Icons.ac_unit_rounded,
    PrecipitationKind.hail => Icons.grain_rounded,
  };

  Color get color => switch (this) {
    PrecipitationKind.rain || PrecipitationKind.storm => Accent.sky,
    PrecipitationKind.snow ||
    PrecipitationKind.sleet ||
    PrecipitationKind.hail => Accent.ice,
  };
}

/// The kind of precipitation for a weather code. Pass the code of the DAY: the
/// tile shows the day's highest chance, so it must name what the day brings.
/// Dry weather (clear, cloudy, fog, windy) keeps "Rain chance", so the tile
/// still answers "will it rain later?".
PrecipitationKind precipitationKindFor(int weatherCode) =>
    switch (conditionFromWmo(weatherCode)) {
      WeatherCondition.thunderstorm => PrecipitationKind.storm,
      WeatherCondition.snow => PrecipitationKind.snow,
      WeatherCondition.sleet => PrecipitationKind.sleet,
      WeatherCondition.hail => PrecipitationKind.hail,
      WeatherCondition.clear ||
      WeatherCondition.partlyCloudy ||
      WeatherCondition.cloudy ||
      WeatherCondition.fog ||
      WeatherCondition.drizzle ||
      WeatherCondition.rain ||
      WeatherCondition.heavyRain ||
      WeatherCondition.windy => PrecipitationKind.rain,
    };
