import '../entities/entities.dart';
import 'air_marine_rules.dart';
import 'alert_tidy.dart';
import 'forecast_rules.dart';

/// Turns hourly forecast numbers into alerts for the next 48 hours.
///
/// This file only puts the pieces together:
///  - forecast_rules.dart    rules 1-19 (wind, rain, snow, heat, fog, ...)
///  - air_marine_rules.dart  rules 20-22 (dust, air quality, waves)
///  - alert_scanner.dart     joins bad hours into one alert, grades numbers
///  - alert_tidy.dart        removes duplicates and sorts
class AlertEngine {
  const AlertEngine._();

  /// [now] is the city's current time (wall-clock, as UTC).
  static List<AlertEntity> build({
    required DateTime now,
    required HourlySeries forecast,
    HourlySeries? air,
    HourlySeries? marine,
  }) {
    final all = [
      ...forecastAlerts(now, forecast),
      if (air != null) ...airAlerts(now, air),
      if (marine != null) ...marineAlerts(now, marine),
    ];
    return tidyAlerts(all);
  }
}
