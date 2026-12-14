import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.cityName,
    required super.utcOffsetSeconds,
    required super.alert,
    required super.foundAt,
    required super.notified,
    super.seen,
    super.read,
    super.active,
    super.inactiveAt,
  });

  factory NotificationModel.fromEntity(NotificationEntity e) =>
      NotificationModel(
        id: e.id,
        cityName: e.cityName,
        utcOffsetSeconds: e.utcOffsetSeconds,
        alert: e.alert,
        foundAt: e.foundAt,
        notified: e.notified,
        seen: e.seen,
        read: e.read,
        active: e.active,
        inactiveAt: e.inactiveAt,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final a = json['alert'] as Map<String, dynamic>;
    final alert = AlertEntity(
      type: AlertType.values.byName(a['type'] as String),
      severity: AlertSeverity.values.byName(a['severity'] as String),
      start: DateTime.parse(a['start'] as String),
      end: DateTime.parse(a['end'] as String),
      peak: (a['peak'] as num).toDouble(),
      extra: (a['extra'] as num?)?.toDouble(),
      values: [for (final v in a['values'] as List) (v as num).toDouble()],
      stripStart: DateTime.parse(a['stripStart'] as String),
    );
    final inactive = json['inactive'] as String?;
    return NotificationModel(
      id: json['id'] as String,
      cityName: json['city'] as String,
      utcOffsetSeconds: (json['offset'] as num).toInt(),
      alert: alert,
      foundAt: DateTime.parse(json['found'] as String),
      notified: AlertSeverity.values.byName(
        (json['notified'] as String?) ?? (a['severity'] as String),
      ),
      seen: json['seen'] as bool? ?? false,
      read: json['read'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      inactiveAt: inactive == null ? null : DateTime.parse(inactive),
    );
  }

  /// Times are written as ISO text. They keep their "Z" (UTC) mark, which is
  /// how the app stores a city's wall-clock time, so reading them back gives
  /// exactly the same values.
  Map<String, dynamic> toJson() => {
    'id': id,
    'city': cityName,
    'offset': utcOffsetSeconds,
    'found': foundAt.toIso8601String(),
    'notified': notified.name,
    'seen': seen,
    'read': read,
    'active': active,
    if (inactiveAt != null) 'inactive': inactiveAt!.toIso8601String(),
    'alert': {
      'type': alert.type.name,
      'severity': alert.severity.name,
      'start': alert.start.toIso8601String(),
      'end': alert.end.toIso8601String(),
      'peak': alert.peak,
      'extra': alert.extra,
      'values': alert.values,
      'stripStart': alert.stripStart.toIso8601String(),
    },
  };
}
