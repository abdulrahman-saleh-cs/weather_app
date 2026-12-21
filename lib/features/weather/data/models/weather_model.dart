import 'package:weather_app/features/weather/domain/entities/entities.dart';
import 'package:weather_app/core/utils/utils.dart';

import 'daily_forecast_model.dart';
import 'hourly_forecast_model.dart';

class WeatherModel extends WeatherEntity {
  const WeatherModel({
    required super.cityName,
    required super.temperature,
    required super.condition,
    required super.tempMax,
    required super.tempMin,
    required super.humidity,
    required super.windSpeed,
    required super.rainChance,
    required super.hourlyForecast,
    required super.dailyForecast,
    required super.weatherCode,
    required super.isDay,
    required super.image,
    required super.utcOffsetSeconds,
    super.savedAt,
  });

  factory WeatherModel.fromJson(
    Map<String, dynamic> json,
    String cityName, {
    DateTime? savedAt,
  }) {
    final current = json['current'];
    final daily = json['daily'];
    final hourly = json['hourly'];

    return WeatherModel(
      cityName: cityName,
      temperature: (current['temperature_2m'] as num).toDouble(),
      condition: _mapWeatherCodeToCondition(current['weather_code']),
      tempMax: (daily['temperature_2m_max'][0] as num).toDouble(),
      tempMin: (daily['temperature_2m_min'][0] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      rainChance: _firstInt(daily['precipitation_probability_max']),
      hourlyForecast: _parseHourly(hourly, current),
      dailyForecast: _parseDaily(daily),
      weatherCode: current['weather_code'] as int,
      isDay: current['is_day'] == 1,
      image: WeatherCodeMapper.image(
        current['weather_code'] as int,
        isDay: current['is_day'] == 1,
      ),
      utcOffsetSeconds:
          (json['utc_offset_seconds'] as num?)?.toInt() ??
          DateTime.now().timeZoneOffset.inSeconds,
      savedAt: savedAt,
    );
  }

  /// The first value of a list from the weather service as a whole number, or
  /// null when there is none. The chance of precipitation can be left empty
  /// for some places, and that must not break the whole screen.
  static int? _firstInt(dynamic list) {
    if (list is! List || list.isEmpty) return null;
    final value = list.first;
    return value is num ? value.toInt() : null;
  }

  static String _mapWeatherCodeToCondition(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1 || code == 2) return 'Partly cloudy';
    if (code == 3) return 'Cloudy';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Unknown';
  }

  static List<HourlyForecastModel> _parseHourly(
    Map<String, dynamic> hourly,
    Map<String, dynamic> current,
  ) {
    final times = hourly['time'] as List;
    final temps = hourly['temperature_2m'] as List;
    final codes = hourly['weather_code'] as List;
    final isDay = hourly['is_day'] as List;

    // "current.time" is the city's own clock, e.g. 2026-12-01T07:30.
    final nowHour = int.tryParse(
      current['time'].toString().split('T').last.split(':').first,
    );

    return List.generate(24, (i) {
      final time = times[i].toString().split('T').last;
      // The slot of the current hour uses the live reading, which is newer
      // than the hourly forecast (they can disagree around sunrise and sunset).
      final isNow = int.tryParse(time.split(':').first) == nowHour;
      final temp = (isNow ? current['temperature_2m'] : temps[i]) as num;
      final code = (isNow ? current['weather_code'] : codes[i]) as int;
      final day = (isNow ? current['is_day'] : isDay[i]) == 1;

      return HourlyForecastModel(
        time: time,
        temperature: temp.toDouble(),
        weatherCode: code,
        isDay: day,
        image: WeatherCodeMapper.image(code, isDay: day),
      );
    });
  }

  static List<DailyForecastModel> _parseDaily(Map<String, dynamic> daily) {
    final times = daily['time'] as List;
    final maxTemps = daily['temperature_2m_max'] as List;
    final minTemps = daily['temperature_2m_min'] as List;
    final codes = daily['weather_code'] as List;

    return List.generate(
      times.length,
      (i) => DailyForecastModel(
        day: times[i].toString(),
        maxTemp: (maxTemps[i] as num).round(),
        minTemp: (minTemps[i] as num).round(),
        image: WeatherCodeMapper.image(codes[i] as int),
        weatherCode: codes[i] as int,
      ),
    );
  }
}
