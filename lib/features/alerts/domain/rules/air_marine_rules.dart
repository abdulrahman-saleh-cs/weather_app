import '../entities/entities.dart';
import 'alert_scanner.dart';

/// Rules 20-21. Only used when the air-quality service returned data.
List<AlertEntity> airAlerts(DateTime now, HourlySeries s) => [
      // 20. Dust or sandstorm (µg/m³).
      ...scanHours(
        s,
        now,
        AlertType.dust,
        (i) => grade(s.at('dust', i), notice: 100, caution: 300, severe: 600),
        (i) => s.at('dust', i),
      ),
      // 21. Air quality (US index).
      ...scanHours(
        s,
        now,
        AlertType.airQuality,
        (i) => grade(s.at('us_aqi', i), notice: 101, caution: 151, severe: 201),
        (i) => s.at('us_aqi', i),
      ),
    ];

/// Rule 22. Only used when the sea service returned data (not inland cities).
List<AlertEntity> marineAlerts(DateTime now, HourlySeries s) => [
      // 22. High waves (metres).
      ...scanHours(
        s,
        now,
        AlertType.highWaves,
        (i) => grade(s.at('wave_height', i), notice: 2, caution: 3, severe: 5),
        (i) => s.at('wave_height', i),
      ),
    ];
