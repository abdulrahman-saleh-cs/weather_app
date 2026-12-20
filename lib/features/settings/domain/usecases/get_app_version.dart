import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../repositories/repositories.dart';

class GetAppVersion {
  final SettingsRepository repository;

  GetAppVersion({required this.repository});

  Future<Either<Failure, String>> call() => repository.getAppVersion();
}
