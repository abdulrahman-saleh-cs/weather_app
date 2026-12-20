import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../repositories/repositories.dart';

class ClearCachedData {
  final SettingsRepository repository;

  ClearCachedData({required this.repository});

  Future<Either<Failure, Unit>> call() => repository.clearCachedData();
}
