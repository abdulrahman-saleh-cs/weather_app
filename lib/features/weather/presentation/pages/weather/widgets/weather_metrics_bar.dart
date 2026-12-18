import 'package:flutter/material.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import '../../../mappers/precipitation_kind.dart';
import 'weather_metric_item.dart';

class WeatherMetricsBar extends StatelessWidget {
  const WeatherMetricsBar({
    super.key,
    required this.precipitationChance,
    required this.precipitationKind,
    required this.humidity,
    required this.windSpeed,
  });

  /// Null when the weather service has no value ("--" is shown).
  final int? precipitationChance;

  /// What the chance is about: rain, snow, hail ...
  final PrecipitationKind precipitationKind;
  final int humidity;
  final double windSpeed;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      WeatherMetricItem(
        icon: precipitationKind.icon,
        value: precipitationChance == null ? '--' : '$precipitationChance%',
        label: precipitationKind.label,
        color: precipitationKind.color,
      ),
      WeatherMetricItem(
        icon: Icons.water_drop_rounded,
        value: '$humidity%',
        label: 'Humidity',
        color: Accent.teal,
      ),
      WeatherMetricItem(
        icon: Icons.air_rounded,
        value: '${windSpeed.round()} km/h',
        label: 'Wind',
        color: Accent.amber,
      ),
    ],
  );
}
