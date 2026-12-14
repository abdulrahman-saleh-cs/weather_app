import '../entities/entities.dart';

// The generic machinery. It knows nothing about rain, wind or heat:
// the rule files tell it which hours are bad and which number to report.

const int _hoursAhead = 48;

/// How many hours in a row may be missing inside one alert. The forecast often
/// flips for a single hour (for example "thunderstorm" to "rain" and back);
/// that is still the same storm, not a new alert.
const int _maxGapHours = 2;

/// Walks the next 48 hours and joins matching hours into one alert. Hours that
/// are back to back are joined, and so are hours with a gap of up to
/// [_maxGapHours] missing hours between them. An alert takes the highest
/// severity inside its window and ends at its last matching hour.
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
  var lastHit = 0; // the last hour that really matched

  void close(int last) {
    final start = first;
    if (start == null) return;
    final lo = start > 0 ? start - 1 : start;
    final hi = last < s.length - 1 ? last + 1 : last;
    result.add(
      AlertEntity(
        type: type,
        severity: worst,
        start: s.times[start],
        end: s.times[last].add(const Duration(hours: 1)),
        peak: metric(peakAt) ?? 0,
        extra: extra?.call(peakAt),
        values: [for (var k = lo; k <= hi; k++) metric(k) ?? 0],
        stripStart: s.times[lo],
      ),
    );
    first = null;
  }

  for (var i = 0; i < s.length; i++) {
    final t = s.times[i];
    final inside = !t.isBefore(from) && t.isBefore(until);
    final severity = inside ? severityAt(i) : null;

    if (severity == null) {
      // A short gap does not end the alert, a longer one does. Either way the
      // alert ends at its last real hour, not at the gap.
      if (first != null && i - lastHit > _maxGapHours) close(lastHit);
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
    lastHit = i;
  }
  if (first != null) close(lastHit);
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
