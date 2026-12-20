import 'package:weather_app/features/alerts/presentation/mappers/alert_texts.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import 'package:weather_app/l10n/app_localizations.dart';

enum NotificationStatus { upcoming, activeNow, ended, noLongerExpected }

String statusLabel(AppLocalizations l, NotificationStatus s) => switch (s) {
  NotificationStatus.upcoming => l.statusUpcoming,
  NotificationStatus.activeNow => l.statusActiveNow,
  NotificationStatus.ended => l.statusEnded,
  NotificationStatus.noLongerExpected => l.statusNoLongerExpected,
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
  String whenText(AppLocalizations l) {
    final now = cityNow;
    return switch (status) {
      NotificationStatus.upcoming ||
      NotificationStatus.activeNow => alertWhen(l, alert, now),
      NotificationStatus.ended => l.endedAt(
        _dayWord(l, alert.end.subtract(const Duration(minutes: 1)), now),
        clockLabel(l, alert.end),
      ),
      NotificationStatus.noLongerExpected => l.forecastChanged,
    };
  }

  /// In the "New" part of the list: found in the last 24 hours.
  bool get isRecent =>
      DateTime.now().toUtc().difference(foundAt) < const Duration(hours: 24);
}

String _dayWord(AppLocalizations l, DateTime day, DateTime now) {
  final diff = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
  if (diff <= 0) return l.dayWordToday;
  if (diff == 1) return l.dayWordYesterday;
  return weekdayName(l, day.weekday);
}

/// "Just now", "5m", "2h", "3d", "2w" (like Facebook).
String timeAgo(AppLocalizations l, DateTime foundAt) {
  final d = DateTime.now().toUtc().difference(foundAt);
  if (d.inMinutes < 1) return l.justNow;
  if (d.inMinutes < 60) return l.timeAgoMinutes('${d.inMinutes}');
  if (d.inHours < 24) return l.timeAgoHours('${d.inHours}');
  if (d.inDays < 7) return l.timeAgoDays('${d.inDays}');
  return l.timeAgoWeeks('${d.inDays ~/ 7}');
}
