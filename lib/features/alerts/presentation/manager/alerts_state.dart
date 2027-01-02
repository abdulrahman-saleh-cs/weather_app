import 'package:equatable/equatable.dart';
import 'package:weather_app/core/errors/failure.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';

enum AlertsStatus { loading, ready, failed }

class AlertsState extends Equatable {
  const AlertsState({
    this.status = AlertsStatus.loading,
    this.cityName = '',
    this.alerts = const [],
    this.utcOffsetSeconds = 0,
    this.errMessage = '',
    this.errorType = FailureType.unexpected,
  });

  final AlertsStatus status;
  final String cityName;
  final List<AlertEntity> alerts;
  final int utcOffsetSeconds;
  final String errMessage;
  final FailureType errorType;

  /// Current date and time in the alerts' city (not on the phone).
  DateTime get cityNow =>
      DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));

  /// Alerts that have not ended yet.
  List<AlertEntity> get live {
    final now = cityNow;
    return [
      for (final a in alerts)
        if (a.end.isAfter(now)) a,
    ];
  }

  AlertsState copyWith({
    AlertsStatus? status,
    String? errMessage,
    FailureType? errorType,
  }) =>
      AlertsState(
        status: status ?? this.status,
        cityName: cityName,
        alerts: alerts,
        utcOffsetSeconds: utcOffsetSeconds,
        errMessage: errMessage ?? this.errMessage,
        errorType: errorType ?? this.errorType,
      );

  @override
  List<Object?> get props => [
    status,
    cityName,
    alerts,
    utcOffsetSeconds,
    errMessage,
    errorType,
  ];
}
