import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'hourly_series_model.dart';

class AlertSourcesModel extends AlertSources {
  const AlertSourcesModel({
    required super.now,
    required super.utcOffsetSeconds,
    required super.forecast,
    super.air,
    super.marine,
  });

  /// [forecast] is the full Open-Meteo forecast response. Air quality and sea
  /// data are optional extras.
  factory AlertSourcesModel.fromJson(
    Map<String, dynamic> forecast, {
    HourlySeries? air,
    HourlySeries? marine,
  }) {
    final offset =
        (forecast['utc_offset_seconds'] as num?)?.toInt() ??
        DateTime.now().timeZoneOffset.inSeconds;
    return AlertSourcesModel(
      now: DateTime.now().toUtc().add(Duration(seconds: offset)),
      utcOffsetSeconds: offset,
      forecast: HourlySeriesModel.fromJson(
        forecast['hourly'] as Map<String, dynamic>,
      ),
      air: air,
      marine: marine,
    );
  }
}
