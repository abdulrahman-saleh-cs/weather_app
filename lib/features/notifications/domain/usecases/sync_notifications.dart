import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import '../entities/entities.dart';

/// Decides what is new, what is the same alert seen again, and what is over.
///
/// Pure: no storage and no network. Give it the saved notifications and the
/// alerts the forecast shows right now, and it returns the new list.
class SyncNotifications {
  const SyncNotifications();

  /// Only the newest notifications are kept.
  static const int maxItems = 20;

  /// A new notification is only created for this level or above. Weaker
  /// alerts still show on the Alerts screen, they just do not fill the history.
  static const AlertSeverity minSeverity = AlertSeverity.caution;

  /// How long a finished alert stays in the list after it ended.
  static const Duration endedKeep = Duration(hours: 24);

  /// An alert that has not started yet can move this far between two
  /// forecasts and still be the same alert (it keeps its card).
  static const Duration sameAlertGap = Duration(hours: 3);

  /// How long a card that the forecast dropped stays as "No longer expected".
  static const Duration noLongerExpectedKeep = Duration(hours: 24);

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
    final claimed =
        <int>{}; // positions in [items] that a current alert matched
    final added = <NotificationEntity>[];
    final matches = _match(items, cityName, cityNow, alerts);

    for (var k = 0; k < alerts.length; k++) {
      final a = alerts[k];
      final i = matches[k];
      if (i == null) {
        // Too weak to be worth a notification.
        if (a.severity.index < minSeverity.index) continue;
        // Never seen before: a new notification.
        added.add(
          NotificationEntity(
            id: '${a.type.name}-${a.start.millisecondsSinceEpoch}-${nowUtc.millisecondsSinceEpoch}',
            cityName: cityName,
            utcOffsetSeconds: utcOffsetSeconds,
            alert: a,
            foundAt: nowUtc,
            notified: a.severity,
          ),
        );
        continue;
      }
      claimed.add(i);
      items[i] = _refresh(items[i], a, utcOffsetSeconds, cityNow, nowUtc);
    }

    // Saved cards that a current alert of the same type now covers are the same
    // alert (for example one-hour pieces of one storm that the forecast now
    // joins). They are removed, not marked "No longer expected".
    final absorbed = <int>{};
    for (var i = 0; i < items.length; i++) {
      final n = items[i];
      if (n.cityName != cityName || claimed.contains(i)) continue;
      final covered = alerts.any(
        (a) =>
            (a.type == n.alert.type ||
                // An old "heavy rain" card that is now part of a storm.
                (a.type == AlertType.thunderstorm &&
                    n.alert.type == AlertType.heavyRain)) &&
            n.alert.start.isBefore(a.end) &&
            a.start.isBefore(n.alert.end),
      );
      if (covered) absorbed.add(i);
    }

    // Alerts of this city that the forecast no longer shows. One that is
    // dropped before its time ran out starts a 24 hour clock; one that simply
    // ended is history and has no clock.
    for (var i = 0; i < items.length; i++) {
      final n = items[i];
      if (n.cityName == cityName &&
          n.active &&
          !claimed.contains(i) &&
          !absorbed.contains(i)) {
        items[i] = n.copyWith(
          active: false,
          inactiveAt: n.alert.end.isAfter(cityNow) ? nowUtc : null,
        );
      }
    }

    final kept = [
      for (var i = 0; i < items.length; i++)
        if (!absorbed.contains(i)) items[i],
    ];
    final all = [...added, ..._dropExpired(kept, nowUtc)]
      ..sort((x, y) {
        // Newest first. Cards found together (one forecast) go soonest first,
        // so "Active now" is on top.
        final byFound = y.foundAt.compareTo(x.foundAt);
        if (byFound != 0) return byFound;
        final byStart = x.alert.start.compareTo(y.alert.start);
        return byStart != 0 ? byStart : y.id.compareTo(x.id);
      });
    return all.length > maxItems ? all.sublist(0, maxItems) : all;
  }

  /// Pairs each current alert with the saved notification that describes it
  /// (alert position -> saved position). The closest pairs are matched first,
  /// so a card is never taken from the alert it fits best, and each saved
  /// notification is used only once.
  Map<int, int> _match(
    List<NotificationEntity> items,
    String cityName,
    DateTime cityNow,
    List<AlertEntity> alerts,
  ) {
    final pairs = <_Pair>[];
    for (var k = 0; k < alerts.length; k++) {
      for (var i = 0; i < items.length; i++) {
        final n = items[i];
        if (n.cityName != cityName || n.alert.type != alerts[k].type) continue;
        final d = _distance(n.alert, alerts[k], cityNow);
        if (d != null) pairs.add(_Pair(k, i, d));
      }
    }
    pairs.sort((x, y) {
      final byDistance = x.distance.compareTo(y.distance);
      if (byDistance != 0) return byDistance;
      final byAlert = x.alert.compareTo(y.alert);
      return byAlert != 0 ? byAlert : x.item.compareTo(y.item);
    });

    final matches = <int, int>{};
    final used = <int>{};
    for (final p in pairs) {
      if (matches.containsKey(p.alert) || used.contains(p.item)) continue;
      matches[p.alert] = p.item;
      used.add(p.item);
    }
    return matches;
  }

  /// How far apart two alert windows are: zero when they overlap, null when
  /// they are too far apart to be the same alert.
  ///
  /// An alert that has not started yet may move a little between forecasts
  /// (up to [sameAlertGap]). One that already started must overlap, so two
  /// separate storms in one day are never merged into one long card.
  Duration? _distance(AlertEntity saved, AlertEntity latest, DateTime cityNow) {
    if (saved.start.isBefore(latest.end) && latest.start.isBefore(saved.end)) {
      return Duration.zero;
    }
    if (!saved.start.isAfter(cityNow)) return null; // already started
    final gap = !latest.start.isBefore(saved.end)
        ? latest.start.difference(saved.end)
        : saved.start.difference(latest.end);
    return gap <= sameAlertGap ? gap : null;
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
    final start = started && old.alert.start.isBefore(a.start)
        ? old.alert.start
        : a.start;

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
      clearInactiveAt: true, // it is expected again
      notified: worse ? a.severity : null,
      foundAt: worse ? nowUtc : null,
      seen: worse ? false : null,
      read: worse ? false : null,
    );
  }

  /// Removes cards that are over: a finished alert a day after it ended, and
  /// a "No longer expected" card a day after the forecast dropped it. A
  /// dropped card saved by an older version of the app has no time yet, so
  /// its day starts now.
  List<NotificationEntity> _dropExpired(
    List<NotificationEntity> items,
    DateTime nowUtc,
  ) {
    final kept = <NotificationEntity>[];
    for (final n in items) {
      // Each card uses its own city's clock (alert times are wall-clock).
      final itsNow = nowUtc.add(Duration(seconds: n.utcOffsetSeconds));
      if (itsNow.difference(n.alert.end) >= endedKeep) continue;
      if (n.active) {
        kept.add(n);
        continue;
      }
      final since = n.inactiveAt;
      if (since != null) {
        if (nowUtc.difference(since) < noLongerExpectedKeep) kept.add(n);
        continue;
      }
      final cityNow = nowUtc.add(Duration(seconds: n.utcOffsetSeconds));
      kept.add(
        n.alert.end.isAfter(cityNow) ? n.copyWith(inactiveAt: nowUtc) : n,
      );
    }
    return kept;
  }
}

/// One possible match: current alert [alert] and saved notification [item].
class _Pair {
  const _Pair(this.alert, this.item, this.distance);

  final int alert;
  final int item;
  final Duration distance;
}
