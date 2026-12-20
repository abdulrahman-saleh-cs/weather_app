import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

class GetSettings {
  final SettingsRepository repository;

  GetSettings({required this.repository});

  Either<Failure, AppSettings> call() => repository.getSettings();
}
