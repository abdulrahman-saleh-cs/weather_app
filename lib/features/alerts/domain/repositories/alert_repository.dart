import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../entities/entities.dart';

abstract class AlertRepository {
  /// The hourly numbers the alert rules work on, for one place.
  Future<Either<Failure, AlertSources>> getSources({
    required double lat,
    required double lon,
  });
}
