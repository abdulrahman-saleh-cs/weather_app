import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

class SaveSettings {
  final SettingsRepository repository;

  SaveSettings({required this.repository});

  Future<Either<Failure, Unit>> call(AppSettings settings) => repository.saveSettings(settings);
}
