import '../entities/entities.dart';

/// Drops duplicates, then sorts by start time (worst first when equal).
List<AlertEntity> tidyAlerts(List<AlertEntity> all) {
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
