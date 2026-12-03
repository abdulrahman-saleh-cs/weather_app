import '../entities/entities.dart';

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

/// Turns hourly forecast numbers into alerts for the next 48 hours.
/// Changing a rule means changing one number below.
class AlertEngine {
  const AlertEngine._();

  static const int _hoursAhead = 48;

  /// [now] is the city's current time (wall-clock, as UTC).
  static List<AlertEntity> build({
    required DateTime now,
    required HourlySeries forecast,
    HourlySeries? air,
    HourlySeries? marine,
  }) {
    final all = [
      ..._forecastAlerts(now, forecast),
      if (air != null) ..._airAlerts(now, air),
      if (marine != null) ..._marineAlerts(now, marine),
    ];
    return _tidy(all);
  }

  static List<AlertEntity> _forecastAlerts(DateTime now, HourlySeries s) {
    double? f(String field, int i) => s.at(field, i);
    int? code(int i) => f('weather_code', i)?.round();
    double? temp(int i) => f('temperature_2m', i);
    double? gust(int i) =>
        _maxOf(f('wind_gusts_10m', i), f('wind_speed_10m', i));
    double rain(int i) => f('precipitation', i) ?? 0;
    bool wet(int i) => rain(i) > 0.1 || (f('snowfall', i) ?? 0) > 0;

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
    }) =>
        _scan(s, now, type, severityAt, metric,
            lowIsWorse: lowIsWorse, extra: extra);

    return [
      // 1. Wind (steady wind counts too: gusts are never lower than it).
      ...scan(
        AlertType.wind,
        (i) => _grade(gust(i), notice: 40, caution: 55, severe: 75),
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
        (i) => _grade(rain(i), caution: 5, severe: 15),
        rain,
      ),
      // 4. Lots of rain (total over 24 hours).
      ...scan(
        AlertType.lotsOfRain,
        (i) => _grade(rainLast24h(i), caution: 50, severe: 100),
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
        (i) => (f('cape', i) ?? 0) >= 1500 &&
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
        (i) => _grade(f('snowfall', i), caution: 2, severe: 5),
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
        (i) => _grade(temp(i), caution: 0, severe: -10, lowIsWorse: true),
        temp,
        lowIsWorse: true,
      ),
      // 12. Heat.
      ...scan(
        AlertType.heat,
        (i) => _grade(temp(i), caution: 35, severe: 40),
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
        (i) => _grade(change24h(i)?.abs(), notice: 10, caution: 15),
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
        (i) => _grade(f('visibility', i),
            notice: 1000, caution: 200, severe: 50, lowIsWorse: true),
        (i) => f('visibility', i),
        lowIsWorse: true,
      ),
      // 18. UV, daytime only.
      ...scan(
        AlertType.uv,
        (i) => (f('is_day', i) ?? 0) >= 1
            ? _grade(f('uv_index', i), notice: 6, caution: 8, severe: 11)
            : null,
        (i) => f('uv_index', i),
      ),
      // 19. Fast-falling pressure (hPa in 3 hours).
      ...scan(
        AlertType.pressureDrop,
        (i) => _grade(pressureDrop3h(i), notice: 6, caution: 10),
        pressureDrop3h,
      ),
    ];
  }

  static List<AlertEntity> _airAlerts(DateTime now, HourlySeries s) => [
        // 20. Dust or sandstorm (µg/m³).
        ..._scan(
          s,
          now,
          AlertType.dust,
          (i) => _grade(s.at('dust', i), notice: 100, caution: 300, severe: 600),
          (i) => s.at('dust', i),
        ),
        // 21. Air quality (US index).
        ..._scan(
          s,
          now,
          AlertType.airQuality,
          (i) => _grade(s.at('us_aqi', i), notice: 101, caution: 151, severe: 201),
          (i) => s.at('us_aqi', i),
        ),
      ];

  static List<AlertEntity> _marineAlerts(DateTime now, HourlySeries s) => [
        // 22. High waves (metres).
        ..._scan(
          s,
          now,
          AlertType.highWaves,
          (i) => _grade(s.at('wave_height', i), notice: 2, caution: 3, severe: 5),
          (i) => s.at('wave_height', i),
        ),
      ];

  /// Walks the next 48 hours and joins back-to-back hours into one alert.
  /// An alert takes the highest severity inside its window.
  static List<AlertEntity> _scan(
    HourlySeries s,
    DateTime now,
    AlertType type,
    AlertSeverity? Function(int i) severityAt,
    double? Function(int i) metric, {
    bool lowIsWorse = false,
    double? Function(int i)? extra,
  }) {
    final from = DateTime.utc(now.year, now.month, now.day, now.hour);
    final until = from.add(const Duration(hours: _hoursAhead));
    final result = <AlertEntity>[];

    int? first;
    var worst = AlertSeverity.notice;
    var peakAt = 0;

    void close(int last) {
      final start = first;
      if (start == null) return;
      final lo = start > 0 ? start - 1 : start;
      final hi = last < s.length - 1 ? last + 1 : last;
      result.add(AlertEntity(
        type: type,
        severity: worst,
        start: s.times[start],
        end: s.times[last].add(const Duration(hours: 1)),
        peak: metric(peakAt) ?? 0,
        extra: extra?.call(peakAt),
        values: [for (var k = lo; k <= hi; k++) metric(k) ?? 0],
        stripStart: s.times[lo],
      ));
      first = null;
    }

    for (var i = 0; i < s.length; i++) {
      final t = s.times[i];
      final inside = !t.isBefore(from) && t.isBefore(until);
      final severity = inside ? severityAt(i) : null;

      if (severity == null) {
        if (first != null) close(i - 1);
        continue;
      }
      if (first == null) {
        first = i;
        worst = severity;
        peakAt = i;
      } else {
        if (severity.index > worst.index) worst = severity;
        final m = metric(i);
        final p = metric(peakAt);
        if (m != null && (p == null || (lowIsWorse ? m < p : m > p))) {
          peakAt = i;
        }
      }
    }
    if (first != null) close(s.length - 1);
    return result;
  }

  static AlertSeverity? _grade(
    double? v, {
    double? notice,
    double? caution,
    double? severe,
    bool lowIsWorse = false,
  }) {
    if (v == null) return null;
    bool hit(double? limit) =>
        limit != null && (lowIsWorse ? v <= limit : v >= limit);
    if (hit(severe)) return AlertSeverity.severe;
    if (hit(caution)) return AlertSeverity.caution;
    if (hit(notice)) return AlertSeverity.notice;
    return null;
  }

  static double? _maxOf(double? a, double? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a > b ? a : b;
  }

  /// Drops duplicates, then sorts by start time (worst first when equal).
  static List<AlertEntity> _tidy(List<AlertEntity> all) {
    bool overlaps(AlertEntity a, AlertEntity b) =>
        a.start.isBefore(b.end) && b.start.isBefore(a.end);

    bool hidden(AlertEntity a) => all.any((b) {
          if (!overlaps(a, b)) return false;
          return switch (a.type) {
            AlertType.fog => b.type == AlertType.lowVisibility,
            AlertType.rainLikely => b.type == AlertType.heavyRain,
            AlertType.snow => b.type == AlertType.heavySnowfall,
            _ => false,
          };
        });

    return [for (final a in all) if (!hidden(a)) a]
      ..sort((a, b) {
        final byStart = a.start.compareTo(b.start);
        return byStart != 0
            ? byStart
            : b.severity.index.compareTo(a.severity.index);
      });
  }
}
