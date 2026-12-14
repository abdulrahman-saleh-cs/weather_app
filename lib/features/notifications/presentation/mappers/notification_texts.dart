import 'package:weather_app/features/alerts/presentation/mappers/alert_texts.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';

enum NotificationStatus { upcoming, activeNow, ended, noLongerExpected }

String statusLabel(NotificationStatus s) => switch (s) {
      NotificationStatus.upcoming => 'Upcoming',
      NotificationStatus.activeNow => 'Active now',
      NotificationStatus.ended => 'Ended',
      NotificationStatus.noLongerExpected => 'No longer expected',
    };

extension NotificationUi on NotificationEntity {
  /// Current date and time in the notification's city (not on the phone).
  DateTime get cityNow =>
      DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));

  NotificationStatus get status {
    final now = cityNow;
    if (!alert.end.isAfter(now)) return NotificationStatus.ended;
    if (!active) return NotificationStatus.noLongerExpected;
    if (alert.start.isAfter(now)) return NotificationStatus.upcoming;
    return NotificationStatus.activeNow;
  }

  bool get isOver =>
      status == NotificationStatus.ended ||
      status == NotificationStatus.noLongerExpected;

  /// "Until 7 PM", "Today, 2 PM – 7 PM", "Ended today, 7 PM", ...
  String get whenText {
    final now = cityNow;
    return switch (status) {
      NotificationStatus.upcoming || NotificationStatus.activeNow =>
        alertWhen(alert, now),
      NotificationStatus.ended =>
        'Ended ${_dayWord(alert.end.subtract(const Duration(minutes: 1)), now)}, ${clockLabel(alert.end)}',
      NotificationStatus.noLongerExpected => 'The forecast changed',
    };
  }

  /// In the "New" part of the list: found in the last 24 hours.
  bool get isRecent =>
      DateTime.now().toUtc().difference(foundAt) < const Duration(hours: 24);
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _dayWord(DateTime day, DateTime now) {
  final diff = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(day.year, day.month, day.day))
      .inDays;
  if (diff <= 0) return 'today';
  if (diff == 1) return 'yesterday';
  return _weekdays[day.weekday - 1];
}

/// "Just now", "5m", "2h", "3d", "2w" (like Facebook).
String timeAgo(DateTime foundAt) {
  final d = DateTime.now().toUtc().difference(foundAt);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  if (d.inDays < 7) return '${d.inDays}d';
  return '${d.inDays ~/ 7}w';
}
