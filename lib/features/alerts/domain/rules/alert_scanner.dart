import '../entities/entities.dart';

// The generic machinery. It knows nothing about rain, wind or heat:
// the rule files tell it which hours are bad and which number to report.

const int _hoursAhead = 48;

/// Walks the next 48 hours and joins back-to-back hours into one alert.
/// An alert takes the highest severity inside its window.
List<AlertEntity> scanHours(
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

/// Turns one number into a level. Bigger is worse, unless [lowIsWorse].
AlertSeverity? grade(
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
