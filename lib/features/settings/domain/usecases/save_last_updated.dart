import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../repositories/repositories.dart';

class SaveLastUpdated {
  final SettingsRepository repository;

  SaveLastUpdated({required this.repository});

  Future<Either<Failure, Unit>> call(DateTime time) => repository.saveLastUpdated(time);
}
