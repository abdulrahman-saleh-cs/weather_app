import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import '../entities/entities.dart';

/// Decides what is new, what is the same alert seen again, and what is over.
///
/// Pure: no storage and no network. Give it the saved notifications and the
/// alerts the forecast shows right now, and it returns the new list.
class SyncNotifications {
  const SyncNotifications();

  /// Only the newest notifications are kept.
  static const int maxItems = 50;

  List<NotificationEntity> call({
    required List<NotificationEntity> current,
    required String cityName,
    required int utcOffsetSeconds,
    required List<AlertEntity> alerts,

    /// A real moment (UTC), not the city's wall-clock time.
    required DateTime nowUtc,
  }) {
    final cityNow = nowUtc.add(Duration(seconds: utcOffsetSeconds));
    final items = [...current];
    final claimed = <int>{}; // positions in [items] that a current alert matched
    final added = <NotificationEntity>[];

    for (final a in alerts) {
      final i = _findSame(items, claimed, cityName, a);
      if (i == null) {
        // Never seen before: a new notification.
        added.add(NotificationEntity(
          id: '${a.type.name}-${a.start.millisecondsSinceEpoch}-${nowUtc.millisecondsSinceEpoch}',
          cityName: cityName,
          utcOffsetSeconds: utcOffsetSeconds,
          alert: a,
          foundAt: nowUtc,
          notified: a.severity,
        ));
        continue;
      }
      claimed.add(i);
      items[i] = _refresh(items[i], a, utcOffsetSeconds, cityNow, nowUtc);
    }

    // Alerts of this city that the forecast no longer shows.
    for (var i = 0; i < items.length; i++) {
      final n = items[i];
      if (n.cityName == cityName && n.active && !claimed.contains(i)) {
        items[i] = n.copyWith(active: false);
      }
    }

    final all = [...added, ...items]
      ..sort((x, y) {
        final byFound = y.foundAt.compareTo(x.foundAt);
        if (byFound != 0) return byFound;
        final byStart = y.alert.start.compareTo(x.alert.start);
        return byStart != 0 ? byStart : y.id.compareTo(x.id);
      });
    return all.length > maxItems ? all.sublist(0, maxItems) : all;
  }

  /// The saved notification that describes the same alert: same city, same
  /// type and overlapping times (so a small shift in the forecast is still the
  /// same alert). Each saved notification can only be claimed once.
  int? _findSame(
    List<NotificationEntity> items,
    Set<int> claimed,
    String cityName,
    AlertEntity a,
  ) {
    for (var i = 0; i < items.length; i++) {
      if (claimed.contains(i)) continue;
      final n = items[i];
      if (n.cityName != cityName || n.alert.type != a.type) continue;
      final overlaps = n.alert.start.isBefore(a.end) && a.start.isBefore(n.alert.end);
      if (overlaps) return i;
    }
    return null;
  }

  /// Same alert again: take the latest forecast data, but only raise it as new
  /// when it is worse than anything the user was already told.
  NotificationEntity _refresh(
    NotificationEntity old,
    AlertEntity a,
    int utcOffsetSeconds,
    DateTime cityNow,
    DateTime nowUtc,
  ) {
    // An alert that already started keeps its real start (the scan only looks
    // forward from the current hour). One that has not started follows the
    // forecast.
    final started = !old.alert.start.isAfter(cityNow);
    final start = started && old.alert.start.isBefore(a.start) ? old.alert.start : a.start;

    final updated = AlertEntity(
      type: a.type,
      severity: a.severity,
      start: start,
      end: a.end,
      peak: a.peak,
      extra: a.extra,
      values: a.values,
      stripStart: a.stripStart,
    );

    final worse = a.severity.index > old.notified.index;
    return old.copyWith(
      alert: updated,
      utcOffsetSeconds: utcOffsetSeconds,
      active: true,
      notified: worse ? a.severity : null,
      foundAt: worse ? nowUtc : null,
      seen: worse ? false : null,
      read: worse ? false : null,
    );
  }
}
