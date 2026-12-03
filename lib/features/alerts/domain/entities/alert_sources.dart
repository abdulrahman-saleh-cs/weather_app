/// Hourly numbers from one forecast service, by field name.
class HourlySeries {
  const HourlySeries(this.times, this.fields);

  /// City wall-clock times, stored as UTC.
  final List<DateTime> times;
  final Map<String, List<double?>> fields;

  int get length => times.length;

  double? at(String field, int i) {
    final list = fields[field];
    if (list == null || i < 0 || i >= list.length) return null;
    return list[i];
  }
}

/// Everything the alert rules need for one city.
class AlertSources {
  const AlertSources({
    required this.now,
    required this.utcOffsetSeconds,
    required this.forecast,
    this.air,
    this.marine,
  });

  /// The city's current time (wall-clock, stored as UTC).
  final DateTime now;
  final int utcOffsetSeconds;
  final HourlySeries forecast;

  /// Null when the air-quality service had no data.
  final HourlySeries? air;

  /// Null when the sea service had no data (inland cities).
  final HourlySeries? marine;
}
