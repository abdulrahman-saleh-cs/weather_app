import 'package:equatable/equatable.dart';
import 'alert_entity.dart';

/// The alerts of one city plus the city's offset from UTC, so screens can
/// show times in the city's own clock.
class AlertReport extends Equatable {
  const AlertReport({required this.alerts, required this.utcOffsetSeconds});

  final List<AlertEntity> alerts;
  final int utcOffsetSeconds;

  @override
  List<Object?> get props => [alerts, utcOffsetSeconds];
}
