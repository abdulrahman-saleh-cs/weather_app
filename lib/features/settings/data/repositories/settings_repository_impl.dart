import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import 'package:weather_app/features/settings/domain/domain.dart';
import '../data_sources/data_sources.dart';
import '../models/models.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;
  final AppInfoDataSource appInfoDataSource;

  SettingsRepositoryImpl({
    required this.localDataSource,
    required this.appInfoDataSource,
  });

  static const _cacheFailure = Failure(type: FailureType.unexpected,
    errMessage: 'Could not access saved settings',
    code: 'cache',
  );

  @override
  Either<Failure, AppSettings> getSettings() {
    try {
      return Right(localDataSource.getSettings());
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }

  @override
  Future<Either<Failure, Unit>> saveSettings(AppSettings settings) async {
    try {
      await localDataSource.saveSettings(AppSettingsModel.fromEntity(settings));
      return const Right(unit);
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }

  @override
  Either<Failure, DateTime?> getLastUpdated() {
    try {
      return Right(localDataSource.getLastUpdated());
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }

  @override
  Future<Either<Failure, Unit>> saveLastUpdated(DateTime time) async {
    try {
      await localDataSource.saveLastUpdated(time);
      return const Right(unit);
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }

  @override
  Future<Either<Failure, Unit>> clearCachedData() async {
    try {
      await localDataSource.clearCachedData();
      return const Right(unit);
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }

  @override
  Future<Either<Failure, String>> getAppVersion() async {
    try {
      final version = await appInfoDataSource.getVersion();
      return version.isEmpty ? const Left(_versionFailure) : Right(version);
    } catch (_) {
      return const Left(_versionFailure);
    }
  }

  static const _versionFailure = Failure(type: FailureType.unexpected,
    errMessage: 'Could not read the app version',
    code: 'app_info',
  );
}
