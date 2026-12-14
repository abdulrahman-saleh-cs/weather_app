import 'package:equatable/equatable.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';

/// One notification: an alert the app noticed, kept as history.
class NotificationEntity extends Equatable {
  const NotificationEntity({
    required this.id,
    required this.cityName,
    required this.utcOffsetSeconds,
    required this.alert,
    required this.foundAt,
    required this.notified,
    this.seen = false,
    this.read = false,
    this.active = true,
    this.inactiveAt,
  });

  /// Unique and stable, used to find the notification again.
  final String id;

  final String cityName;

  /// The city's offset from UTC, needed to know its local time later.
  final int utcOffsetSeconds;

  /// The alert as of the latest forecast that still mentioned it.
  final AlertEntity alert;

  /// When the app first noticed it (a real moment, in UTC).
  /// Moves to "now" when the alert gets worse than before.
  final DateTime foundAt;

  /// The worst level the user has already been told about. A notification is
  /// only raised again when the alert goes above this, so a forecast that
  /// wobbles around a limit does not keep notifying.
  final AlertSeverity notified;

  /// The user opened the list after this appeared (clears the bell number).
  final bool seen;

  /// The user tapped this notification (clears its highlight).
  final bool read;

  /// The latest forecast of this city still contains this alert.
  final bool active;

  /// When the app saw that the forecast dropped this alert before it ended
  /// (UTC). Such a card ("No longer expected") is removed a day later.
  /// Null for alerts that are still expected or that simply ended.
  final DateTime? inactiveAt;

  NotificationEntity copyWith({
    AlertEntity? alert,
    int? utcOffsetSeconds,
    DateTime? foundAt,
    AlertSeverity? notified,
    bool? seen,
    bool? read,
    bool? active,
    DateTime? inactiveAt,
    bool clearInactiveAt = false,
  }) => NotificationEntity(
    id: id,
    cityName: cityName,
    utcOffsetSeconds: utcOffsetSeconds ?? this.utcOffsetSeconds,
    alert: alert ?? this.alert,
    foundAt: foundAt ?? this.foundAt,
    notified: notified ?? this.notified,
    seen: seen ?? this.seen,
    read: read ?? this.read,
    active: active ?? this.active,
    inactiveAt: clearInactiveAt ? null : (inactiveAt ?? this.inactiveAt),
  );

  @override
  List<Object?> get props => [
    id,
    cityName,
    utcOffsetSeconds,
    alert,
    foundAt,
    notified,
    seen,
    read,
    active,
    inactiveAt,
  ];
}
