import 'package:weather_app/core/databases/api/api.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import '../models/models.dart';

abstract class AlertsRemoteDataSource {
  Future<AlertSourcesModel> getSources({
    required double lat,
    required double lon,
  });
}

class AlertsRemoteDataSourceImpl implements AlertsRemoteDataSource {
  final ApiConsumer api;

  AlertsRemoteDataSourceImpl({required this.api});

  static const _forecastHourly =
      'temperature_2m,weather_code,is_day,apparent_temperature,'
      'precipitation_probability,precipitation,rain,showers,snowfall,'
      'wind_speed_10m,wind_gusts_10m,uv_index,visibility,pressure_msl,cape';

  @override
  Future<AlertSourcesModel> getSources({
    required double lat,
    required double lon,
  }) async {
    // Air quality and sea data only add extra alerts. If either fails (or has
    // no data for this place) the other alerts still work.
    final airFuture = _optionalSeries(
      '${EndPoints.airQualityBaseUrl}${EndPoints.airQuality}',
      lat,
      lon,
      'dust,us_aqi',
    );
    final marineFuture = _optionalSeries(
      '${EndPoints.marineBaseUrl}${EndPoints.marine}',
      lat,
      lon,
      'wave_height',
    );

    final forecast = await _get(
      '${EndPoints.forecastBaseUrl}${EndPoints.forecast}',
      lat,
      lon,
      _forecastHourly,
    );

    return AlertSourcesModel.fromJson(
      forecast,
      air: await airFuture,
      marine: await marineFuture,
    );
  }

  Future<Map<String, dynamic>> _get(
    String url,
    double lat,
    double lon,
    String hourly,
  ) async {
    final response = await api.get(
      url,
      queryParameters: {
        ApiKeys.lat: lat,
        ApiKeys.lon: lon,
        ApiKeys.hourly: hourly,
        ApiKeys.timezone: 'auto',
        ApiKeys.forecastDays: 3,
      },
    );
    return response as Map<String, dynamic>;
  }

  /// Never throws: a failed request just means "no data".
  Future<HourlySeries?> _optionalSeries(
    String url,
    double lat,
    double lon,
    String hourly,
  ) async {
    try {
      final response = await _get(url, lat, lon, hourly);
      final block = response['hourly'];
      if (block is! Map<String, dynamic>) return null;
      return HourlySeriesModel.fromJson(block);
    } catch (_) {
      return null;
    }
  }
}
