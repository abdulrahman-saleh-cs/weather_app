import '../entities/entities.dart';
import 'alert_scanner.dart';

const _stormCodes = <int, AlertSeverity>{
  95: AlertSeverity.caution,
  96: AlertSeverity.severe,
  99: AlertSeverity.severe,
};
const _snowCodes = <int, AlertSeverity>{
  71: AlertSeverity.notice,
  73: AlertSeverity.notice,
  75: AlertSeverity.caution,
  77: AlertSeverity.notice,
  85: AlertSeverity.notice,
  86: AlertSeverity.caution,
};
const _freezingCodes = <int, AlertSeverity>{
  56: AlertSeverity.caution,
  57: AlertSeverity.severe,
  66: AlertSeverity.caution,
  67: AlertSeverity.severe,
};
const _fogCodes = <int, AlertSeverity>{
  45: AlertSeverity.notice,
  48: AlertSeverity.notice,
};

/// Rules 1-19: everything that comes from the main forecast.
/// To change a limit, change the number next to its rule.
List<AlertEntity> forecastAlerts(DateTime now, HourlySeries s) {
  double? f(String field, int i) => s.at(field, i);
  int? code(int i) => f('weather_code', i)?.round();
  double? temp(int i) => f('temperature_2m', i);
  double? gust(int i) => _maxOf(f('wind_gusts_10m', i), f('wind_speed_10m', i));

  // Everything that falls: rain, showers and snow (as water).
  double precipitation(int i) => f('precipitation', i) ?? 0;

  // Liquid rain only. "precipitation" also counts snow, so using it for the
  // rain alerts made "Heavy rain" and "Lots of rain" fire during snowfall.
  double rain(int i) {
    final liquid = f('rain', i);
    final showers = f('showers', i);
    if (liquid != null || showers != null) return (liquid ?? 0) + (showers ?? 0);
    // No rain figures for this hour: when it snows none of it is rain,
    // otherwise all of it is.
    return (f('snowfall', i) ?? 0) > 0 ? 0 : precipitation(i);
  }

  // Wet roads, of any kind (this one is meant to include snow).
  bool wet(int i) => precipitation(i) > 0.1 || (f('snowfall', i) ?? 0) > 0;

  double rainLast24h(int i) {
    var sum = 0.0;
    for (var k = i - 23; k <= i; k++) {
      if (k >= 0) sum += rain(k);
    }
    return sum;
  }

  // Same hour, one day earlier (so the normal day/night cycle is ignored).
  double? change24h(int i) {
    final a = temp(i);
    final b = temp(i - 24);
    return (a == null || b == null) ? null : a - b;
  }

  double? pressureDrop3h(int i) {
    final before = f('pressure_msl', i - 3);
    final after = f('pressure_msl', i);
    return (before == null || after == null) ? null : before - after;
  }

  List<AlertEntity> scan(
    AlertType type,
    AlertSeverity? Function(int i) severityAt,
    double? Function(int i) metric, {
    bool lowIsWorse = false,
    double? Function(int i)? extra,
  }) => scanHours(
    s,
    now,
    type,
    severityAt,
    metric,
    lowIsWorse: lowIsWorse,
    extra: extra,
  );

  return [
    // 1. Wind (steady wind counts too: gusts are never lower than it).
    ...scan(
      AlertType.wind,
      (i) => grade(gust(i), notice: 40, caution: 55, severe: 75),
      gust,
    ),
    // 2. Rain likely.
    ...scan(
      AlertType.rainLikely,
      (i) => (f('precipitation_probability', i) ?? 0) >= 60 && rain(i) >= 0.3
          ? AlertSeverity.notice
          : null,
      (i) => f('precipitation_probability', i),
      extra: rain,
    ),
    // 3. Heavy rain (mm per hour).
    ...scan(
      AlertType.heavyRain,
      (i) => grade(rain(i), caution: 5, severe: 15),
      rain,
    ),
    // 4. Lots of rain (total over 24 hours).
    ...scan(
      AlertType.lotsOfRain,
      (i) => grade(rainLast24h(i), caution: 50, severe: 100),
      rainLast24h,
    ),
    // 5. Thunderstorm.
    ...scan(
      AlertType.thunderstorm,
      (i) => _stormCodes[code(i)],
      (i) => f('weather_code', i),
    ),
    // 6. Storm potential (CAPE).
    ...scan(
      AlertType.stormPotential,
      (i) =>
          (f('cape', i) ?? 0) >= 1500 &&
              (f('precipitation_probability', i) ?? 0) >= 40
          ? AlertSeverity.notice
          : null,
      (i) => f('cape', i),
    ),
    // 7. Snow.
    ...scan(
      AlertType.snow,
      (i) => _snowCodes[code(i)],
      (i) => f('weather_code', i),
    ),
    // 8. Heavy snowfall (cm per hour).
    ...scan(
      AlertType.heavySnowfall,
      (i) => grade(f('snowfall', i), caution: 2, severe: 5),
      (i) => f('snowfall', i),
    ),
    // 9. Freezing rain.
    ...scan(
      AlertType.freezingRain,
      (i) => _freezingCodes[code(i)],
      (i) => f('weather_code', i),
    ),
    // 10. Icy roads: 1 degree or below with rain or snow.
    ...scan(
      AlertType.icyRoads,
      (i) {
        final t = temp(i);
        return t != null && t <= 1 && wet(i) ? AlertSeverity.caution : null;
      },
      temp,
      lowIsWorse: true,
    ),
    // 11. Cold.
    ...scan(
      AlertType.cold,
      (i) => grade(temp(i), caution: 0, severe: -10, lowIsWorse: true),
      temp,
      lowIsWorse: true,
    ),
    // 12. Heat.
    ...scan(
      AlertType.heat,
      (i) => grade(temp(i), caution: 35, severe: 40),
      temp,
    ),
    // 13. Feels-like extremes (peak is the size, extra keeps the sign).
    ...scan(
      AlertType.feelsLike,
      (i) {
        final v = f('apparent_temperature', i);
        if (v == null) return null;
        if (v <= -25 || v >= 45) return AlertSeverity.severe;
        if (v <= -10 || v >= 38) return AlertSeverity.caution;
        return null;
      },
      (i) => f('apparent_temperature', i)?.abs(),
      extra: (i) => f('apparent_temperature', i),
    ),
    // 14. Sudden temperature swing (peak is the size, extra keeps the sign).
    ...scan(
      AlertType.tempSwing,
      (i) => grade(change24h(i)?.abs(), notice: 10, caution: 15),
      (i) => change24h(i)?.abs(),
      extra: change24h,
    ),
    // 15. Warm night: 25 degrees or more between 9 PM and 6 AM.
    ...scan(
      AlertType.warmNight,
      (i) {
        final h = s.times[i].hour;
        final t = temp(i);
        return (h >= 21 || h <= 6) && t != null && t >= 25
            ? AlertSeverity.notice
            : null;
      },
      temp,
      lowIsWorse: true,
    ),
    // 16. Fog.
    ...scan(
      AlertType.fog,
      (i) => _fogCodes[code(i)],
      (i) => f('weather_code', i),
    ),
    // 17. Low visibility (metres).
    ...scan(
      AlertType.lowVisibility,
      (i) => grade(
        f('visibility', i),
        notice: 1000,
        caution: 200,
        severe: 50,
        lowIsWorse: true,
      ),
      (i) => f('visibility', i),
      lowIsWorse: true,
    ),
    // 18. UV, daytime only.
    ...scan(
      AlertType.uv,
      (i) => (f('is_day', i) ?? 0) >= 1
          ? grade(f('uv_index', i), notice: 6, caution: 8, severe: 11)
          : null,
      (i) => f('uv_index', i),
    ),
    // 19. Fast-falling pressure (hPa in 3 hours).
    ...scan(
      AlertType.pressureDrop,
      (i) => grade(pressureDrop3h(i), notice: 6, caution: 10),
      pressureDrop3h,
    ),
  ];
}

double? _maxOf(double? a, double? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a > b ? a : b;
}
