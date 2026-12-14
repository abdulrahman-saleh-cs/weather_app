import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';

/// The city in these tests is 2 hours ahead of UTC.
const offset = 7200;

const syncNotifications = SyncNotifications();

/// City wall-clock time on 12 Dec 2026, stored as UTC (the way the app does it).
DateTime at(int hour, {int day = 12}) => DateTime.utc(2026, 12, day, hour);

/// A real moment (UTC) at which the city's clock shows [hour]:[minute].
DateTime nowAt(int hour, {int minute = 0, int day = 12}) =>
    DateTime.utc(2026, 12, day, hour, minute).subtract(const Duration(seconds: offset));

AlertEntity alert(AlertType type, AlertSeverity severity, DateTime start, DateTime end) =>
    AlertEntity(type: type, severity: severity, start: start, end: end, peak: 10, stripStart: start);

List<NotificationEntity> run(
  List<NotificationEntity> current,
  List<AlertEntity> alerts,
  DateTime now, {
  String city = 'Benghazi',
}) =>
    syncNotifications(
      current: current,
      cityName: city,
      utcOffsetSeconds: offset,
      alerts: alerts,
      nowUtc: now,
    );

List<NotificationEntity> readAll(List<NotificationEntity> items) =>
    [for (final n in items) n.copyWith(seen: true, read: true)];

void main() {
  group('SyncNotifications', () {
    test('a new alert becomes an unseen, unread, active notification', () {
      final items = run(
        const [],
        [
          alert(AlertType.wind, AlertSeverity.caution, at(14), at(18)),
          alert(AlertType.heavyRain, AlertSeverity.severe, at(20), at(23)),
        ],
        nowAt(10),
      );
      expect(items.length, 2);
      expect(items.every((n) => !n.seen && !n.read && n.active), isTrue);
    });

    test('the same alerts again do not create anything new', () {
      final alerts = [alert(AlertType.wind, AlertSeverity.caution, at(14), at(18))];
      final first = readAll(run(const [], alerts, nowAt(10)));
      final second = run(first, alerts, nowAt(10, minute: 30));
      expect(second.length, 1);
      expect(second.first.seen, isTrue);
      expect(second.first.read, isTrue);
    });

    test('a shifted start is still the same alert and follows the forecast', () {
      final first = readAll(run(
        const [],
        [alert(AlertType.wind, AlertSeverity.caution, at(14), at(18))],
        nowAt(10),
      ));
      final second = run(
        first,
        [alert(AlertType.wind, AlertSeverity.caution, at(15), at(18))],
        nowAt(11),
      );
      expect(second.length, 1);
      expect(second.first.alert.start, at(15));
      expect(second.first.seen, isTrue);
    });

    test('an alert that already started keeps its real start', () {
      final first = run(
        const [],
        [alert(AlertType.wind, AlertSeverity.caution, at(15), at(18))],
        nowAt(14),
      );
      // At 16:20 the forecast only looks forward, so it says "starts 16:00".
      final second = run(
        first,
        [alert(AlertType.wind, AlertSeverity.caution, at(16), at(18))],
        nowAt(16, minute: 20),
      );
      expect(second.length, 1);
      expect(second.first.alert.start, at(15));
    });

    test('an alert that gets worse notifies again, but only once per level', () {
      var items = readAll(run(
        const [],
        [alert(AlertType.wind, AlertSeverity.caution, at(15), at(18))],
        nowAt(10),
      ));

      // caution -> severe: notified again.
      items = run(
        items,
        [alert(AlertType.wind, AlertSeverity.severe, at(15), at(19))],
        nowAt(11),
      );
      expect(items.length, 1);
      expect(items.first.seen, isFalse);
      expect(items.first.read, isFalse);
      expect(items.first.notified, AlertSeverity.severe);

      // The user reads it, the forecast eases, then goes back to severe:
      // the user was already told about "severe", so it stays quiet.
      items = readAll(items);
      items = run(
        items,
        [alert(AlertType.wind, AlertSeverity.caution, at(15), at(19))],
        nowAt(12),
      );
      items = run(
        items,
        [alert(AlertType.wind, AlertSeverity.severe, at(15), at(19))],
        nowAt(13),
      );
      expect(items.length, 1);
      expect(items.first.seen, isTrue);
      expect(items.first.read, isTrue);
    });

    test('an alert that disappears is kept as history, and can come back', () {
      final alerts = [alert(AlertType.wind, AlertSeverity.caution, at(16), at(20))];
      var items = run(const [], alerts, nowAt(10));

      items = run(items, const [], nowAt(11));
      expect(items.length, 1);
      expect(items.first.active, isFalse);

      items = run(items, alerts, nowAt(12));
      expect(items.length, 1);
      expect(items.first.active, isTrue);
    });

    test('two separate episodes of the same type are two notifications', () {
      final items = run(
        const [],
        [
          alert(AlertType.heavyRain, AlertSeverity.caution, at(9), at(11)),
          alert(AlertType.heavyRain, AlertSeverity.caution, at(20), at(22)),
        ],
        nowAt(8),
      );
      expect(items.length, 2);
      expect(items.map((n) => n.id).toSet().length, 2);
    });

    test("another city's notifications are left alone", () {
      final tripoli = run(
        const [],
        [alert(AlertType.heat, AlertSeverity.caution, at(12), at(16))],
        nowAt(8),
        city: 'Tripoli',
      );
      final items = run(tripoli, const [], nowAt(9));
      expect(items.length, 1);
      expect(items.first.cityName, 'Tripoli');
      expect(items.first.active, isTrue);
    });

    test('only the newest 50 are kept', () {
      var items = <NotificationEntity>[];
      for (var k = 0; k < 60; k++) {
        final start = DateTime.utc(2026, 1, 1).add(Duration(days: k));
        items = run(
          items,
          [alert(AlertType.wind, AlertSeverity.notice, start, start.add(const Duration(hours: 2)))],
          DateTime.utc(2026, 12, 12, 8).add(Duration(minutes: k)),
        );
      }
      expect(items.length, SyncNotifications.maxItems);
    });
  });
}
