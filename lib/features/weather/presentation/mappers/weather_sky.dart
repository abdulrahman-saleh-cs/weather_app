import 'package:weather_app/core/weather_ui/weather_ui.dart';
import '../manager/weather_state.dart';
import 'weather_ui_mapper.dart';

/// The sky for the hour the user has selected.
///
/// [isNow] is true when that hour is the city's current hour. Only then is the
/// sky worth remembering for the next launch, and only then is the wind known
/// (so only the current hour can become "windy").
({WeatherCondition condition, DayPhase phase, bool isNow}) skyFor(
  WeatherSuccess state,
) {
  final weather = state.weather;
  final hour = weather.hourlyForecast[state.selectedHour];
  final isNow = hourOf(hour.time) == weather.cityNow.hour;
  final condition = hour.conditionAt(windKmh: isNow ? weather.windSpeed : 0);
  return (condition: condition, phase: hour.phase, isNow: isNow);
}
