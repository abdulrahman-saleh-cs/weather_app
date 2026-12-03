import 'package:weather_app/features/alerts/domain/entities/entities.dart';

/// Builds an [HourlySeries] from the "hourly" block of an Open-Meteo response.
class HourlySeriesModel extends HourlySeries {
  const HourlySeriesModel._(super.times, super.fields);

  factory HourlySeriesModel.fromJson(Map<String, dynamic> hourly) {
    final times = [
      for (final t in hourly['time'] as List) DateTime.parse('${t}Z'),
    ];
    final fields = <String, List<double?>>{};
    hourly.forEach((key, value) {
      if (key == 'time' || value is! List) return;
      fields[key] = [for (final v in value) v is num ? v.toDouble() : null];
    });
    return HourlySeriesModel._(times, fields);
  }
}
