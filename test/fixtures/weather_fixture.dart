/// A forecast answer shaped like Open-Meteo's, built fresh for every test so a
/// test can change it freely.
Map<String, dynamic> weatherJson() {
  String two(int n) => n.toString().padLeft(2, '0');
  return {
    'utc_offset_seconds': 7200,
    'current': <String, dynamic>{
      'time': '2026-12-01T07:30',
      'temperature_2m': 12.5,
      'relative_humidity_2m': 60,
      'weather_code': 61,
      'wind_speed_10m': 9.4,
      'is_day': 1,
    },
    'hourly': <String, dynamic>{
      'time': List.generate(48, (i) => '2026-12-01T${two(i % 24)}:00'),
      'temperature_2m': List.generate(48, (i) => 10),
      'weather_code': List.generate(48, (i) => 0),
      'is_day': List.generate(48, (i) => 0),
    },
    'daily': <String, dynamic>{
      'time': <String>['2026-12-01', '2026-12-02'],
      'temperature_2m_max': <num>[18.6, 20],
      'temperature_2m_min': <num>[8.4, 9],
      'weather_code': <int>[3, 0],
      'precipitation_probability_max': <int?>[40, 0],
    },
  };
}
