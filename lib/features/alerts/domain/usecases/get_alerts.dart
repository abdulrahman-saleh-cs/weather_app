import 'package:dartz/dartz.dart';
import 'package:weather_app/core/core.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';
import '../rules/rules.dart';

class GetAlerts {
  final AlertRepository repository;

  GetAlerts({required this.repository});

  Future<Either<Failure, AlertReport>> call(WeatherParams params) async {
    final result = await repository.getSources(
      lat: params.lat,
      lon: params.lon,
    );
    return result.fold<Either<Failure, AlertReport>>(
      (failure) => Left(failure),
      (sources) {
        try {
          return Right(
            AlertReport(
              alerts: AlertEngine.build(
                now: sources.now,
                forecast: sources.forecast,
                air: sources.air,
                marine: sources.marine,
              ),
              utcOffsetSeconds: sources.utcOffsetSeconds,
            ),
          );
        } catch (_) {
          return const Left(
            Failure(type: FailureType.unexpected,errMessage: 'Could not work out the alerts', code: '500'),
          );
        }
      },
    );
  }
}
