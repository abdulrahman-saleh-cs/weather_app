import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'package:weather_app/features/settings/settings.dart';
import '../../../mappers/precipitation_kind.dart';
import 'weather_metric_item.dart';

class WeatherMetricsBar extends StatelessWidget {
  const WeatherMetricsBar({
    super.key,
    required this.precipitationChance,
    required this.precipitationKind,
    required this.humidity,
    required this.windSpeed,
    this.windUnit = WindSpeedUnit.kmh,
  });

  /// Null when the weather service has no value ("--" is shown).
  final int? precipitationChance;

  /// What the chance is about: rain, snow, hail ...
  final PrecipitationKind precipitationKind;
  final int humidity;

  /// Wind speed in km/h, as the weather service sends it.
  final double windSpeed;

  /// The unit the user chose; [windSpeed] is converted to it.
  final WindSpeedUnit windUnit;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      WeatherMetricItem(
        icon: precipitationKind.icon,
        value: precipitationChance == null ? '--' : '$precipitationChance%',
        label: precipitationKind.localized(context.l10n),
        color: precipitationKind.color,
      ),
      WeatherMetricItem(
        icon: Icons.water_drop_rounded,
        value: '$humidity%',
        label: context.l10n.humidity,
        color: Accent.teal,
      ),
      WeatherMetricItem(
        icon: Icons.air_rounded,
        value:
            '${windUnit.fromKmh(windSpeed)} ${windUnit.localized(context.l10n)}',
        label: context.l10n.wind,
        color: Accent.amber,
      ),
    ],
  );
}
