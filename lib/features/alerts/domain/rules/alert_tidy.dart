import '../entities/entities.dart';

/// Drops duplicates, then sorts by start time (worst first when equal).
List<AlertEntity> tidyAlerts(List<AlertEntity> all) {
  bool overlaps(AlertEntity a, AlertEntity b) =>
      a.start.isBefore(b.end) && b.start.isBefore(a.end);

  // A thunderstorm with heavy rain is one event, so one alert: the storm
  // takes the rain's amount, the longer window and the worse level.
  final absorbedRain = <AlertEntity>{};
  final merged = [
    for (final a in all)
      if (a.type != AlertType.thunderstorm)
        a
      else
        () {
          var storm = a;
          for (final r in all) {
            if (r.type != AlertType.heavyRain || !overlaps(a, r)) continue;
            absorbedRain.add(r);
            final earlier = r.start.isBefore(storm.start);
            storm = AlertEntity(
              type: storm.type,
              severity: r.severity.index > storm.severity.index
                  ? r.severity
                  : storm.severity,
              start: earlier ? r.start : storm.start,
              end: r.end.isAfter(storm.end) ? r.end : storm.end,
              peak: storm.peak,
              extra: r.peak > (storm.extra ?? 0) ? r.peak : storm.extra,
              values: storm.values,
              stripStart: storm.stripStart,
            );
          }
          return storm;
        }(),
  ]..removeWhere(absorbedRain.contains);

  bool hidden(AlertEntity a) => merged.any((b) {
    if (!overlaps(a, b)) return false;
    return switch (a.type) {
      AlertType.fog => b.type == AlertType.lowVisibility,
      AlertType.rainLikely => b.type == AlertType.heavyRain,
      AlertType.snow => b.type == AlertType.heavySnowfall,
      _ => false,
    };
  });

  return [
    for (final a in merged)
      if (!hidden(a)) a,
  ]..sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    return byStart != 0
        ? byStart
        : b.severity.index.compareTo(a.severity.index);
  });
}
