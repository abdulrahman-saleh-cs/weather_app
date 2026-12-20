import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../repositories/repositories.dart';

class GetLastUpdated {
  final SettingsRepository repository;

  GetLastUpdated({required this.repository});

  Either<Failure, DateTime?> call() => repository.getLastUpdated();
}
