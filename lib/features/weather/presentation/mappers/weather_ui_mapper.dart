import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'package:weather_app/features/weather/domain/domain.dart';

int hourOf(String time) => int.tryParse(time.split(':').first) ?? 12;

extension HourlyUi on HourlyForecastEntity {
  bool get isNight => !isDay;
  DayPhase get phase => phaseFromHour(hourOf(time), !isNight);

  /// Pass [windKmh] only for the current hour (the API gives no hourly wind).
  WeatherCondition conditionAt({double windKmh = 0}) => conditionFromWmo(
    weatherCode,
    windKmh: windKmh,
  );
}

extension DailyUi on DailyForecastEntity {
  WeatherCondition get condition =>
      conditionFromWmo(weatherCode);
}

extension WeatherTime on WeatherEntity {
  /// Current date and time in the city (not on the phone).
  DateTime get cityNow =>
      DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));
}
