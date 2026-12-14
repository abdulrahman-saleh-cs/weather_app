import 'package:equatable/equatable.dart';

enum AlertSeverity { notice, caution, severe }

enum AlertType {
  wind,
  rainLikely,
  heavyRain,
  lotsOfRain,
  thunderstorm,
  stormPotential,
  snow,
  heavySnowfall,
  freezingRain,
  icyRoads,
  cold,
  heat,
  feelsLike,
  tempSwing,
  warmNight,
  fog,
  lowVisibility,
  uv,
  pressureDrop,
  dust,
  airQuality,
  highWaves,
}

/// One forecast-based alert. All times are the city's own wall-clock time,
/// stored as UTC so they can be compared with `WeatherEntity.cityNow`.
class AlertEntity extends Equatable {
  const AlertEntity({
    required this.type,
    required this.severity,
    required this.start,
    required this.end,
    required this.peak,
    required this.stripStart,
    this.extra,
    this.values = const [],
  });

  final AlertType type;
  final AlertSeverity severity;
  final DateTime start;

  /// End of the last affected hour.
  final DateTime end;

  /// The measured value at its worst (km/h, mm, °C, ...). Depends on [type].
  final double peak;

  /// Second figure for some types (for example mm per hour for "rain likely").
  final double? extra;

  /// Hourly values for the small bar strip, starting at [stripStart].
  final List<double> values;
  final DateTime stripStart;

  @override
  List<Object?> get props => [
    type,
    severity,
    start,
    end,
    peak,
    extra,
    values,
    stripStart,
  ];
}
